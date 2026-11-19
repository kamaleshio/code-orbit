import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:flutter/material.dart';

/// Branded crash recovery widget replacing default red/grey error screens.
///
/// Provides a graceful recovery UI with error diagnostic details and a
/// working Restart action that restores normal application operation.
class AppRecoveryScreen extends StatefulWidget {
  const AppRecoveryScreen({
    required this.details,
    this.onRestart,
    super.key,
  });

  final FlutterErrorDetails details;
  final VoidCallback? onRestart;

  @override
  State<AppRecoveryScreen> createState() => _AppRecoveryScreenState();
}

class _AppRecoveryScreenState extends State<AppRecoveryScreen> {
  bool _showDetails = false;

  void _handleRestart() {
    if (widget.onRestart != null) {
      widget.onRestart!();
      return;
    }

    final nav = Navigator.maybeOf(context);
    if (nav != null && nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.pagePadding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const OrbitLogo(size: 80),
                  const SizedBox(height: AppSpacing.lg24),
                  Text(
                    'Orbit Stumbled',
                    style: AppTypography.headingLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm8),
                  Text(
                    'An unexpected interface error occurred. No practice data was lost.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg24),
                  AppButton(
                    text: 'Restart Code Orbit',
                    icon: Icons.refresh_rounded,
                    onPressed: _handleRestart,
                  ),
                  const SizedBox(height: AppSpacing.md16),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _showDetails = !_showDetails;
                      });
                    },
                    icon: Icon(
                      _showDetails
                          ? Icons.expand_less_rounded
                          : Icons.bug_report_outlined,
                      color: AppColors.darkTextSecondary,
                      size: 18,
                    ),
                    label: Text(
                      _showDetails ? 'Hide Details' : 'View Diagnostics',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ),
                  if (_showDetails) ...[
                    const SizedBox(height: AppSpacing.sm8),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md12),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        border: Border.all(color: AppColors.darkBorder),
                        borderRadius: AppRadii.cardRadius,
                      ),
                      child: Text(
                        widget.details.exceptionAsString(),
                        style: AppTypography.codeSmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
