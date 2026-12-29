import 'package:codeorbit/core/constants/developer_config.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/utils/url_validator.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:flutter/material.dart';

/// Compact "About the Developer" section placed at the absolute bottom of Settings.
class AboutDeveloperCard extends StatelessWidget {
  const AboutDeveloperCard({
    super.key,
    this.info = kDeveloperInfo,
  });

  final DeveloperInfo info;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 10),
          child: Text(
            'About the Developer',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA3A7AB),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF191C22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF282D35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.goldTileBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.goldBorder),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      info.name.isNotEmpty ? info.name[0].toUpperCase() : 'K',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          info.role,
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
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _DeveloperActionTile(
                      platformLogo: 'github',
                      label: 'GitHub',
                      onTap: () =>
                          UrlValidator.launchWebUrl(context, info.githubUrl),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DeveloperActionTile(
                      platformLogo: 'linkedin',
                      label: 'LinkedIn',
                      onTap: () =>
                          UrlValidator.launchWebUrl(context, info.linkedinUrl),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DeveloperActionTile(
                      icon: Icons.code_rounded,
                      label: 'View Repository',
                      onTap: () => UrlValidator.launchWebUrl(
                          context, info.repositoryUrl),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DeveloperActionTile(
                      icon: Icons.call_split_rounded,
                      label: 'Fork & Contribute',
                      accentColor: AppColors.primary,
                      onTap: () => UrlValidator.launchWebUrl(
                          context, info.forkRepositoryUrl),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeveloperActionTile extends StatelessWidget {
  const _DeveloperActionTile({
    this.platformLogo,
    this.icon,
    required this.label,
    required this.onTap,
    this.accentColor,
  });

  final String? platformLogo;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = accentColor ?? AppColors.darkTextPrimary;
    return Material(
      color: const Color(0xFF22262E),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor != null
                  ? const Color(0xFF534727)
                  : const Color(0xFF2E333D),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (platformLogo != null)
                PlatformLogo(
                  platform: platformLogo!,
                  size: 15,
                  boxSize: 22,
                )
              else
                Icon(
                  icon ?? Icons.open_in_new_rounded,
                  size: 16,
                  color: accentColor ?? AppColors.primary,
                ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: effectiveColor,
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
