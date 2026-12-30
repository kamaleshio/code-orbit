import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/features/integrations/domain/platform_sync_state.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Consolidated "Platforms & Accounts" section at the top of Settings covering
/// all 4 supported coding platforms (`LeetCode`, `Codeforces`, `CodeChef`, `HackerRank`).
class ConnectedPlatformsSection extends ConsumerWidget {
  const ConnectedPlatformsSection({
    super.key,
    required this.accounts,
  });

  final List<ConnectedAccountEntry> accounts;

  static const List<String> _platformOrder = [
    'leetcode',
    'codeforces',
    'codechef',
    'hackerrank',
  ];

  ConnectedAccountEntry? _findAccount(String platform) {
    final target = platform.toLowerCase();
    for (final a in accounts) {
      if (a.platform.trim().toLowerCase() == target) {
        return a;
      }
    }
    return null;
  }

  String _subtitleFor(PlatformAccountEntity entity) {
    if (!entity.isConnected) {
      return switch (entity.platform) {
        'leetcode' => 'Full WebView history or public stats sync',
        'codeforces' => 'Rating, rank & solved submissions via REST API',
        'codechef' => 'Public rating, stars & solved count check',
        'hackerrank' => 'Public badges & recent challenges check',
        _ => 'Tap to configure platform',
      };
    }

    final handle = '@${entity.username}';
    return switch (entity.platform) {
      'leetcode' =>
        '$handle · ${entity.mode == 'authenticated' ? 'Full WebView sync' : 'Public stats'} (${entity.importedCount} solves)',
      'codeforces' => '$handle · Official API (${entity.importedCount} solves)',
      'codechef' => '$handle · Public profile & manual log',
      'hackerrank' => '$handle · Badges & manual log',
      _ => handle,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSyncs = ref.watch(activeSyncPlatformsProvider);
    final entities = _platformOrder.map((p) {
      return PlatformAccountEntity.fromDb(
        p,
        _findAccount(p),
        isActivelySyncing: activeSyncs.contains(p),
      );
    }).toList();
    final noneLinked = entities.every((e) => !e.isConnected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 10),
          child: Text(
            'Platforms & Accounts',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA3A7AB),
            ),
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
                    'Connect LeetCode, Codeforces, CodeChef, or HackerRank here to view status, sync history, and manage credentials.',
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
                for (var i = 0; i < entities.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: Color(0xFF2C3033)),
                  _PlatformTile(
                    platform: entities[i].platform,
                    name: entities[i].displayName,
                    description: _subtitleFor(entities[i]),
                    statusLabel: entities[i].statusLabel,
                    statusColor: entities[i].statusColor,
                    actionLabel: entities[i].needsReauth
                        ? 'Reconnect'
                        : (entities[i].isConnected ? 'Manage' : 'Connect'),
                    onTapAction: () => context
                        .push('/settings/platform/${entities[i].platform}'),
                  ),
                ],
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
