import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class GitHubRepoScreen extends ConsumerStatefulWidget {
  const GitHubRepoScreen({super.key});

  @override
  ConsumerState<GitHubRepoScreen> createState() => _GitHubRepoScreenState();
}

class _GitHubRepoScreenState extends ConsumerState<GitHubRepoScreen> {
  final _existingRepoController = TextEditingController();
  final _newRepoNameController =
      TextEditingController(text: 'code-orbit-solutions');
  final _newRepoFocusNode = FocusNode();
  final _syncFolderController = TextEditingController(text: 'solutions');

  bool _publicOnlyScope = false;
  bool _useExistingMode = true;
  bool _createPrivateRepo = true;

  bool _isVerifyingRepo = false;
  String? _repoActionError;
  String? _repoAlreadyExistsName;

  bool _isTestingConnection = false;
  String? _testConnectionResult;
  bool _testConnectionIsError = false;

  bool _isPushing = false;
  String? _pushStatusMessage;
  bool _isImporting = false;
  String? _importStatusMessage;

  @override
  void dispose() {
    _existingRepoController.dispose();
    _newRepoNameController.dispose();
    _newRepoFocusNode.dispose();
    _syncFolderController.dispose();
    super.dispose();
  }

  Future<void> _startDeviceFlow() async {
    await Haptics.selectionClick();
    await ref
        .read(githubDeviceFlowProvider.notifier)
        .startFlow(publicOnly: _publicOnlyScope);
  }

