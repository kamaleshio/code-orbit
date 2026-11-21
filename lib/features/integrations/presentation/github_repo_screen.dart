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
  final _clientIdController = TextEditingController(
    text: const String.fromEnvironment('GITHUB_CLIENT_ID', defaultValue: ''),
  );
  final _repoOwnerController = TextEditingController();
  final _repoNameController = TextEditingController();
  final _syncFolderController = TextEditingController(text: 'LeetCode');

  bool _isPushing = false;
  String? _pushStatusMessage;
  bool _isImporting = false;
  String? _importStatusMessage;

  @override
  void dispose() {
    _clientIdController.dispose();
    _repoOwnerController.dispose();
    _repoNameController.dispose();
    _syncFolderController.dispose();
    super.dispose();
  }

  Future<void> _startDeviceFlow() async {
    final clientId = _clientIdController.text.trim();
    if (clientId.isEmpty) {
      AppSnackbar.showError(
        context,
        'Please provide your GitHub OAuth Client ID.',
      );
      return;
    }
    await Haptics.selectionClick();
    await ref
        .read(githubDeviceFlowProvider.notifier)
        .startFlow(clientId: clientId);
  }

  Future<void> _copyCodeAndOpenBrowser(String code, String url) async {
    await Clipboard.setData(ClipboardData(text: code));
    await Haptics.selectionClick();
    if (mounted) {
      AppSnackbar.showSuccess(context, 'Code copied to clipboard: $code');
    }

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _saveRepoConfig() async {
    final owner = _repoOwnerController.text.trim();
    final name = _repoNameController.text.trim();
    final folder = _syncFolderController.text.trim();

    if (owner.isEmpty || name.isEmpty) {
      AppSnackbar.showError(context, 'Please enter repository owner and name.');
      return;
    }

    final db = ref.read(databaseProvider);
    await db.repoSettingsDao.updateSettings(
      RepoSettingsCompanion(
        repoOwner: drift.Value(owner),
        repoName: drift.Value(name),
        syncFolder: drift.Value(folder.isEmpty ? 'LeetCode' : folder),
      ),
    );

    await Haptics.selectionClick();
    if (mounted) {
      AppSnackbar.showSuccess(context, 'Saved target repository: $owner/$name');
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
      final parts = selected.fullName.split('/');
      if (parts.length == 2) {
        setState(() {
          _repoOwnerController.text = parts[0];
          _repoNameController.text = parts[1];
        });
        await _saveRepoConfig();
      }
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
        AppSnackbar.showError(context, 'Failed to fetch repositories: $e');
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
          'Pushed ${result.pushed}, failed ${result.failed}: ${result.errors.firstOrNull ?? ''}',
        );
      }
    }
  }

  Future<void> _importFromRepository() async {
    final owner = _repoOwnerController.text.trim();
    final name = _repoNameController.text.trim();
    if (owner.isEmpty || name.isEmpty) {
      AppSnackbar.showError(
          context, 'Please select or enter a repository first.');
      return;
    }

    setState(() {
      _isImporting = true;
      _importStatusMessage = 'Reading repository tree...';
    });

    final importer = ref.read(githubRepoImporterProvider);
    final result = await importer.importFromRepository(
      owner: owner,
      repo: name,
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
          result.message ?? result.error ?? 'Failed to import repository.',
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
          'This will remove your stored GitHub credentials from the secure store. Auto-push will pause.',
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
          'GitHub Auto-Push',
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
                error: (err, _) => Center(child: Text('Error: $err')),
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
              'Copy this one-time code and paste it on GitHub to link your account:',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg24),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg24,
                vertical: AppSpacing.md12,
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
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg24),
            AppButton(
              text: 'Copy Code & Open GitHub',
              icon: Icons.open_in_browser,
              onPressed: () => _copyCodeAndOpenBrowser(code, uri),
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
                Text(
                  'Waiting for authorization...',
                  style: AppTypography.codeSmall.copyWith(
                    color: AppColors.darkTextSecondary,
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
                      'GitHub Device Flow',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm8),
              Text(
                'Connect securely using OAuth Device Flow. No client secrets are stored on your device. Solutions and sketches are pushed directly to your repository.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg24),
              TextField(
                controller: _clientIdController,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'GitHub OAuth Client ID',
                  labelStyle: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                  hintText: 'e.g. Ov23li... or pass via --dart-define',
                  hintStyle: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextTertiary,
                  ),
                  filled: true,
                  fillColor: AppColors.darkSurfaceHigh,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdBorder,
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                ),
              ),
              if (flowState.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm8),
                Text(
                  flowState.errorMessage!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: 'Begin Device Flow Authorization',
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
        // 1. User profile card
        AppCard(
          child: Row(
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
                      '@${user.login}',
                      style: AppTypography.codeSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon:
                    const Icon(Icons.link_off_rounded, color: AppColors.error),
                tooltip: 'Disconnect',
                onPressed: _disconnect,
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xl24),

        // 2. Target Repository Settings
        Text(
          'TARGET REPOSITORY',
          style: AppTypography.codeSmall.copyWith(
            color: AppColors.primary,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm8),

        settingsAsync.when(
          loading: () => const Center(child: OrbitLoader(size: 30)),
          error: (err, _) => Text('Error loading settings: $err'),
          data: (settings) {
            if (_repoOwnerController.text.isEmpty &&
                settings.repoOwner.isNotEmpty) {
              _repoOwnerController.text = settings.repoOwner;
            }
            if (_repoNameController.text.isEmpty &&
                settings.repoName.isNotEmpty) {
              _repoNameController.text = settings.repoName;
            }

            final isConfigured =
                settings.repoOwner.isNotEmpty && settings.repoName.isNotEmpty;

            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          isConfigured
                              ? '${settings.repoOwner}/${settings.repoName}'
                              : 'No repository selected',
                          style: AppTypography.labelLarge.copyWith(
                            color: isConfigured
                                ? AppColors.darkTextPrimary
                                : AppColors.darkTextTertiary,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      TextButton.icon(
                        icon: const Icon(Icons.list_alt_rounded, size: 16),
                        label: const Text('Pick Repo'),
                        onPressed: _fetchAndSelectRepos,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _repoOwnerController,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Owner / Org',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      Expanded(
                        child: TextField(
                          controller: _repoNameController,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Repository',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md12),
                  TextField(
                    controller: _syncFolderController,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Sync Root Folder',
                      hintText: 'e.g. LeetCode',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md16),
                  AppButton(
                    text: 'Save Repository Target',
                    onPressed: _saveRepoConfig,
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: AppSpacing.xl24),

        // 3. Organization Preferences
        Text(
          'REPOSITORY LAYOUT & PREFERENCES',
          style: AppTypography.codeSmall.copyWith(
            color: AppColors.primary,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm8),

        settingsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (settings) {
            final db = ref.read(databaseProvider);

            return AppCard(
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
                      db.repoSettingsDao.updateSettings(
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
                      db.repoSettingsDao.updateSettings(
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
                      db.repoSettingsDao.updateSettings(
                        RepoSettingsCompanion(
                          syncNotesAndSketches: drift.Value(val),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: AppSpacing.xl24),

        // 4. Manual push all action
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Auto-Push Solves',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs4),
              Text(
                'Pushes all pending accepted solves to your configured GitHub repository using single atomic commits.',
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
                text: _isPushing ? 'Pushing...' : 'Push Pending Solves Now',
                isLoading: _isPushing,
                icon: Icons.cloud_upload_outlined,
                onPressed: _isPushing ? null : _pushAllPending,
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md16),

        // 5. Read-Only Repository History Import (WP2)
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
                'Import all historical LeetCode problems, statements, solutions, notes, and sketches from your GitHub repository (LeetHub-Neo layout).',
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
                onPressed:
                    _isImporting || _isPushing ? null : _importFromRepository,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
