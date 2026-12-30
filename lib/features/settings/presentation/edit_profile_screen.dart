import 'package:codeorbit/core/services/profile_photo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Persistent local user profile editor supporting gallery/camera photo
/// selection, photo removal, initials fallback, personal details, and
/// optional coding preferences.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _displayNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _customFocusController;

  late UserProfile _initialProfile;
  String? _draftPhotoPath;
  bool _removePhoto = false;
  String? _selectedLanguage;
  String? _selectedFocus;
  bool _usingCustomFocus = false;
  String? _selectedExperienceLevel;
  bool _cameraSupported = false;
  bool _isSaving = false;
  bool _isPickingPhoto = false;
  String? _errorBanner;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    _initialProfile = ref.read(userProfileProvider);
    _displayNameController =
        TextEditingController(text: _initialProfile.displayName);
    _usernameController = TextEditingController(text: _initialProfile.username);
    _bioController = TextEditingController(text: _initialProfile.bio);

    _draftPhotoPath = _initialProfile.photoPath;
    _selectedLanguage = _initialProfile.primaryLanguage;
    _selectedExperienceLevel = _initialProfile.experienceLevel;

    final existingFocus = _initialProfile.currentFocus;
    if (existingFocus != null && existingFocus.isNotEmpty) {
      if (UserProfile.focusOptions.contains(existingFocus)) {
        _selectedFocus = existingFocus;
        _customFocusController = TextEditingController();
      } else {
        _usingCustomFocus = true;
        _selectedFocus = existingFocus;
        _customFocusController = TextEditingController(text: existingFocus);
      }
    } else {
      _customFocusController = TextEditingController();
    }

    _displayNameController.addListener(_onFieldChanged);
    _usernameController.addListener(_onFieldChanged);
    _bioController.addListener(_onFieldChanged);
    _customFocusController.addListener(_onFieldChanged);

    _loadCameraAvailability();
  }

  Future<void> _loadCameraAvailability() async {
    final supported =
        await ref.read(profilePhotoServiceProvider).isCameraAvailable();
    if (mounted) {
      setState(() => _cameraSupported = supported);
    }
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _displayNameController.removeListener(_onFieldChanged);
    _usernameController.removeListener(_onFieldChanged);
    _bioController.removeListener(_onFieldChanged);
    _customFocusController.removeListener(_onFieldChanged);
    _displayNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _customFocusController.dispose();
    super.dispose();
  }

  String? get _effectiveFocus {
    if (_usingCustomFocus) {
      final raw = _customFocusController.text.trim();
      return raw.isEmpty ? null : raw;
    }
    return _selectedFocus;
  }

  String? get _effectivePhotoPath => _removePhoto ? null : _draftPhotoPath;

  String get _previewInitials {
    return UserProfile(
      displayName: _displayNameController.text,
      username: _usernameController.text,
    ).initials;
  }

  bool get _hasUnsavedChanges {
    final cleanName = _displayNameController.text.trim();
    final cleanUser = UserProfile.normalizeUsername(_usernameController.text);
    final cleanBio = _bioController.text.trim();
    return cleanName != _initialProfile.displayName.trim() ||
        cleanUser != _initialProfile.username.trim() ||
        cleanBio != _initialProfile.bio.trim() ||
        _effectivePhotoPath != _initialProfile.photoPath ||
        _selectedLanguage != _initialProfile.primaryLanguage ||
        _effectiveFocus != _initialProfile.currentFocus ||
        _selectedExperienceLevel != _initialProfile.experienceLevel;
  }

  Future<void> _cleanupUnsavedDraftPhoto() async {
    final draft = _draftPhotoPath;
    if (draft != null && draft != _initialProfile.photoPath) {
      await ref.read(profilePhotoServiceProvider).deleteLocalPhoto(draft);
    }
  }

  Future<void> _openPhotoOptions() async {
    if (_isPickingPhoto || _isSaving) return;
    final hasActivePhoto =
        ProfilePhotoService.resolveReadableFile(_effectivePhotoPath) != null;

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.darkBorder),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Profile Photo',
                style: AppTypography.headingSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.of(ctx).pop('gallery'),
              ),
              if (_cameraSupported)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Take a photo'),
                  onTap: () => Navigator.of(ctx).pop('camera'),
                ),
              if (hasActivePhoto)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Remove photo',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () => Navigator.of(ctx).pop('remove'),
                ),
              const SizedBox(height: 4),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.text,
                foregroundColor: AppColors.darkTextSecondary,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'remove') {
      await _cleanupUnsavedDraftPhoto();
      if (mounted) {
        setState(() {
          _draftPhotoPath = null;
          _removePhoto = true;
          _photoError = null;
        });
      }
      return;
    }

    setState(() {
      _isPickingPhoto = true;
      _photoError = null;
    });
    final service = ref.read(profilePhotoServiceProvider);
    final result = action == 'camera'
        ? await service.takePhoto()
        : await service.pickFromGallery();

    if (!mounted) return;
    setState(() => _isPickingPhoto = false);

    if (result.cancelled) return;
    if (!result.isSuccess) {
      setState(() {
        _photoError = result.errorMessage ??
            'Could not update photo. Your existing photo was kept.';
      });
      return;
    }

    final previousUnsaved = _draftPhotoPath;
    if (previousUnsaved != null &&
        previousUnsaved != _initialProfile.photoPath &&
        previousUnsaved != result.path) {
      await service.deleteLocalPhoto(previousUnsaved);
    }

    if (mounted) {
      setState(() {
        _draftPhotoPath = result.path;
        _removePhoto = false;
        _photoError = null;
      });
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) return;

    setState(() {
      _isSaving = true;
      _errorBanner = null;
    });

    try {
      await ref.read(userProfileProvider.notifier).updateProfile(
            displayName: _displayNameController.text,
            username: _usernameController.text,
            bio: _bioController.text,
            photoPath: _draftPhotoPath,
            removePhoto: _removePhoto,
            primaryLanguage: _selectedLanguage,
            currentFocus: _effectiveFocus,
            experienceLevel: _selectedExperienceLevel,
          );
      if (!mounted) return;
      _initialProfile = ref.read(userProfileProvider);
      AppSnackbar.showSuccess(context, 'Profile updated successfully.');
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorBanner =
            'Could not save your profile right now. Your edits are still here — please try again.';
      });
    }
  }

  Future<void> _handleCancel() async {
    if (_isSaving) return;
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop(false);
      return;
    }
    final discard = await _confirmDiscardChanges();
    if ((discard ?? false) && mounted) {
      await _cleanupUnsavedDraftPhoto();
      if (mounted) Navigator.of(context).pop(false);
    }
  }

  Future<bool?> _confirmDiscardChanges() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Discard changes?',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        content: Text(
          "Your profile changes haven't been saved.",
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.darkTextSecondary,
          ),
        ),
        actions: [
          AppButton(
            text: 'Keep editing',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Discard',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.error,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFFA3A7AB),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF191C22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF282D35)),
      ),
      child: child,
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: const Color(0xFF22262E),
      selectedColor: const Color(0xFF332D1B),
      checkmarkColor: AppColors.primary,
      side: BorderSide(
        color: selected ? AppColors.primary : const Color(0xFF323741),
      ),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? AppColors.primary : AppColors.darkTextPrimary,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedChanges && !_isSaving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleCancel();
      },
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkBackground,
          elevation: 0,
          title: Text(
            'Edit Profile',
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
            onPressed: _handleCancel,
          ),
        ),
        body: SafeArea(
          child: ResponsiveContainer(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  8,
                  AppSpacing.lg20,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorBanner != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _errorBanner!,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.darkTextPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Profile photo picker
                    Center(
                      child: Column(
                        children: [
                          UserAvatar(
                            initials: _previewInitials,
                            photoPath: _effectivePhotoPath,
                            size: 90,
                            borderWidth: 3.5,
                            showEditBadge: true,
                            semanticLabel: 'Change profile photo',
                            onTap: _openPhotoOptions,
                          ),
                          const SizedBox(height: 10),
                          AppButton(
                            text:
                                _isPickingPhoto ? 'Loading...' : 'Change Photo',
                            variant: AppButtonVariant.text,
                            isFullWidth: false,
                            isLoading: _isPickingPhoto,
                            debounceDuration: Duration.zero,
                            icon: Icons.photo_camera_outlined,
                            foregroundColor: AppColors.primary,
                            onPressed: _openPhotoOptions,
                          ),
                          if (_photoError != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _photoError!,
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Personal Information
                    _buildSectionHeader('Personal Information'),
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _displayNameController,
                            textCapitalization: TextCapitalization.words,
                            maxLength: UserProfile.maxDisplayNameLength,
                            validator: UserProfile.validateDisplayName,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Display Name',
                              hintText: 'Your name or handle',
                              helperText:
                                  'Used in Dashboard greetings and Settings',
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _usernameController,
                            maxLength: UserProfile.maxUsernameLength,
                            validator: UserProfile.validateUsername,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Username (Optional)',
                              prefixText: '@',
                              hintText: 'local_handle',
                              helperText:
                                  'Local handle only (kept separate from external accounts)',
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _bioController,
                            minLines: 2,
                            maxLines: 4,
                            maxLength: UserProfile.maxBioLength,
                            validator: UserProfile.validateBio,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Short Bio (Optional)',
                              hintText:
                                  'What are you currently practicing or building?',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Coding Profile (Optional)
                    _buildSectionHeader('Coding Profile (Optional)'),
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Primary Language',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final lang in UserProfile.languageOptions)
                                _buildChoiceChip(
                                  label: lang,
                                  selected: _selectedLanguage == lang,
                                  onTap: () => setState(() {
                                    _selectedLanguage =
                                        _selectedLanguage == lang ? null : lang;
                                  }),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Current Focus',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final focus in UserProfile.focusOptions)
                                _buildChoiceChip(
                                  label: focus,
                                  selected: !_usingCustomFocus &&
                                      _selectedFocus == focus,
                                  onTap: () => setState(() {
                                    _usingCustomFocus = false;
                                    _selectedFocus =
                                        _selectedFocus == focus ? null : focus;
                                  }),
                                ),
                              _buildChoiceChip(
                                label: 'Custom',
                                selected: _usingCustomFocus,
                                onTap: () => setState(() {
                                  _usingCustomFocus = !_usingCustomFocus;
                                  if (!_usingCustomFocus) {
                                    _selectedFocus = null;
                                  }
                                }),
                              ),
                            ],
                          ),
                          if (_usingCustomFocus) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _customFocusController,
                              maxLength: UserProfile.maxCustomFocusLength,
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.darkTextPrimary,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Custom Coding Focus',
                                hintText:
                                    'e.g. Concurrency or Low-level Design',
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Text(
                            'Experience Level',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final level in UserProfile.experienceLevels)
                                _buildChoiceChip(
                                  label: level,
                                  selected: _selectedExperienceLevel == level,
                                  onTap: () => setState(() {
                                    _selectedExperienceLevel =
                                        _selectedExperienceLevel == level
                                            ? null
                                            : level;
                                  }),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    AppButton(
                      text: _isSaving ? 'Saving...' : 'Save Changes',
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _handleSave,
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      text: 'Cancel',
                      variant: AppButtonVariant.outlined,
                      foregroundColor: AppColors.darkTextSecondary,
                      onPressed: _isSaving ? null : _handleCancel,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
