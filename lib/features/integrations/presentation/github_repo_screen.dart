import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/skeleton_system.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/sync/github_sync_pipeline.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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
  static final RegExp _validRepoNamePattern =
      RegExp(r'^[A-Za-z0-9._-]{1,100}$');

  final _existingRepoController = TextEditingController();
  final _repoSearchController = TextEditingController();
  final _newRepoNameController =
      TextEditingController(text: 'code-orbit-solutions');
  final _newRepoDescController = TextEditingController();
  final _newRepoFocusNode = FocusNode();
  final _syncFolderController = TextEditingController(text: 'solutions');

  bool _allowPrivateRepos = false;
  bool _useExistingMode = true;
  bool? _createPrivateOverride;
  bool _initNewRepoWithReadme = true;
  bool? _connectedRepoIsPrivate;
  bool _editingRepoSelection = false;

  bool _isVerifyingRepo = false;
  String? _repoActionError;
  String? _repoAlreadyExistsName;
  bool _repoNeedsPrivateReauth = false;

  // Paginated repository browser state
  List<GitHubRepoSummary> _loadedRepos = const [];
  int _reposPage = 0;
  bool _reposHasMore = false;
  bool _isLoadingRepos = false;
  String? _reposLoadError;
  String _loadedReposForLogin = '';

  bool _isTestingConnection = false;
  List<GitHubConnectionCheckItem> _connectionChecks = const [];

  bool _isPushing = false;
  String? _pushStatusMessage;
  GitHubBatchPushResult? _lastBatchResult;

  Timer? _countdownTimer;
  Duration _remainingExpiry = Duration.zero;
  String? _activeCountdownDeviceCode;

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
    _countdownTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _existingRepoController.dispose();
    _repoSearchController.dispose();
    _newRepoNameController.dispose();
    _newRepoDescController.dispose();
    _newRepoFocusNode.dispose();
    _syncFolderController.dispose();
    super.dispose();
  }

  void _syncExpiryCountdown(GitHubDeviceFlowState flowState) {
    final isPairing = flowState.status == DeviceFlowStatus.codeReceived ||
        flowState.status == DeviceFlowStatus.polling;
    final resp = flowState.deviceCodeResponse;
    if (!isPairing || resp == null) {
      if (_countdownTimer != null) {
        _countdownTimer?.cancel();
        _countdownTimer = null;
        _activeCountdownDeviceCode = null;
      }
      return;
    }

    if (_activeCountdownDeviceCode == resp.deviceCode &&
        _countdownTimer != null) {
      return;
    }

    _activeCountdownDeviceCode = resp.deviceCode;
    _countdownTimer?.cancel();
    final expiresAt = flowState.expiresAt;
    if (expiresAt == null) {
      _remainingExpiry = Duration(seconds: resp.expiresIn);
      return;
    }

    _remainingExpiry = expiresAt.difference(DateTime.now());
    if (_remainingExpiry.isNegative) {
      _remainingExpiry = Duration.zero;
    }
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = expiresAt.difference(DateTime.now());
      if (left <= Duration.zero) {
        timer.cancel();
        setState(() => _remainingExpiry = Duration.zero);
      } else {
        setState(() => _remainingExpiry = left);
      }
    });
  }

  String _formatCountdown(Duration d) {
    final totalSec = d.inSeconds < 0 ? 0 : d.inSeconds;
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _ensureInitialReposLoaded(GitHubUser user) {
    if (_loadedReposForLogin == user.login || _isLoadingRepos) return;
    _loadedReposForLogin = user.login;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_fetchReposPage(reset: true));
      }
    });
  }

  Future<void> _fetchReposPage({bool reset = false}) async {
    if (_isLoadingRepos) return;
    final nextPage = reset ? 1 : _reposPage + 1;
    setState(() {
      _isLoadingRepos = true;
      _reposLoadError = null;
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final result = await gitClient
          .listUserRepositoriesPaged(page: nextPage, perPage: 30)
          .timeout(AsyncTimeout.networkTimeout);

      if (!mounted) return;
      final existingFullNames = reset
          ? <String>{}
          : _loadedRepos.map((r) => r.fullName.toLowerCase()).toSet();
      final merged = reset
          ? List<GitHubRepoSummary>.from(result.repos)
          : [
              ..._loadedRepos,
              ...result.repos.where(
                (r) => !existingFullNames.contains(r.fullName.toLowerCase()),
              ),
            ];

      setState(() {
        _isLoadingRepos = false;
        _loadedRepos = merged;
        _reposPage = nextPage;
        _reposHasMore = result.hasMore;
      });
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _isLoadingRepos = false;
          _reposLoadError =
              'Request timed out after 15 seconds. Please try again.';
        });
      }
    } catch (e) {
      if (mounted) {
        if (e is GitHubAuthException && e.errorCode == '401' ||
            e is GitDataException && e.statusCode == 401) {
          await ref.read(secureStoreProvider).deleteGitHubToken();
          await ref
              .read(gitHubReconnectRequiredProvider.notifier)
              .setRequired(required: true);
          ref.invalidate(gitHubUserFutureProvider);
          return;
        }
        setState(() {
          _isLoadingRepos = false;
          _reposLoadError = GitHubErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  Future<void> _startDeviceFlow({bool? allowPrivateOverride}) async {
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
    unawaited(HapticFeedback.lightImpact());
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
      final summary = await gitClient
          .verifyRepoAccess(parsed.owner, parsed.repo)
          .timeout(AsyncTimeout.networkTimeout);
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
        setState(() {
          _isVerifyingRepo = false;
          _editingRepoSelection = false;
          _existingRepoController.text = summary.fullName;
        });
        AppSnackbar.showSuccess(
          context,
          'Connected ${summary.fullName} (${summary.defaultBranch}).',
        );
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _repoActionError =
              'Request timed out after 15 seconds. Please try again.';
        });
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
    if (repoName.isEmpty ||
        repoName == '.' ||
        repoName == '..' ||
        !_validRepoNamePattern.hasMatch(repoName)) {
      setState(() {
        _repoActionError =
            'Enter a valid repository name (letters, numbers, ".", "-", "_"; no spaces or slashes).';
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
      final summary = await gitClient
          .createRepository(
            name: repoName,
            description: _newRepoDescController.text.trim(),
            isPrivate: wantPrivate,
            initReadme: _initNewRepoWithReadme,
          )
          .timeout(AsyncTimeout.networkTimeout);
      await _saveRepoSettings(summary);
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _editingRepoSelection = false;
          _existingRepoController.text = summary.fullName;
        });
        AppSnackbar.showSuccess(
          context,
          'Created and connected ${summary.fullName}.',
        );
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _isVerifyingRepo = false;
          _repoActionError =
              'Request timed out after 15 seconds. Please try again.';
        });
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
    await ref
        .read(gitHubRepoSkippedProvider.notifier)
        .setSkipped(skipped: false);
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
    ref.invalidate(repoSettingsStreamProvider);
  }

  Future<void> _testConnection(RepoSettingsEntry settings) async {
    setState(() {
      _isTestingConnection = true;
      _connectionChecks = const [];
    });

    try {
      final gitClient = ref.read(gitDataClientProvider);
      final checks = await gitClient
          .testConnectionChecks(
            owner: settings.repoOwner,
            repo: settings.repoName,
            branch: settings.defaultBranch,
          )
          .timeout(AsyncTimeout.networkTimeout);
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _connectionChecks = checks;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _connectionChecks = const [
            GitHubConnectionCheckItem(
              label: 'Connection test',
              passed: false,
              detail: 'Request timed out after 15 seconds. Please try again.',
              fixHint: 'Check internet connectivity and retry.',
            ),
          ];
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
    List<GitHubRepoSummary> initialRepos,
  ) async {
    var query = '';
    var modalRepos = List<GitHubRepoSummary>.from(initialRepos);
    var modalPage = _reposPage > 0 ? _reposPage : 1;
    var modalHasMore = _reposHasMore;
    var modalLoading = false;
    String? modalError;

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
                ? modalRepos
                : modalRepos
                    .where((r) => r.fullName
                        .toLowerCase()
                        .contains(query.trim().toLowerCase()))
                    .toList();

            Future<void> loadNextPage() async {
              if (modalLoading) return;
              setModalState(() {
                modalLoading = true;
                modalError = null;
              });
              try {
                final gitClient = ref.read(gitDataClientProvider);
                final res = await gitClient
                    .listUserRepositoriesPaged(
                      page: modalPage + 1,
                      perPage: 30,
                    )
                    .timeout(AsyncTimeout.networkTimeout);
                final existing =
                    modalRepos.map((r) => r.fullName.toLowerCase()).toSet();
                modalRepos = [
                  ...modalRepos,
                  ...res.repos.where(
                    (r) => !existing.contains(r.fullName.toLowerCase()),
                  ),
                ];
                modalPage += 1;
                modalHasMore = res.hasMore;
                modalLoading = false;
                if (ctx.mounted) setModalState(() {});
              } catch (e) {
                modalLoading = false;
                modalError = GitHubErrorMapper.toFriendlyMessage(e);
                if (ctx.mounted) setModalState(() {});
              }
            }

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
                              itemCount:
                                  filtered.length + (modalHasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= filtered.length) {
                                  return Padding(
                                    padding:
                                        const EdgeInsets.all(AppSpacing.md16),
                                    child: AppButton(
                                      text: modalLoading
                                          ? 'Loading...'
                                          : 'Load more repositories',
                                      variant: AppButtonVariant.outlined,
                                      isLoading: modalLoading,
                                      onPressed: loadNextPage,
                                    ),
                                  );
                                }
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
                                    'Branch: ${r.defaultBranch}',
                                    style: AppTypography.codeSmall.copyWith(
                                      fontSize: 12,
                                      color: AppColors.darkTextTertiary,
                                    ),
                                  ),
                                  trailing: Container(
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
                                      r.isPrivate ? 'Private' : 'Public',
                                      style: AppTypography.labelSmall.copyWith(
                                        fontSize: 11,
                                        color: AppColors.darkTextPrimary,
                                      ),
                                    ),
                                  ),
                                  onTap: () => Navigator.of(ctx).pop(r),
                                );
                              },
                            ),
                    ),
                    if (modalError != null)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md12),
                        child: Text(
                          modalError!,
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.error),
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
      final repos = _loadedRepos.isNotEmpty
          ? _loadedRepos
          : await gitClient
              .listUserRepositories()
              .timeout(AsyncTimeout.networkTimeout);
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
        AppSnackbar.showError(
          context,
          GitHubErrorMapper.toFriendlyMessage(e),
          actionLabel: 'Retry',
          onAction: () => _fetchAndSelectRepos(user),
        );
      }
    }
  }

  Future<void> _pushAllPending({bool onlyFailed = false}) async {
    setState(() {
      _isPushing = true;
      _pushStatusMessage = onlyFailed
          ? 'Retrying failed pushes...'
          : 'Preparing pending solves...';
    });

    try {
      final pipeline = ref.read(githubSyncPipelineProvider);
      Future<GitHubBatchPushResult> run() => onlyFailed
          ? pipeline.pushOnlyFailed(
              onProgress: (p) {
                if (mounted && p.totalCount > 0) {
                  setState(() {
                    _pushStatusMessage =
                        'Retrying ${p.currentIndex}/${p.totalCount}: ${p.currentProblemTitle}';
                  });
                }
              },
            )
          : pipeline.pushAllPending(
              onProgress: (p) {
                if (mounted && p.totalCount > 0) {
                  setState(() {
                    _pushStatusMessage =
                        'Pushing ${p.currentIndex}/${p.totalCount}: ${p.currentProblemTitle}';
                  });
                }
              },
            );

      final result = await run();

      ref.invalidate(gitHubLastPushSummaryProvider);

      if (!mounted) return;
      setState(() {
        _isPushing = false;
        _pushStatusMessage = null;
        _lastBatchResult = result;
      });

      if (result.failed == 0 && result.pushed > 0) {
        AppSnackbar.showSuccess(
          context,
          'Verified ${result.pushed} pushed (${result.updated} updated, ${result.skipped} unchanged, ${result.codeMissingCount} skipped missing code) to ${result.repoFullName}.',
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
        final joined = result.errors.join(' ');
        if (joined.contains('Sign in again')) {
          await ref
              .read(gitHubReconnectRequiredProvider.notifier)
              .setRequired(required: true);
          ref.invalidate(gitHubUserFutureProvider);
        }
        if (!mounted) return;
        AppSnackbar.showError(
          context,
          'Verified ${result.pushed} pushed, ${result.failed} failed, ${result.remaining} remaining.',
          actionLabel: 'Retry failed',
          onAction: () => _pushAllPending(onlyFailed: true),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPushing = false;
        _pushStatusMessage = null;
      });
      AppSnackbar.showError(
        context,
        GitHubErrorMapper.toFriendlyMessage(e),
        actionLabel: 'Retry',
        onAction: () => _pushAllPending(onlyFailed: onlyFailed),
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
            'How to fix: Sync from your LeetCode GitHub solution repository, import a JSON/CSV export in Connected Accounts, or add code manually inside the problem workspace. Codeforces submissions do not expose source code via the public API.',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13,
              color: AppColors.darkTextSecondary,
            ),
          ),
        ),
        actions: [
          AppButton(
            text: 'OK',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _disconnect({bool startNewSignIn = false}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          startNewSignIn ? 'Switch GitHub account?' : 'Disconnect GitHub?',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          startNewSignIn
              ? 'This signs out of the current GitHub account and lets you connect a different account.'
              : 'This removes your stored GitHub token from secure storage and clears the connected repository target.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: startNewSignIn ? 'Switch account' : 'Disconnect',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor:
                startNewSignIn ? AppColors.primary : AppColors.error,
            onPressed: () => Navigator.of(ctx).pop(true),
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
          _loadedRepos = const [];
          _loadedReposForLogin = '';
          _editingRepoSelection = false;
        });
        if (!startNewSignIn) {
          AppSnackbar.showSuccess(context, 'Disconnected GitHub account.');
        }
      }
    }
  }

  Future<void> _skipRepoForNow() async {
    await ref.read(githubDeviceFlowProvider.notifier).skipRepoSelection();
    if (!mounted) return;
    setState(() {
      _editingRepoSelection = false;
    });
    AppSnackbar.showInfo(
      context,
      'Skipped GitHub repository setup. You can connect one anytime in Settings.',
    );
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
    final reconnectRequired = ref.watch(gitHubReconnectRequiredProvider);
    final repoSkipped = ref.watch(gitHubRepoSkippedProvider);
    final l10n = AppLocalizations.of(context);

    _syncExpiryCountdown(flowState);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(
          reconnectRequired
              ? (l10n?.reconnectGitHub ?? 'Reconnect GitHub')
              : 'Connect GitHub',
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
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: OrbitPullRefreshView(
            onRefresh: () async {
              ref.invalidate(gitHubUserFutureProvider);
              ref.invalidate(gitHubLastPushSummaryProvider);
              await ref
                  .read(gitHubUserFutureProvider.future)
                  .catchError((_) => null);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              children: [
                userAsync.when(
                  loading: () => const SkeletonPulseScope(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm8),
                      child: SkeletonCard(height: 180),
                    ),
                  ),
                  error: (err, _) => AppStateView(
                    kind: AppStateKind.gitHubFailure,
                    title: 'GitHub connection error',
                    message: GitHubErrorMapper.toFriendlyMessage(err),
                    actionLabel: l10n?.retryAction ?? 'Retry',
                    onAction: () => ref.invalidate(gitHubUserFutureProvider),
                    secondaryActionLabel:
                        l10n?.reconnectGitHub ?? 'Reconnect GitHub',
                    onSecondaryAction: _disconnect,
                  ),
                  data: (user) {
                    if (user == null) {
                      return _buildPairingView(
                        flowState,
                        reconnectRequired: reconnectRequired,
                        l10n: l10n,
                      );
                    }
                    _ensureInitialReposLoaded(user);
                    return _buildConnectedView(
                      user,
                      settingsAsync,
                      lastPushAsync.valueOrNull ??
                          const GitHubLastPushSummary(),
                      repoSkipped: repoSkipped,
                      l10n: l10n,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPairingView(
    GitHubDeviceFlowState flowState, {
    required bool reconnectRequired,
    AppLocalizations? l10n,
  }) {
    if (flowState.status == DeviceFlowStatus.codeReceived ||
        flowState.status == DeviceFlowStatus.polling) {
      final code = flowState.deviceCodeResponse!.userCode;
      final uri = flowState.deviceCodeResponse!.verificationUri;
      final countdownLabel = _formatCountdown(_remainingExpiry);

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
            const SizedBox(height: AppSpacing.sm8),
            Text(
              l10n?.codeExpiresIn(countdownLabel) ??
                  'Expires in $countdownLabel',
              style: AppTypography.codeSmall.copyWith(
                fontSize: 12,
                color: _remainingExpiry.inSeconds <= 60
                    ? AppColors.warning
                    : AppColors.darkTextSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md16),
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
              text: l10n?.copyCode ?? 'Copy Code',
              variant: AppButtonVariant.outlined,
              icon: Icons.copy_rounded,
              onPressed: () => _copyUserCode(code),
            ),
            const SizedBox(height: AppSpacing.sm8),
            AppButton(
              text: l10n?.openGitHub ?? 'Open GitHub',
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
                const OrbitLoader(size: 16),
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
            AppButton(
              text: l10n?.cancelAction ?? 'Cancel',
              variant: AppButtonVariant.text,
              foregroundColor: AppColors.darkTextSecondary,
              isFullWidth: false,
              onPressed: () =>
                  ref.read(githubDeviceFlowProvider.notifier).cancel(),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reconnectRequired) ...[
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md12),
            padding: const EdgeInsets.all(AppSpacing.md12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: AppRadii.smBorder,
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm8),
                Expanded(
                  child: Text(
                    'Your previous GitHub token was revoked or expired and has been cleared. Tap Reconnect GitHub to authorize again.',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
                      reconnectRequired
                          ? (l10n?.reconnectGitHub ?? 'Reconnect GitHub')
                          : 'Sign in to GitHub',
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
              Material(
                color: AppColors.darkSurfaceHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadii.smBorder,
                  side: const BorderSide(color: AppColors.darkBorderSubtle),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          l10n?.allowPrivateRepos ??
                              'Allow private repositories',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n?.scopeDifferenceHint ??
                              'Default requests public_repo (public repos only). Turn on to request repo scope (required for private repositories).',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        value: _allowPrivateRepos,
                        activeColor: AppColors.primary,
                        onChanged: (val) =>
                            setState(() => _allowPrivateRepos = val),
                      ),
                    ],
                  ),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        flowState.errorMessage!,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 13,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm8),
                      AppButton(
                        text: l10n?.retryAction ?? 'Retry',
                        variant: AppButtonVariant.outlined,
                        isFullWidth: false,
                        foregroundColor: AppColors.error,
                        borderColor: AppColors.error,
                        onPressed: _startDeviceFlow,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg24),
              AppButton(
                text: reconnectRequired
                    ? (l10n?.reconnectGitHub ?? 'Reconnect GitHub')
                    : 'Sign in with GitHub',
                icon: Icons.login_rounded,
                isLoading: flowState.status == DeviceFlowStatus.requesting,
                onPressed: _startDeviceFlow,
              ),
              const SizedBox(height: AppSpacing.sm8),
              AppButton(
                text: l10n?.skipForNowAction ?? 'Skip for now',
                variant: AppButtonVariant.text,
                foregroundColor: AppColors.darkTextSecondary,
                onPressed: () {
                  unawaited(_skipRepoForNow());
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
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
    GitHubLastPushSummary lastPush, {
    required bool repoSkipped,
    AppLocalizations? l10n,
  }) {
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
        // 1. Authenticated user profile + granted scope + Disconnect / Switch account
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
                          '@${user.login} · ${user.hasPrivateAccess ? 'Scope: repo (public + private)' : 'Scope: public_repo (public only)'}',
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
              const SizedBox(height: AppSpacing.md12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: l10n?.switchAccountAction ?? 'Switch account',
                      variant: AppButtonVariant.outlined,
                      icon: Icons.switch_account_outlined,
                      onPressed: () => _disconnect(startNewSignIn: true),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm8),
                  Expanded(
                    child: AppButton(
                      text: l10n?.disconnectAction ?? 'Disconnect',
                      variant: AppButtonVariant.outlined,
                      icon: Icons.link_off_rounded,
                      foregroundColor: AppColors.error,
                      borderColor: AppColors.error.withValues(alpha: 0.6),
                      onPressed: () => _disconnect(startNewSignIn: false),
                    ),
                  ),
                ],
              ),
              if (!user.hasPrivateAccess) ...[
                const SizedBox(height: AppSpacing.sm8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    text: 'Re-authorize with private access',
                    variant: AppButtonVariant.text,
                    icon: Icons.lock_open_rounded,
                    isFullWidth: false,
                    onPressed: _reauthorizeWithPrivateAccess,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg20),

        // 2. Connected Repository Card + Diagnostics + Repository Options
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
            final showRepoOptions =
                !isConfigured && !repoSkipped || _editingRepoSelection;
            final repoSearch = _repoSearchController.text.trim().toLowerCase();
            final visibleRepos = repoSearch.isEmpty
                ? _loadedRepos
                : _loadedRepos
                    .where((r) => r.fullName.toLowerCase().contains(repoSearch))
                    .toList();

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
                                AppButton(
                                  text: lastPush.needsPrivateReauth
                                      ? 'Fix Scope'
                                      : 'Fix',
                                  variant: AppButtonVariant.text,
                                  isFullWidth: false,
                                  onPressed: lastPush.needsPrivateReauth
                                      ? _reauthorizeWithPrivateAccess
                                      : () => _testConnection(settings),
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
                              AppButton(
                                text: 'How to fix',
                                variant: AppButtonVariant.text,
                                isFullWidth: false,
                                onPressed: () =>
                                    _showCodeMissingFixSheet(codeMissingTitles),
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
                                    AppButton(
                                      text: 'Re-authorize',
                                      variant: AppButtonVariant.text,
                                      isFullWidth: false,
                                      onPressed: _reauthorizeWithPrivateAccess,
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
                        if (_lastBatchResult != null) ...[
                          const SizedBox(height: AppSpacing.sm8),
                          Text(
                            'Last push breakdown: ${_lastBatchResult!.pushed} pushed '
                            '(${_lastBatchResult!.updated} updated) • '
                            '${_lastBatchResult!.skipped} unchanged • '
                            '${_lastBatchResult!.codeMissingCount} missing code • '
                            '${_lastBatchResult!.failed} failed • '
                            '${_lastBatchResult!.remaining} remaining',
                            style: AppTypography.codeSmall.copyWith(
                              fontSize: 11,
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md12),
                        Wrap(
                          spacing: AppSpacing.sm8,
                          runSpacing: AppSpacing.sm8,
                          children: [
                            AppButton(
                              text: 'Test connection',
                              variant: AppButtonVariant.outlined,
                              isFullWidth: false,
                              isLoading: _isTestingConnection,
                              icon: Icons.verified_outlined,
                              onPressed: () => _testConnection(settings),
                            ),
                            AppButton(
                              text: _isPushing ? 'Pushing...' : 'Push all now',
                              isFullWidth: false,
                              isLoading: _isPushing,
                              icon: Icons.cloud_upload_outlined,
                              onPressed: _pushAllPending,
                            ),
                            if ((_lastBatchResult?.failed ?? 0) > 0)
                              AppButton(
                                text:
                                    'Retry failed (${_lastBatchResult!.failed})',
                                variant: AppButtonVariant.outlined,
                                isFullWidth: false,
                                isLoading: _isPushing,
                                icon: Icons.refresh_rounded,
                                onPressed: () =>
                                    _pushAllPending(onlyFailed: true),
                              ),
                            AppButton(
                              text: _editingRepoSelection
                                  ? 'Hide repo options'
                                  : (l10n?.changeRepository ??
                                      'Change repository'),
                              variant: AppButtonVariant.outlined,
                              isFullWidth: false,
                              icon: Icons.swap_horiz_rounded,
                              onPressed: () => setState(() {
                                _editingRepoSelection = !_editingRepoSelection;
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg20),
                ] else if (repoSkipped && !_editingRepoSelection) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Repository Setup Skipped',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.changeRepoLaterNote ??
                              'You can change or connect a repository anytime from Settings.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md12),
                        AppButton(
                          text: l10n?.changeRepository ?? 'Change repository',
                          variant: AppButtonVariant.outlined,
                          onPressed: () =>
                              setState(() => _editingRepoSelection = true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg20),
                ],

                if (showRepoOptions || isConfigured) ...[
                  Text(
                    'Target Repository',
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n?.changeRepoLaterNote ??
                        'You can change your repository anytime from Settings.',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12,
                      color: AppColors.darkTextSecondary,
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
                              label: Text(
                                l10n?.useExistingRepo ?? 'Use existing repo',
                              ),
                              selected: _useExistingMode,
                              onSelected: (_) => setState(() {
                                _useExistingMode = true;
                                _repoActionError = null;
                                _repoAlreadyExistsName = null;
                                _repoNeedsPrivateReauth = false;
                              }),
                            ),
                            ChoiceChip(
                              label: Text(
                                l10n?.createNewRepo ?? 'Create new repo',
                              ),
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
                            child: AppButton(
                              text: 'Pick from my repos',
                              variant: AppButtonVariant.text,
                              icon: Icons.search_rounded,
                              isFullWidth: false,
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
                          const SizedBox(height: AppSpacing.md16),
                          TextField(
                            controller: _repoSearchController,
                            onChanged: (_) => setState(() {}),
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Filter your repositories...',
                              prefixIcon: Icon(Icons.search_rounded, size: 18),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm8),
                          if (_isLoadingRepos && _loadedRepos.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.md12),
                              child: Center(child: OrbitLoader(size: 28)),
                            )
                          else if (_reposLoadError != null &&
                              _loadedRepos.isEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  _reposLoadError!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm8),
                                AppButton(
                                  text: l10n?.retryAction ?? 'Retry',
                                  variant: AppButtonVariant.outlined,
                                  onPressed: () => _fetchReposPage(reset: true),
                                ),
                              ],
                            )
                          else if (visibleRepos.isNotEmpty) ...[
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 240),
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: visibleRepos.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final r = visibleRepos[index];
                                  final isCurrent = isConfigured &&
                                      r.fullName.toLowerCase() ==
                                          '${settings.repoOwner}/${settings.repoName}'
                                              .toLowerCase();
                                  return ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(
                                      r.isPrivate
                                          ? Icons.lock_outline
                                          : Icons.public,
                                      size: 18,
                                      color: isCurrent
                                          ? AppColors.primary
                                          : AppColors.darkTextSecondary,
                                    ),
                                    title: Text(
                                      r.fullName,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.darkTextPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      'Branch: ${r.defaultBranch}',
                                      style: AppTypography.codeSmall.copyWith(
                                        fontSize: 11,
                                        color: AppColors.darkTextTertiary,
                                      ),
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkSurfaceHigh,
                                        borderRadius: AppRadii.fullBorder,
                                        border: Border.all(
                                          color: isCurrent
                                              ? AppColors.primary
                                              : AppColors.darkBorderSubtle,
                                        ),
                                      ),
                                      child: Text(
                                        r.isPrivate ? 'Private' : 'Public',
                                        style:
                                            AppTypography.labelSmall.copyWith(
                                          fontSize: 11,
                                          color: isCurrent
                                              ? AppColors.primary
                                              : AppColors.darkTextSecondary,
                                        ),
                                      ),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _existingRepoController.text =
                                            r.fullName;
                                      });
                                      unawaited(
                                        _connectExistingRepo(
                                          user,
                                          overrideInput: r.fullName,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                            if (_reposHasMore) ...[
                              const SizedBox(height: AppSpacing.sm8),
                              AppButton(
                                text: l10n?.loadMoreRepos ??
                                    'Load more repositories',
                                variant: AppButtonVariant.outlined,
                                isLoading: _isLoadingRepos,
                                onPressed: () => _fetchReposPage(reset: false),
                              ),
                            ],
                          ],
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
                          TextField(
                            controller: _newRepoDescController,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: InputDecoration(
                              labelText: l10n?.repoDescriptionLabel ??
                                  'Description (optional)',
                              hintText:
                                  'Coding practice solutions synced by Code Orbit',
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
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(
                              l10n?.initWithReadmeLabel ??
                                  'Initialize with README',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.darkTextPrimary,
                              ),
                            ),
                            value: _initNewRepoWithReadme,
                            activeColor: AppColors.primary,
                            onChanged: (v) =>
                                setState(() => _initNewRepoWithReadme = v),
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
                        if (!isConfigured) ...[
                          const SizedBox(height: AppSpacing.sm8),
                          AppButton(
                            text: l10n?.skipForNowAction ?? 'Skip for now',
                            variant: AppButtonVariant.text,
                            foregroundColor: AppColors.darkTextSecondary,
                            onPressed: _skipRepoForNow,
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
                                  AppButton(
                                    text: 'Re-authorize with private access',
                                    icon: Icons.lock_open_rounded,
                                    onPressed: _reauthorizeWithPrivateAccess,
                                  ),
                                ],
                                if (_repoAlreadyExistsName != null) ...[
                                  const SizedBox(height: AppSpacing.sm8),
                                  Wrap(
                                    spacing: AppSpacing.sm8,
                                    runSpacing: AppSpacing.sm8,
                                    children: [
                                      AppButton(
                                        text: 'Use existing repo',
                                        variant: AppButtonVariant.text,
                                        isFullWidth: false,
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
                                      ),
                                      AppButton(
                                        text: 'Pick another name',
                                        variant: AppButtonVariant.text,
                                        isFullWidth: false,
                                        onPressed: () {
                                          setState(() {
                                            _repoActionError = null;
                                            _repoAlreadyExistsName = null;
                                          });
                                          _newRepoFocusNode.requestFocus();
                                        },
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
                ],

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
              ],
            );
          },
        ),
      ],
    );
  }
}