  Future<void> _copyUserCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    await Haptics.selectionClick();
    if (mounted) {
      AppSnackbar.showSuccess(context, 'Code copied: $code');
    }
  }

  Future<void> _openDeviceVerificationUrl(String url) async {
    final uri =
        Uri.tryParse(url) ?? Uri.parse('https://github.com/login/device');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      AppSnackbar.showInfo(
        context,
        'Open github.com/login/device in your browser to authorize.',
      );
    }
  }

  Future<void> _connectExistingRepo({String? overrideInput}) async {
    final raw = (overrideInput ?? _existingRepoController.text).trim();
    final parsed = GitHubRepoLinkParser.parse(raw);
    if (parsed == null) {
      setState(() {
        _repoActionError =
            'Invalid link. Enter https://github.com/user/repo or user/repo.';
        _repoAlreadyExistsName = null;
      });
      return;
    }

    setState(() {
      _isVerifyingRepo = true;
      _repoActionError = null;
      _repoAlreadyExistsName = null;
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final summary =
          await gitClient.verifyRepoAccess(parsed.owner, parsed.repo);
      await _saveRepoSettings(summary);
      if (mounted) {
        setState(() => _isVerifyingRepo = false);
        AppSnackbar.showSuccess(
          context,
          'Connected ${summary.fullName} (${summary.defaultBranch}).',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _repoActionError = GitHubErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  Future<void> _createNewRepo(GitHubUser user) async {
    final repoName = _newRepoNameController.text.trim();
    if (repoName.isEmpty || repoName.contains(RegExp(r'\s|/'))) {
      setState(() {
        _repoActionError =
            'Enter a valid repository name without spaces or slashes.';
        _repoAlreadyExistsName = null;
      });
      return;
    }

    setState(() {
      _isVerifyingRepo = true;
      _repoActionError = null;
      _repoAlreadyExistsName = null;
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final summary = await gitClient.createRepository(
        name: repoName,
        isPrivate: _createPrivateRepo,
      );
      await _saveRepoSettings(summary);
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _existingRepoController.text = summary.fullName;
        });
        AppSnackbar.showSuccess(
          context,
          'Created and connected ${summary.fullName}.',
        );
      }
    } on GitHubRepoAlreadyExistsException catch (e) {
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _repoAlreadyExistsName = e.repoName;
          _repoActionError =
              'Repository "${user.login}/${e.repoName}" already exists.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _repoActionError = GitHubErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  Future<void> _saveRepoSettings(GitHubRepoSummary summary) async {
    final parts = summary.fullName.split('/');
    if (parts.length != 2) return;
    final folder = _syncFolderController.text.trim();
    final db = ref.read(databaseProvider);
    await db.repoSettingsDao.updateSettings(
      RepoSettingsCompanion(
        repoOwner: drift.Value(parts[0]),
        repoName: drift.Value(parts[1]),
        defaultBranch: drift.Value(summary.defaultBranch),
        syncFolder: drift.Value(folder.isEmpty ? 'solutions' : folder),
      ),
    );
    await Haptics.selectionClick();
    ref.invalidate(repoSettingsStreamProvider);
  }

  Future<void> _testConnection(RepoSettingsEntry settings) async {
    setState(() {
      _isTestingConnection = true;
      _testConnectionResult = null;
      _testConnectionIsError = false;
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final summary = await gitClient.verifyRepoAccess(
        settings.repoOwner,
        settings.repoName,
      );
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _testConnectionIsError = false;
          _testConnectionResult =
              'Read-only check passed: push access verified on ${summary.fullName} (${summary.defaultBranch}).';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _testConnectionIsError = true;
          _testConnectionResult = GitHubErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  Future<void> _showRepoPicker(List<GitHubRepoSummary> repos) async {
    final selected = await showModalBottomSheet<GitHubRepoSummary>(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadii.card20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md16),
                child: Text(
                  'Select Repository',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: repos.length,
                  itemBuilder: (context, index) {
                    final r = repos[index];
                    return ListTile(
                      leading: Icon(
                        r.isPrivate ? Icons.lock_outline : Icons.public,
                        color: AppColors.darkTextSecondary,
                        size: 20,
                      ),
                      title: Text(
                        r.fullName,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Branch: ${r.defaultBranch}',
                        style: AppTypography.codeSmall.copyWith(
                          color: AppColors.darkTextTertiary,
                        ),
                      ),
                      onTap: () => Navigator.of(ctx).pop(r),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _existingRepoController.text = selected.fullName;
      });
      await _connectExistingRepo(overrideInput: selected.fullName);
    }
  }

  Future<void> _fetchAndSelectRepos() async {
    try {
      final gitClient = ref.read(gitDataClientProvider);
      final repos = await gitClient.listUserRepositories();
      if (!mounted) return;
      if (repos.isEmpty) {
        AppSnackbar.showInfo(context, 'No repositories found on this account.');
        return;
      }
      await _showRepoPicker(repos);
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, GitHubErrorMapper.toFriendlyMessage(e));
      }
    }
  }

  Future<void> _pushAllPending() async {
    setState(() {
      _isPushing = true;
      _pushStatusMessage = 'Pushing pending solves...';
    });

    final pipeline = ref.read(githubSyncPipelineProvider);
    final result = await pipeline.pushAllPending(
      onProgress: (p) {
        if (mounted) {
          setState(() {
            _pushStatusMessage =
                'Pushing ${p.currentIndex}/${p.totalCount}: ${p.currentProblemTitle}';
          });
        }
      },
    );

    if (mounted) {
      setState(() {
        _isPushing = false;
        _pushStatusMessage = null;
      });

      if (result.failed == 0) {
        AppSnackbar.showSuccess(
          context,
          'Pushed ${result.pushed} solves to GitHub (${result.skipped} already up to date).',
        );
      } else {
        AppSnackbar.showError(
          context,
          'Pushed ${result.pushed}, ${result.failed} pending retry.',
        );
      }
    }
  }

  Future<void> _importFromRepository(RepoSettingsEntry settings) async {
    if (settings.repoOwner.isEmpty || settings.repoName.isEmpty) {
      AppSnackbar.showError(
        context,
        'Connect a repository above before importing.',
      );
      return;
    }

    setState(() {
      _isImporting = true;
      _importStatusMessage = 'Reading repository tree...';
    });

    final importer = ref.read(githubRepoImporterProvider);
    final result = await importer.importFromRepository(
      owner: settings.repoOwner,
      repo: settings.repoName,
      onProgress: (msg, cur, tot) {
        if (mounted) {
          setState(() {
            _importStatusMessage = tot > 0 ? '$msg ($cur/$tot)' : msg;
          });
        }
      },
    );

    if (mounted) {
      setState(() {
        _isImporting = false;
        _importStatusMessage = null;
      });

      if (result.success) {
        ref.invalidate(allActivitiesStreamProvider);
        ref.invalidate(connectedAccountsStreamProvider);
        AppSnackbar.showSuccess(
          context,
          result.message ??
              'Successfully imported ${result.importedCount} solves!',
        );
      } else {
        AppSnackbar.showError(
          context,
          result.message ?? 'Could not import repository right now.',
        );
      }
    }
  }

  Future<void> _disconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Disconnect GitHub?',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          'This removes your stored GitHub token from secure storage and clears the connected repository target.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Disconnect',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      await ref.read(githubDeviceFlowProvider.notifier).disconnect();
      if (mounted) {
        setState(() {
          _existingRepoController.clear();
          _repoActionError = null;
          _repoAlreadyExistsName = null;
          _testConnectionResult = null;
        });
        AppSnackbar.showSuccess(context, 'Disconnected GitHub account.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final flowState = ref.watch(githubDeviceFlowProvider);
    final userAsync = ref.watch(gitHubUserFutureProvider);
    final settingsAsync = ref.watch(repoSettingsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(
          'Connect GitHub',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkTextPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              userAsync.when(
                loading: () => const Center(child: OrbitLoader(size: 40)),
                error: (err, _) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        GitHubErrorMapper.toFriendlyMessage(err),
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.error),
                      ),
                      const SizedBox(height: AppSpacing.md12),
                      AppButton(
                        text: 'Try Again',
                        onPressed: () =>
                            ref.invalidate(gitHubUserFutureProvider),
                      ),
                    ],
                  ),
                ),
                data: (user) {
                  if (user == null) {
                    return _buildPairingView(flowState);
                  }
                  return _buildConnectedView(user, settingsAsync);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPairingView(GitHubDeviceFlowState flowState) {
    if (flowState.status == DeviceFlowStatus.codeReceived ||
        flowState.status == DeviceFlowStatus.polling) {
      final code = flowState.deviceCodeResponse!.userCode;
      final uri = flowState.deviceCodeResponse!.verificationUri;

      return AppCard(
        child: Column(
          children: [
            const Icon(
              Icons.devices_rounded,
              color: AppColors.primary,
              size: 48,
            ),
            const SizedBox(height: AppSpacing.md16),
            Text(
              'Enter Code on GitHub',
              style: AppTypography.headingSmall.copyWith(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            Text(
              'Copy this one-time code and enter it at github.com/login/device:',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg24),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg24,
                vertical: AppSpacing.md16,
              ),
              decoration: BoxDecoration(
                color: AppColors.darkSurfaceHigh,
                borderRadius: AppRadii.mdBorder,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: SelectableText(
                code,
                style: AppTypography.codeNumber.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 4,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg24),
            AppButton(
              text: 'Copy Code',
              variant: AppButtonVariant.secondary,
              icon: Icons.copy_rounded,
              onPressed: () => _copyUserCode(code),
            ),
            const SizedBox(height: AppSpacing.sm8),
            AppButton(
              text: 'Open github.com/login/device',
              icon: Icons.open_in_browser_rounded,
              onPressed: () => _openDeviceVerificationUrl(uri),
            ),
            const SizedBox(height: AppSpacing.md16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm8),
                Flexible(
                  child: Text(
                    flowState.pollingStatus ?? 'Waiting for authorization...',
                    style: AppTypography.codeSmall.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md16),
            TextButton(
              onPressed: () =>
                  ref.read(githubDeviceFlowProvider.notifier).cancel(),
              child: Text(
                'Cancel',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    color: AppColors.primary,
                    size: 28,
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  Expanded(
                    child: Text(
                      'Sign in to GitHub',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm8),
              Text(
                'Sign in using GitHub Device Flow. Your token is stored only in encrypted device storage and is never logged or shared.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md12),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md12),
                decoration: BoxDecoration(
                  color: AppColors.darkSurfaceHigh,
                  borderRadius: AppRadii.smBorder,
                  border: Border.all(color: AppColors.darkBorderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(
                        'Public repositories only',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      subtitle: Text(
                        _publicOnlyScope
                            ? 'Requests minimal public_repo scope only.'
                            : 'Requests repo scope (Private repo is recommended for personal solutions).',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      value: _publicOnlyScope,
                      activeColor: AppColors.primary,
                      onChanged: (val) =>
                          setState(() => _publicOnlyScope = val),
                    ),
                  ],
                ),
              ),
              if (flowState.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.md12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: AppRadii.smBorder,
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    flowState.errorMessage!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: 'Sign in with GitHub',
                icon: Icons.login_rounded,
                isLoading: flowState.status == DeviceFlowStatus.requesting,
                onPressed: _startDeviceFlow,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedView(
    GitHubUser user,
    AsyncValue<RepoSettingsEntry> settingsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Authenticated profile with read-only detected username
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.darkSurfaceHigh,
                    backgroundImage: user.avatarUrl != null
                        ? NetworkImage(user.avatarUrl!)
                        : null,
                    child: user.avatarUrl == null
                        ? const Icon(Icons.person, color: AppColors.primary)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.md12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name ?? user.login,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Signed in with GitHub',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.link_off_rounded,
                      color: AppColors.error,
                    ),
                    tooltip: 'Disconnect',
                    onPressed: _disconnect,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md12),
              TextFormField(
                key: ValueKey('gh_user_${user.login}'),
                initialValue: user.login,
                readOnly: true,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: const InputDecoration(
                  labelText: 'GitHub Username (Detected)',
                  prefixText: '@',
                  suffixIcon: Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg20),

        // 2. Connected Repository Card + Selection (Use existing / Create new)
        settingsAsync.when(
          loading: () => const Center(child: OrbitLoader(size: 30)),
          error: (err, _) => AppCard(
            child: Text(
              GitHubErrorMapper.toFriendlyMessage(err),
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
          data: (settings) {
            final isConfigured =
                settings.repoOwner.isNotEmpty && settings.repoName.isNotEmpty;
            if (_existingRepoController.text.isEmpty && isConfigured) {
              _existingRepoController.text =
                  '${settings.repoOwner}/${settings.repoName}';
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isConfigured) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.success.withValues(alpha: 0.16),
                                borderRadius: AppRadii.smBorder,
                              ),
                              child: Text(
                                'Connected',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm8),
                            Expanded(
                              child: Text(
                                '${settings.repoOwner}/${settings.repoName}',
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          'Branch: ${settings.defaultBranch}',
                          style: AppTypography.codeSmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        if (_testConnectionResult != null) ...[
                          const SizedBox(height: AppSpacing.sm8),
                          Text(
                            _testConnectionResult!,
                            style: AppTypography.bodySmall.copyWith(
                              color: _testConnectionIsError
                                  ? AppColors.error
                                  : AppColors.success,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md12),
                        Wrap(
                          spacing: AppSpacing.sm8,
                          runSpacing: AppSpacing.sm8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _isTestingConnection
                                  ? null
                                  : () => _testConnection(settings),
                              icon: _isTestingConnection
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.verified_outlined,
                                      size: 16),
                              label: const Text('Test connection'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _disconnect,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(color: AppColors.error),
                              ),
                              icon:
                                  const Icon(Icons.link_off_rounded, size: 16),
                              label: const Text('Disconnect'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg20),
                ],

                Text(
                  'Target Repository',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm8,
                        runSpacing: AppSpacing.sm8,
                        children: [
                          ChoiceChip(
                            label: const Text('Use existing repo'),
                            selected: _useExistingMode,
                            onSelected: (_) => setState(() {
                              _useExistingMode = true;
                              _repoActionError = null;
                              _repoAlreadyExistsName = null;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text('Create new repo'),
                            selected: !_useExistingMode,
                            onSelected: (_) => setState(() {
                              _useExistingMode = false;
                              _repoActionError = null;
                              _repoAlreadyExistsName = null;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md16),
                      if (_useExistingMode) ...[
                        TextField(
                          controller: _existingRepoController,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Repository link or user/repo',
                            hintText:
                                'https://github.com/user/repo or user/repo',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.list_alt_rounded, size: 16),
                            label: const Text('Browse my repos'),
                            onPressed: _fetchAndSelectRepos,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm8),
                        AppButton(
                          text: 'Connect Existing Repo',
                          isLoading: _isVerifyingRepo,
                          onPressed:
                              _isVerifyingRepo ? null : _connectExistingRepo,
                        ),
                      ] else ...[
                        TextField(
                          controller: _newRepoNameController,
                          focusNode: _newRepoFocusNode,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'New Repository Name',
                            hintText: 'code-orbit-solutions',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            'Private repository (Recommended)',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          subtitle: Text(
                            _createPrivateRepo
                                ? 'Only you can view your solutions.'
                                : 'Anyone on GitHub can view your repository.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                          value: _createPrivateRepo,
                          activeColor: AppColors.primary,
                          onChanged: (v) =>
                              setState(() => _createPrivateRepo = v),
                        ),
                        const SizedBox(height: AppSpacing.sm8),
                        AppButton(
                          text: 'Create & Connect Repo',
                          isLoading: _isVerifyingRepo,
                          onPressed: _isVerifyingRepo
                              ? null
                              : () => _createNewRepo(user),
                        ),
                      ],
                      if (_repoActionError != null) ...[
                        const SizedBox(height: AppSpacing.md12),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.12),
                            borderRadius: AppRadii.smBorder,
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _repoActionError!,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                              if (_repoAlreadyExistsName != null) ...[
                                const SizedBox(height: AppSpacing.sm8),
                                Wrap(
                                  spacing: AppSpacing.sm8,
                                  runSpacing: AppSpacing.sm8,
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        final full =
                                            '${user.login}/$_repoAlreadyExistsName';
                                        setState(() {
                                          _useExistingMode = true;
                                          _existingRepoController.text = full;
                                        });
                                        _connectExistingRepo(
                                            overrideInput: full);
                                      },
                                      child: const Text('Use existing repo'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _repoActionError = null;
                                          _repoAlreadyExistsName = null;
                                        });
                                        _newRepoFocusNode.requestFocus();
                                      },
                                      child: const Text('Pick another name'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xl24),

                // 3. Layout & Sync Preferences
                Text(
                  'Repository Layout & Preferences',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                AppCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Difficulty Folders',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'Organize into Easy/, Medium/, and Hard/ directories',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        value: settings.useDifficultyFolders,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          ref
                              .read(databaseProvider)
                              .repoSettingsDao
                              .updateSettings(
                                RepoSettingsCompanion(
                                  useDifficultyFolders: drift.Value(val),
                                ),
                              );
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Sync Problem README.md',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'Includes problem statement, topic tags and difficulty badge',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        value: settings.syncReadme,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          ref
                              .read(databaseProvider)
                              .repoSettingsDao
                              .updateSettings(
                                RepoSettingsCompanion(
                                  syncReadme: drift.Value(val),
                                ),
                              );
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Sync Notes & Sketches',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'Includes memo.txt and sketch.svg with your solution commit',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        value: settings.syncNotesAndSketches,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          ref
                              .read(databaseProvider)
                              .repoSettingsDao
                              .updateSettings(
                                RepoSettingsCompanion(
                                  syncNotesAndSketches: drift.Value(val),
                                ),
                              );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xl24),

                // 4. Push All Pending
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Push Pending Solves',
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs4),
                      Text(
                        'Retries every locally saved solve waiting for GitHub upload.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      if (_pushStatusMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm8),
                        Text(
                          _pushStatusMessage!,
                          style: AppTypography.codeSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md16),
                      AppButton(
                        text: _isPushing
                            ? 'Pushing...'
                            : 'Push Pending Solves Now',
                        isLoading: _isPushing,
                        icon: Icons.cloud_upload_outlined,
                        onPressed: _isPushing ? null : _pushAllPending,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md16),

                // 5. Read-Only Repository History Import
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Import from Repository',
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs4),
                      Text(
                        'Import existing solutions from your connected GitHub repository.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      if (_importStatusMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm8),
                        Text(
                          _importStatusMessage!,
                          style: AppTypography.codeSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md16),
                      AppButton(
                        text: _isImporting
                            ? 'Importing...'
                            : 'Import Complete History from Repo',
                        isLoading: _isImporting,
                        icon: Icons.download_rounded,
                        onPressed: _isImporting || _isPushing
                            ? null
                            : () => _importFromRepository(settings),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
