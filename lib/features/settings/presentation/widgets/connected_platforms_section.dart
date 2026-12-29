import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/features/integrations/presentation/connect_account_sheet.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_login_webview.dart';
import 'package:codeorbit/features/integrations/presentation/manual_platform_connect_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Prominent "Connected Platforms" section placed near the top of Settings,
/// highlighting LeetCode, CodeChef, and HackerRank with honest API behavior.
class ConnectedPlatformsSection extends ConsumerWidget {
  const ConnectedPlatformsSection({
    super.key,
    required this.accounts,
  });

  final List<ConnectedAccountEntry> accounts;

  ConnectedAccountEntry? _findAccount(String platform) {
    final target = platform.toLowerCase();
    for (final a in accounts) {
      if (a.platform.trim().toLowerCase() == target) {
        return a;
      }
    }
    return null;
  }

  Future<void> _openLeetCodeManage(
    BuildContext context,
    WidgetRef ref,
    ConnectedAccountEntry account,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.darkBorder),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const PlatformLogo(platform: 'leetcode'),
              title: Text(
                'LeetCode (@${account.username})',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkTextPrimary,
                ),
              ),
              subtitle: Text(
                account.mode == 'authenticated'
                    ? 'Full WebView session sync active'
                    : 'Public profile sync active',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.darkBorderSubtle),
            ListTile(
              leading: const Icon(Icons.sync_rounded, color: AppColors.primary),
              title: const Text('Sync Now'),
              onTap: () async {
                Navigator.of(ctx).pop();
                final res = await ref
                    .read(syncEngineProvider)
                    .syncAccount(platform: 'leetcode');
                if (!context.mounted) return;
                if (res.success) {
                  AppSnackbar.showSuccess(
                    context,
                    'Synced LeetCode (+${res.importedCount} new solves).',
                  );
                } else {
                  AppSnackbar.showError(
                    context,
                    res.error ?? 'Could not sync LeetCode.',
                  );
                }
              },
            ),
            if (account.mode != 'authenticated' ||
                account.lastErrorCode == 'SESSION_EXPIRED')
              ListTile(
                leading:
                    const Icon(Icons.login_rounded, color: AppColors.primary),
                title: const Text('Sign in via LeetCode WebView'),
                subtitle: const Text(
                  'Import complete solve history & source code',
                  style: TextStyle(fontSize: 12),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => const LeetCodeLoginWebView(),
                    ),
                  );
                  ref.invalidate(connectedAccountsStreamProvider);
                },
              ),
            ListTile(
              leading: const Icon(
                Icons.settings_ethernet_rounded,
                color: AppColors.darkTextSecondary,
              ),
              title: const Text('Open All Integrations'),
              onTap: () {
                Navigator.of(ctx).pop();
                context.push('/settings/connected-accounts');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.link_off_rounded,
                color: AppColors.error,
              ),
              title: const Text(
                'Disconnect LeetCode',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () async {
                Navigator.of(ctx).pop();
                await ref.read(syncEngineProvider).disconnectAccount(
                      platform: 'leetcode',
                      deleteImportedData: false,
                    );
                ref.invalidate(connectedAccountsStreamProvider);
                if (context.mounted) {
                  AppSnackbar.showInfo(
                    context,
                    'Disconnected LeetCode. Local history preserved.',
                  );
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = _findAccount('leetcode');
    final cc = _findAccount('codechef');
    final hr = _findAccount('hackerrank');
    final noneLinked = lc == null && cc == null && hr == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Connected Platforms',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA3A7AB),
                  ),
                ),
              ),
              InkWell(
                onTap: () => context.push('/settings/connected-accounts'),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'All platforms',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (noneLinked)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.goldSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldBorder),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.hub_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Connect LeetCode for automatic sync, or link CodeChef and HackerRank handles for quick logging.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      height: 1.35,
                      color: Color(0xFFD8D1BA),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF191C22),
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                _PlatformTile(
                  platform: 'leetcode',
                  name: 'LeetCode',
                  description: lc != null
                      ? '@${lc.username} · ${lc.mode == 'authenticated' ? 'Full history sync' : 'Public stats sync'}'
                      : 'Sync accepted solves, problems & streaks',
                  statusLabel: lc == null
                      ? 'Not connected'
                      : (lc.lastErrorCode == 'SESSION_EXPIRED'
                          ? 'Needs login'
                          : 'Connected'),
                  statusColor: lc == null
                      ? AppColors.darkTextTertiary
                      : (lc.lastErrorCode == 'SESSION_EXPIRED'
                          ? AppColors.warning
                          : AppColors.easy),
                  actionLabel: lc == null ? 'Connect' : 'Manage',
                  onTapAction: () {
                    if (lc == null) {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const ConnectAccountSheet(
                          platform: 'leetcode',
                          displayName: 'LeetCode',
                        ),
                      );
                    } else {
                      _openLeetCodeManage(context, ref, lc);
                    }
                  },
                ),
                const Divider(height: 1, color: Color(0xFF2C3033)),
                _PlatformTile(
                  platform: 'codechef',
                  name: 'CodeChef',
                  description: cc != null
                      ? '@${cc.username} · Manual log & profile link'
                      : 'Link handle & log CodeChef solves manually',
                  statusLabel: cc != null ? 'Linked' : 'Manual only',
                  statusColor:
                      cc != null ? AppColors.easy : AppColors.darkTextTertiary,
                  actionLabel: cc != null ? 'Manage' : 'Connect',
                  onTapAction: () => ManualPlatformConnectDialog.show(
                    context,
                    platform: 'codechef',
                    displayName: 'CodeChef',
                    existingAccount: cc,
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF2C3033)),
                _PlatformTile(
                  platform: 'hackerrank',
                  name: 'HackerRank',
                  description: hr != null
                      ? '@${hr.username} · Manual log & profile link'
                      : 'Link handle & log HackerRank solves manually',
                  statusLabel: hr != null ? 'Linked' : 'Manual only',
                  statusColor:
                      hr != null ? AppColors.easy : AppColors.darkTextTertiary,
                  actionLabel: hr != null ? 'Manage' : 'Connect',
                  onTapAction: () => ManualPlatformConnectDialog.show(
                    context,
                    platform: 'hackerrank',
                    displayName: 'HackerRank',
                    existingAccount: hr,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlatformTile extends StatelessWidget {
  const _PlatformTile({
    required this.platform,
    required this.name,
    required this.description,
    required this.statusLabel,
    required this.statusColor,
    required this.actionLabel,
    required this.onTapAction,
  });

  final String platform;
  final String name;
  final String description;
  final String statusLabel;
  final Color statusColor;
  final String actionLabel;
  final VoidCallback onTapAction;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapAction,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 62),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              PlatformLogo(platform: platform),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFFA3A7AB),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B281A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF534727)),
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
