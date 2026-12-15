import 'dart:async';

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
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class GitHubRepoScreen extends ConsumerStatefulWidget {
  const GitHubRepoScreen({super.key});

  @override
  ConsumerState<GitHubRepoScreen> createState() => _GitHubRepoScreenState();
}

class _GitHubRepoScreenState extends ConsumerState<GitHubRepoScreen>
    with WidgetsBindingObserver {
  static const _prefRepoVisibility = 'gh_connected_repo_is_private';

  final _existingRepoController = TextEditingController();
  final _newRepoNameController =
      TextEditingController(text: 'code-orbit-solutions');
  final _newRepoFocusNode = FocusNode();
  final _syncFolderController = TextEditingController(text: 'solutions');

  bool _allowPrivateRepos = false;
  bool _useExistingMode = true;
  bool? _createPrivateOverride;
  bool? _connectedRepoIsPrivate;

  bool _isVerifyingRepo = false;
  String? _repoActionError;
  String? _repoAlreadyExistsName;
  bool _repoNeedsPrivateReauth = false;

  bool _isTestingConnection = false;
  List<GitHubConnectionCheckItem> _connectionChecks = const [];

  bool _isPushing = false;
  String? _pushStatusMessage;
  bool _isImporting = false;
  String? _importStatusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadStoredVisibility());
  }

  Future<void> _loadStoredVisibility() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_prefRepoVisibility) && mounted) {
        setState(() {
          _connectedRepoIsPrivate = prefs.getBool(_prefRepoVisibility);
        });
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(githubDeviceFlowProvider.notifier).pollNowOnResume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _existingRepoController.dispose();
    _newRepoNameController.dispose();
    _newRepoFocusNode.dispose();
    _syncFolderController.dispose();
    super.dispose();
  }

  Future<void> _startDeviceFlow({bool? allowPrivateOverride}) async {
    await Haptics.selectionClick();
    final allowPrivate = allowPrivateOverride ?? _allowPrivateRepos;
    if (allowPrivateOverride != null && mounted) {
      setState(() {
        _allowPrivateRepos = allowPrivate;
        _repoActionError = null;
        _repoNeedsPrivateReauth = false;
      });
    }
    await ref
        .read(githubDeviceFlowProvider.notifier)
        .startFlow(allowPrivateRepos: allowPrivate);
  }

  Future<void> _reauthorizeWithPrivateAccess() async {
    final store = ref.read(secureStoreProvider);
    await store.deleteGitHubToken();
    ref.invalidate(gitHubUserFutureProvider);
    if (mounted) {
      setState(() {
        _allowPrivateRepos = true;
        _repoNeedsPrivateReauth = false;
        _repoActionError = null;
        _connectionChecks = const [];
      });
    }
    await _startDeviceFlow(allowPrivateOverride: true);
  }

  Future<void> _copyUserCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    await Haptics.selectionClick();
    if (mounted) {
      AppSnackbar.showSuccess(context, 'Code copied: $code');
    }
  }

  Future<void> _openUrl(String url, {String? fallbackMessage}) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      AppSnackbar.showInfo(
        context,
        fallbackMessage ?? 'Open $url in your browser.',
      );
    }
  }

  Future<void> _connectExistingRepo(
    GitHubUser user, {
    String? overrideInput,
  }) async {
    final raw = (overrideInput ?? _existingRepoController.text).trim();
    final parsed = GitHubRepoLinkParser.parse(raw);
    if (parsed == null) {
      setState(() {
        _repoActionError =
            'Invalid link. Enter https://github.com/user/repo or user/repo.';
        _repoAlreadyExistsName = null;
        _repoNeedsPrivateReauth = false;
      });
      return;
    }

    setState(() {
      _isVerifyingRepo = true;
      _repoActionError = null;
      _repoAlreadyExistsName = null;
      _repoNeedsPrivateReauth = false;
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final summary =
          await gitClient.verifyRepoAccess(parsed.owner, parsed.repo);
      if (summary.isPrivate && !user.hasPrivateAccess) {
        if (mounted) {
          setState(() {
            _isVerifyingRepo = false;
            _repoNeedsPrivateReauth = true;
            _repoActionError =
                '${summary.fullName} is private, but your sign-in only has public repository access.';
          });
        }
        return;
      }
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
        final msg = GitHubErrorMapper.toFriendlyMessage(e);
        final needsPrivate = !user.hasPrivateAccess &&
            (msg.contains('private repos need private access') ||
                msg.contains('No permission'));
        setState(() {
          _isVerifyingRepo = false;
          _repoActionError = msg;
          _repoNeedsPrivateReauth = needsPrivate;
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
        _repoNeedsPrivateReauth = false;
      });
      return;
    }

    final wantPrivate = _createPrivateOverride ?? user.hasPrivateAccess;
    if (wantPrivate && !user.hasPrivateAccess) {
      setState(() {
        _repoNeedsPrivateReauth = true;
        _repoActionError =
            'Creating a private repository requires private repository access.';
      });
      return;
    }

    setState(() {
      _isVerifyingRepo = true;
      _repoActionError = null;
      _repoAlreadyExistsName = null;
      _repoNeedsPrivateReauth = false;
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final summary = await gitClient.createRepository(
        name: repoName,
        isPrivate: wantPrivate,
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
    } on GitHubPrivateScopeRequiredException {
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _repoNeedsPrivateReauth = true;
          _repoActionError =
              'Private repository creation needs private repository permission.';
        });
      }
    } catch (e) {
      if (mounted) {
        final msg = GitHubErrorMapper.toFriendlyMessage(e);
        setState(() {
          _isVerifyingRepo = false;
          _repoActionError = msg;
          _repoNeedsPrivateReauth = !user.hasPrivateAccess &&
              msg.contains('private repos need private access');
        });
      }
    }
  }

  Future<void> _saveRepoSettings(GitHubRepoSummary summary) async {
    final parts = summary.fullName.split('/');
    if (parts.length != 2) return;
    final rawFolder = _syncFolderController.text.trim();
    final folderError = GitHubPathBuilder.validateSyncFolder(rawFolder);
    if (folderError != null) {
      if (mounted) {
        setState(() => _repoActionError = folderError);
      }
      throw ArgumentError.value(rawFolder, 'syncFolder', folderError);
    }
    final normalizedFolder = rawFolder.isEmpty
        ? 'solutions'
        : (rawFolder.toLowerCase() == 'root'
            ? 'root'
            : GitHubPathBuilder.normalizeSyncFolder(rawFolder));
    final db = ref.read(databaseProvider);
    await db.repoSettingsDao.updateSettings(
      RepoSettingsCompanion(
        repoOwner: drift.Value(parts[0]),
        repoName: drift.Value(parts[1]),
        defaultBranch: drift.Value(summary.defaultBranch),
        syncFolder: drift.Value(normalizedFolder),
      ),
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefRepoVisibility, summary.isPrivate);
    } catch (_) {}
    if (mounted) {
      setState(() {
        _connectedRepoIsPrivate = summary.isPrivate;
        _connectionChecks = const [];
      });
    }
    await Haptics.selectionClick();
    ref.invalidate(repoSettingsStreamProvider);
  }

  Future<void> _testConnection(RepoSettingsEntry settings) async {
    setState(() {
      _isTestingConnection = true;
      _connectionChecks = const [];
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final checks = await gitClient.testConnectionChecks(
        owner: settings.repoOwner,
        repo: settings.repoName,
        branch: settings.defaultBranch,
      );
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _connectionChecks = checks;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _connectionChecks = [
            GitHubConnectionCheckItem(
              label: 'Connection test',
              passed: false,
              detail: GitHubErrorMapper.toFriendlyMessage(e),
              fixHint: 'Check internet connectivity and try again.',
            ),
          ];
        });
      }
    }
  }

  Future<void> _showRepoPicker(
    GitHubUser user,
    List<GitHubRepoSummary> repos,
  ) async {
    var query = '';
    final selected = await showModalBottomSheet<GitHubRepoSummary>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadii.card20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = query.trim().isEmpty
                ? repos
                : repos
                    .where((r) => r.fullName
                        .toLowerCase()
                        .contains(query.trim().toLowerCase()))
                    .toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.72,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md16,
                        AppSpacing.md16,
                        AppSpacing.md16,
                        AppSpacing.sm8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Select Pushable Repository',
                            style: AppTypography.headingSmall.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm8),
                          TextField(
                            autofocus: false,
                            onChanged: (val) =>
                                setModalState(() => query = val),
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search repositories...',
                              prefixIcon: Icon(Icons.search_rounded, size: 18),
                              isDense: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Text(
                                'No matching repositories with push permission.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.darkTextSecondary,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final r = filtered[index];
                                return ListTile(
                                  leading: Icon(
                                    r.isPrivate
                                        ? Icons.lock_outline
                                        : Icons.public,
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
                                    'Branch: ${r.defaultBranch} · ${r.isPrivate ? 'Private' : 'Public'}',
                                    style: AppTypography.codeSmall.copyWith(
                                      fontSize: 12,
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
              ),
            );
          },
        );
      },
    );

    if (selected != null) {
      setState(() {
        _existingRepoController.text = selected.fullName;
      });
      await _connectExistingRepo(user, overrideInput: selected.fullName);
    }
  }

  Future<void> _fetchAndSelectRepos(GitHubUser user) async {
    try {
      final gitClient = ref.read(gitDataClientProvider);
      final repos = await gitClient.listUserRepositories();
      if (!mounted) return;
      if (repos.isEmpty) {
        AppSnackbar.showInfo(
          context,
          'No repositories with push permission found on this account.',
        );
        return;
      }
      await _showRepoPicker(user, repos);
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, GitHubErrorMapper.toFriendlyMessage(e));
      }
    }
  }

  Future<void> _pushAllPending() async {
    setState(() {
      _isPushing = true;
      _pushStatusMessage = 'Preparing pending solves...';
    });

    final pipeline = ref.read(githubSyncPipelineProvider);
    final result = await pipeline.pushAllPending(
      onProgress: (p) {
        if (mounted && p.totalCount > 0) {
          setState(() {
            _pushStatusMessage =
                'Pushing ${p.currentIndex}/${p.totalCount}: ${p.currentProblemTitle}';
          });
        }
      },
    );

    ref.invalidate(gitHubLastPushSummaryProvider);

    if (!mounted) return;
    setState(() {
      _isPushing = false;
      _pushStatusMessage = null;
    });

    if (result.failed == 0 && result.pushed > 0) {
      AppSnackbar.showSuccess(
        context,
        'Pushed ${result.pushed} solution${result.pushed == 1 ? '' : 's'} to ${result.repoFullName}.',
      );
    } else if (result.failed == 0 && result.codeMissingCount > 0) {
      _showCodeMissingFixSheet(result.codeMissingTitles);
    } else if (result.failed == 0) {
      AppSnackbar.showInfo(
        context,
        result.skipped > 0
            ? 'All ${result.skipped} solutions already up to date.'
            : 'No pending solutions to push.',
      );
    } else {
      AppSnackbar.showError(
        context,
        'Pushed ${result.pushed}, ${result.failed} failed${result.errors.isNotEmpty ? ': ${result.errors.first}' : ''}',
      );
    }
  }

  void _showCodeMissingFixSheet(List<String> titles) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Missing Solution Code (${titles.length})',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            'These solves were skipped because Code Orbit will never push placeholder files:\n\n'
            '${titles.take(8).map((t) => '• $t').join('\n')}'
            '${titles.length > 8 ? '\n...and ${titles.length - 8} more' : ''}\n\n'
            'How to fix: Sign in to LeetCode in Connected Accounts to fetch accepted submission code, or add code manually inside the problem workspace. Codeforces submissions do not expose source code via the public API.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13,
              color: AppColors.darkTextSecondary,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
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
          _repoNeedsPrivateReauth = false;
          _connectionChecks = const [];
          _connectedRepoIsPrivate = null;
        });
        AppSnackbar.showSuccess(context, 'Disconnected GitHub account.');
      }
    }
  }

  String _formatRelativePush(DateTime pushedAt) {
    final diff = DateTime.now().difference(pushedAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return '${diff.inDays} d ago';
  }

  @override
  Widget build(BuildContext context) {
    final flowState = ref.watch(githubDeviceFlowProvider);
    final userAsync = ref.watch(gitHubUserFutureProvider);
    final settingsAsync = ref.watch(repoSettingsStreamProvider);
    final lastPushAsync = ref.watch(gitHubLastPushSummaryProvider);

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
                      const SizedBox(height: AppSpacing.sm8),
                      TextButton(
                        onPressed: _disconnect,
                        child: const Text('Sign in again'),
                      ),
                    ],
                  ),
                ),
                data: (user) {
                  if (user == null) {
                    return _buildPairingView(flowState);
                  }
                  return _buildConnectedView(
                    user,
                    settingsAsync,
                    lastPushAsync.valueOrNull ?? const GitHubLastPushSummary(),
                  );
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
                fontSize: 13,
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
              onPressed: () => _openUrl(
                uri,
                fallbackMessage:
                    'Open github.com/login/device in your browser to authorize.',
              ),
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
                      fontSize: 12,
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
                  fontSize: 13,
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
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    'Allow private repositories',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  subtitle: Text(
                    _allowPrivateRepos
                        ? 'Requests repo scope (required to push or create private repos).'
                        : 'Requests public_repo scope only (public repositories only).',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12,
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                  value: _allowPrivateRepos,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _allowPrivateRepos = val),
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
                      color: AppColors.error.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    flowState.errorMessage!,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 13,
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
    GitHubLastPushSummary lastPush,
  ) {
    final activities =
        ref.watch(allActivitiesStreamProvider).valueOrNull ?? const [];
    final codeMissingTitles = activities
        .where((a) => a.githubSyncState == 'code_missing')
        .map((a) => a.title)
        .toList();
    final pendingCount = ref.watch(pendingGitHubPushCountProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Authenticated user profile + granted scope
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
                          user.name?.trim().isNotEmpty ?? false
                              ? user.name!
                              : user.login,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.hasPrivateAccess
                              ? 'Scope: repo (public + private)'
                              : 'Scope: public_repo (public only)',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12,
                            color: user.hasPrivateAccess
                                ? AppColors.success
                                : AppColors.primary,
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
              if (!user.hasPrivateAccess) ...[
                const SizedBox(height: AppSpacing.sm8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _reauthorizeWithPrivateAccess,
                    icon: const Icon(Icons.lock_open_rounded, size: 16),
                    label: const Text('Re-authorize with private access'),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg20),

        // 2. Connected Repository Card + Diagnostics + Selection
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

            final effectiveCreatePrivate =
                _createPrivateOverride ?? user.hasPrivateAccess;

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
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: AppColors.darkSurfaceHigh,
                              backgroundImage: user.avatarUrl != null
                                  ? NetworkImage(user.avatarUrl!)
                                  : null,
                              child: user.avatarUrl == null
                                  ? const Icon(Icons.person,
                                      size: 14, color: AppColors.primary)
                                  : null,
                            ),
                            const SizedBox(width: AppSpacing.sm8),
                            Expanded(
                              child: InkWell(
                                onTap: () => _openUrl(
                                  'https://github.com/${settings.repoOwner}/${settings.repoName}',
                                ),
                                child: Text(
                                  '${settings.repoOwner}/${settings.repoName}',
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (_connectedRepoIsPrivate != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.darkSurfaceHigh,
                                  borderRadius: AppRadii.fullBorder,
                                  border: Border.all(
                                    color: AppColors.darkBorderSubtle,
                                  ),
                                ),
                                child: Text(
                                  _connectedRepoIsPrivate!
                                      ? 'Private'
                                      : 'Public',
                                  style: AppTypography.labelSmall.copyWith(
                                    fontSize: 12,
                                    color: AppColors.darkTextPrimary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          '@${user.login} · Branch: ${settings.defaultBranch} · $pendingCount pending',
                          style: AppTypography.codeSmall.copyWith(
                            fontSize: 12,
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        if (lastPush.lastError != null) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: AppSpacing.xs4),
                            padding: const EdgeInsets.all(AppSpacing.sm8),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.12),
                              borderRadius: AppRadii.smBorder,
                              border: Border.all(
                                color: AppColors.error.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lastPush.lastError!,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 12,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: lastPush.needsPrivateReauth
                                      ? _reauthorizeWithPrivateAccess
                                      : () => _testConnection(settings),
                                  child: Text(
                                    lastPush.needsPrivateReauth
                                        ? 'Fix Scope'
                                        : 'Fix',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else
                          Text(
                            lastPush.pushedAt != null
                                ? 'Last push: ${lastPush.pushedCount} solution${lastPush.pushedCount == 1 ? '' : 's'}, ${_formatRelativePush(lastPush.pushedAt!)}'
                                : 'No solutions pushed yet.',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12,
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        if (codeMissingTitles.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm8),
                          Row(
                            children: [
                              const Icon(
                                Icons.code_off_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs4),
                              Expanded(
                                child: Text(
                                  '${codeMissingTitles.length} solve(s) missing code',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontSize: 12,
                                    color: AppColors.darkTextSecondary,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _showCodeMissingFixSheet(codeMissingTitles),
                                child: const Text('How to fix'),
                              ),
                            ],
                          ),
                        ],
                        if (_connectionChecks.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md12),
                          const Divider(height: 1),
                          const SizedBox(height: AppSpacing.sm8),
                          ..._connectionChecks.map(
                            (check) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    check.passed
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    size: 16,
                                    color: check.passed
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${check.label}: ${check.detail}',
                                          style:
                                              AppTypography.bodySmall.copyWith(
                                            fontSize: 12,
                                            color: AppColors.darkTextPrimary,
                                          ),
                                        ),
                                        if (check.fixHint != null)
                                          Text(
                                            check.fixHint!,
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                              fontSize: 12,
                                              color:
                                                  AppColors.darkTextSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (check.needsPrivateReauth)
                                    TextButton(
                                      onPressed: _reauthorizeWithPrivateAccess,
                                      child: const Text('Re-authorize'),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (_pushStatusMessage != null) ...[
                          const SizedBox(height: AppSpacing.sm8),
                          Text(
                            _pushStatusMessage!,
                            style: AppTypography.codeSmall.copyWith(
                              fontSize: 12,
                              color: AppColors.primary,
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
                            ElevatedButton.icon(
                              onPressed: _isPushing ? null : _pushAllPending,
                              icon: _isPushing
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.cloud_upload_outlined,
                                      size: 16),
                              label: Text(
                                _isPushing ? 'Pushing...' : 'Push all now',
                              ),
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
                              _repoNeedsPrivateReauth = false;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text('Create new repo'),
                            selected: !_useExistingMode,
                            onSelected: (_) => setState(() {
                              _useExistingMode = false;
                              _repoActionError = null;
                              _repoAlreadyExistsName = null;
                              _repoNeedsPrivateReauth = false;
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
                            icon: const Icon(Icons.search_rounded, size: 16),
                            label: const Text('Pick from my repos'),
                            onPressed: () => _fetchAndSelectRepos(user),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm8),
                        AppButton(
                          text: 'Connect Existing Repo',
                          isLoading: _isVerifyingRepo,
                          onPressed: _isVerifyingRepo
                              ? null
                              : () => _connectExistingRepo(user),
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
                            'Private repository',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          subtitle: Text(
                            effectiveCreatePrivate
                                ? (user.hasPrivateAccess
                                    ? 'Only you can view your solutions.'
                                    : 'Requires re-authorizing with private repository access.')
                                : 'Public repository (matches granted public_repo scope).',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12,
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                          value: effectiveCreatePrivate,
                          activeColor: AppColors.primary,
                          onChanged: (v) =>
                              setState(() => _createPrivateOverride = v),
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
                                  fontSize: 13,
                                  color: AppColors.error,
                                ),
                              ),
                              if (_repoNeedsPrivateReauth) ...[
                                const SizedBox(height: AppSpacing.sm8),
                                ElevatedButton.icon(
                                  onPressed: _reauthorizeWithPrivateAccess,
                                  icon: const Icon(Icons.lock_open_rounded,
                                      size: 16),
                                  label: const Text(
                                      'Re-authorize with private access'),
                                ),
                              ],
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
                                          user,
                                          overrideInput: full,
                                        );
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
                            fontSize: 12,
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
                          'Includes problem statement, topic tags and metadata',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12,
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
                            fontSize: 12,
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

                const SizedBox(height: AppSpacing.md16),

                // 4. Read-Only Repository History Import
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
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      if (_importStatusMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm8),
                        Text(
                          _importStatusMessage!,
                          style: AppTypography.codeSmall.copyWith(
                            fontSize: 12,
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
