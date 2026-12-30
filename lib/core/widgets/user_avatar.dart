import 'dart:io';

import 'package:codeorbit/core/services/profile_photo_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Circular user avatar widget displaying the persisted user photo (center-cropped
/// via [BoxFit.cover]) or cleanly falling back to uppercase initials on failure
/// or absence. Never conflates the Code Orbit app logo with the user's photo.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.photoPath,
    this.size = 72,
    this.borderColor = const Color(0xFF534727),
    this.borderWidth = 3,
    this.backgroundColor = const Color(0xFF332D1B),
    this.initialsColor = AppColors.primary,
    this.showEditBadge = false,
    this.onTap,
    this.semanticLabel,
  });

  final String initials;
  final String? photoPath;
  final double size;
  final Color borderColor;
  final double borderWidth;
  final Color backgroundColor;
  final Color initialsColor;
  final bool showEditBadge;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final File? photoFile = ProfilePhotoService.resolveReadableFile(photoPath);
    final displayInitials =
        initials.trim().isNotEmpty ? initials.trim().toUpperCase() : 'CO';

    final Widget fallback = Center(
      child: Text(
        displayInitials,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: (size * 0.36).clamp(13.0, 34.0),
          fontWeight: FontWeight.w700,
          color: initialsColor,
        ),
      ),
    );

    final Widget avatarCircle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
      ),
      child: ClipOval(
        child: photoFile != null
            ? Image.file(
                photoFile,
                width: size,
                height: size,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                cacheWidth: (size * 2).round(),
                cacheHeight: (size * 2).round(),
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => fallback,
              )
            : fallback,
      ),
    );

    Widget content = showEditBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatarCircle,
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.darkBackground,
                      width: 2.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 14,
                    color: Color(0xFF19170E),
                  ),
                ),
              ),
            ],
          )
        : avatarCircle;

    if (onTap != null) {
      content = Semantics(
        button: true,
        label: semanticLabel ?? 'User profile photo',
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: content,
        ),
      );
    }

    return content;
  }
}
