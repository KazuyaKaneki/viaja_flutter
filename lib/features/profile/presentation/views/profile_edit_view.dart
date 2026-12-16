import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/widgets/app_image_crop_screen.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_style_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_explorer_id_card.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

enum _ProfilePhotoAction { camera, gallery, remove }

class ProfileEditView extends ConsumerStatefulWidget {
  const ProfileEditView({super.key});

  @override
  ConsumerState<ProfileEditView> createState() => _ProfileEditViewState();
}

class _ProfileEditViewState extends ConsumerState<ProfileEditView> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _domicileController;
  String? _newAvatarPath;
  String? _newCoverPath;
  String? _serverUsernameError;
  late final String _initialFields;
  bool _saved = false;

  String _fields() => [
    _nameController.text.trim(),
    _usernameController.text.trim(),
    _bioController.text.trim(),
    _phoneController.text.trim(),
    _domicileController.text.trim(),
  ].join('\n');

  bool _hasChanges() =>
      !_saved &&
      (_newAvatarPath != null ||
          _newCoverPath != null ||
          _fields() != _initialFields);

  /// Same limit as the server (`bio` max 150).
  static const int _bioMaxLength = 150;
  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9_]{3,30}$');

  Widget _buildCoverImage(String path) {
    return AppPathImage(
      path: path,
      fallback: Container(color: AppColors.brandBlue),
    );
  }

  Widget _buildAvatarImage(String path) {
    return AppPathImage(
      path: path,
      fallback: const Icon(Icons.person, size: 50, color: AppColors.brandBlue),
    );
  }

  bool _hasCustomAvatar(String path) {
    final trimmed = path.trim();
    return trimmed.isNotEmpty &&
        trimmed != UserProfile.neutralAvatarPath &&
        !trimmed.startsWith('assets/images/');
  }

  Future<void> _confirmAndRemoveAvatar() async {
    final profile = ref.read(profileViewModelProvider).userProfile;
    if (!_hasCustomAvatar(profile.avatarPath)) {
      if (_newAvatarPath != null && mounted) {
        setState(() => _newAvatarPath = null);
      }
      return;
    }

    final confirmed = await showViajaBottomSheet<bool>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          key: const ValueKey('profile-edit-remove-avatar-confirm-sheet'),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetContext.borderColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: sheetContext.isDarkMode
                      ? AppColors.badgeRed.withValues(alpha: 0.18)
                      : AppColors.errorRedPastel,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 26,
                  color: AppColors.badgeRed,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hapus Foto Profil?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: sheetContext.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Foto profil kamu akan dikembalikan ke gambar bawaan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: sheetContext.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        key: const ValueKey('profile-edit-remove-avatar-cancel'),
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: sheetContext.borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: sheetContext.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        key: const ValueKey('profile-edit-remove-avatar-confirm'),
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.badgeRed,
                          foregroundColor: AppColors.cardWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Hapus',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    final viewModel = ref.read(profileViewModelProvider.notifier);
    final ok = await viewModel.deleteAvatar();
    if (!mounted) return;
    if (ok) {
      setState(() => _newAvatarPath = null);
      if (viewModel.isServerAccount) {
        unawaited(ref.read(accountSyncProvider.notifier).refresh());
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil dihapus.')),
      );
    } else {
      ProfileDialogs.showError(
        context: context,
        message:
            ref.read(profileViewModelProvider).errorMessage ??
            'Gagal menghapus foto profil',
      );
    }
  }

  Future<void> _pickImage({required bool isAvatar}) async {
    final picker = ImagePicker();
    final canRemoveAvatar =
        isAvatar &&
        (_newAvatarPath != null ||
            _hasCustomAvatar(
              ref.read(profileViewModelProvider).userProfile.avatarPath,
            ));
    final action = await showViajaBottomSheet<_ProfilePhotoAction>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetContext.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isAvatar ? 'Ubah Foto Profil' : 'Ubah Foto Sampul',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: sheetContext.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: sheetContext.isDarkMode
                        ? sheetContext.brandColor.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.photo_camera_rounded,
                    color: sheetContext.brandColor,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Ambil dari Kamera',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sheetContext.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Gunakan kamera untuk mengambil foto baru',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: sheetContext.textSecondary,
                  ),
                ),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_ProfilePhotoAction.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: sheetContext.isDarkMode
                        ? AppColors.successGreen.withValues(alpha: 0.16)
                        : AppColors.successGreenPastel,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.successGreen,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Pilih dari Galeri',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sheetContext.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Pilih foto dari penyimpanan perangkat kamu',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: sheetContext.textSecondary,
                  ),
                ),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_ProfilePhotoAction.gallery),
              ),
              if (canRemoveAvatar) ...[
                Divider(color: sheetContext.dividerColor, height: 12),
                ListTile(
                  key: const ValueKey('profile-edit-remove-avatar-option'),
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: sheetContext.isDarkMode
                          ? AppColors.badgeRed.withValues(alpha: 0.16)
                          : AppColors.errorRedPastel,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.badgeRed,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Hapus Foto Profil',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.badgeRed,
                    ),
                  ),
                  subtitle: Text(
                    'Kembalikan ke foto profil bawaan',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: sheetContext.textSecondary,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(
                    _ProfilePhotoAction.remove,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (action == null || !mounted) return;
    if (action == _ProfilePhotoAction.remove) {
      await _confirmAndRemoveAvatar();
      return;
    }

    final source = action == _ProfilePhotoAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final cropped = await AppImageCropScreen.crop(
        context,
        sourcePath: file.path,
        isCircular: isAvatar,
        initialPreset:
            isAvatar ? CropAspectPreset.square : CropAspectPreset.wide,
        availablePresets: isAvatar
            ? const [CropAspectPreset.square]
            : const [
                CropAspectPreset.wide,
                CropAspectPreset.classic,
                CropAspectPreset.original,
              ],
        title: isAvatar ? 'Atur Foto Profil' : 'Atur Foto Sampul',
        maxOutputDimension: isAvatar ? 800 : 1280,
      );
      if (cropped != null && mounted) {
        setState(() {
          if (isAvatar) {
            _newAvatarPath = cropped;
          } else {
            _newCoverPath = cropped;
          }
        });
      }
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileViewModelProvider).userProfile;
    _nameController = TextEditingController(text: profile.name);
    _usernameController = TextEditingController(text: profile.username);
    _bioController = TextEditingController(text: profile.bio);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
    _domicileController = TextEditingController(text: profile.domicile);
    for (final controller in [
      _nameController,
      _usernameController,
      _bioController,
      _domicileController,
    ]) {
      controller.addListener(_refreshPreview);
    }
    _initialFields = _fields();
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _domicileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);
    final profile = state.userProfile;
    final isContributor = profile.isContributor;

    final currentCoverPath = _newCoverPath ?? profile.coverPath;
    final currentAvatarPath = _newAvatarPath ?? profile.avatarPath;
    final isExplorer = ref.watch(profileStyleProvider) == ProfileStyle.explorer;

    return DiscardChangesGuard(
      hasChanges: _hasChanges,
      title: 'Buang perubahan?',
      message: 'Perubahan yang belum disimpan akan hilang.',
      child: Scaffold(
        backgroundColor: context.pageBg,
        appBar: AppBar(
          backgroundColor: AppColors.brandBlue,
          elevation: 0,
          centerTitle: true,
          leadingWidth: 56,
          leading: Center(
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: ProfileBackButton(
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          title: Text(
            'Edit Profil',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.cardWhite,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: 720,
            child: Column(
              children: [
              if (isExplorer) ...[
                ProfileExplorerIdCard(
                  name: _nameController.text.trim().isEmpty
                      ? profile.name
                      : _nameController.text.trim(),
                  username: _usernameController.text.trim().isEmpty
                      ? profile.username
                      : _usernameController.text.trim(),
                  levelTitle: profile.levelTitle,
                  domicile: _domicileController.text.trim(),
                  bio: _bioController.text.trim(),
                  avatarPath: currentAvatarPath,
                  coverPath: currentCoverPath,
                  onCoverEdit: () => _pickImage(isAvatar: false),
                  onAvatarEdit: () => _pickImage(isAvatar: true),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 14,
                        color: context.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Pratinjau paspor berubah saat kamu mengetik',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                SizedBox(
                  height: 200,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      SizedBox(
                        height: 120,
                        width: double.infinity,
                        child: _buildCoverImage(currentCoverPath),
                      ),
                      Positioned(
                        top: 10,
                        right: 12,
                        child: Material(
                          color: context.cardBg.withValues(alpha: 0.9),
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _pickImage(isAvatar: false),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 18,
                                color: context.isDarkMode
                                    ? context.brandColor
                                    : AppColors.brandBlueDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 60,
                        child: Stack(
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.cardBg,
                                border: Border.all(
                                  color: AppColors.brandBlue,
                                  width: 4,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppColors.shadowMedium,
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: _buildAvatarImage(currentAvatarPath),
                              ),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Material(
                                color: AppColors.brandBlue,
                                shape: const CircleBorder(),
                                elevation: 3,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => _pickImage(isAvatar: true),
                                  child: const Padding(
                                    padding: EdgeInsets.all(7),
                                    child: Icon(
                                      Icons.camera_alt_rounded,
                                      size: 16,
                                      color: AppColors.cardWhite,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profile.name,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${profile.username}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: context.isDarkMode
                            ? context.brandColor.withValues(alpha: 0.35)
                            : AppColors.brandBluePastel,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.explore,
                          size: 12,
                          color: context.isDarkMode
                              ? context.brandColor
                              : AppColors.brandBlueDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          profile.levelTitle,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.isDarkMode
                                ? context.brandColor
                                : AppColors.brandBlueDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.dividerColor),
                    boxShadow: context.isDarkMode
                        ? null
                        : const [
                            BoxShadow(
                              color: AppColors.shadowLight,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(label: 'Nama Lengkap'),
                      const SizedBox(height: 6),
                      _buildTextInput(
                        controller: _nameController,
                        icon: Icons.person_outline_rounded,
                        hint: 'Masukkan nama lengkap',
                      ),
                      const SizedBox(height: 16),
                      _buildUsernameHeader(profile.username),
                      const SizedBox(height: 6),
                      _buildTextInput(
                        key: const ValueKey('profile-edit-username'),
                        controller: _usernameController,
                        icon: Icons.alternate_email_rounded,
                        hint: 'username',
                        onChanged: (_) {
                          if (_serverUsernameError != null) {
                            setState(() => _serverUsernameError = null);
                          }
                        },
                      ),
                      _buildUsernameError(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildFieldLabel(label: 'Bio Petualang'),
                          Text(
                            '${_bioController.text.length}/$_bioMaxLength',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _buildTextInput(
                        controller: _bioController,
                        icon: Icons.edit_note_rounded,
                        hint: 'Tulis bio petualang kamu...',
                        maxLines: 3,
                        maxLength: _bioMaxLength,
                        onChanged: (val) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel(label: 'Email'),
                      const SizedBox(height: 6),
                      _buildTextInput(
                        controller: _emailController,
                        icon: Icons.mail_outline_rounded,
                        hint: 'email@example.com',
                        readOnly: true,
                        suffixIcon: const Icon(
                          Icons.verified_rounded,
                          color: AppColors.successGreen,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel(label: 'Nomor Telp'),
                      const SizedBox(height: 6),
                      _buildTextInput(
                        controller: _phoneController,
                        icon: Icons.phone_outlined,
                        hint: '+62 812 xxxx xxxx',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel(label: 'Alamat Domisili'),
                      const SizedBox(height: 6),
                      _buildTextInput(
                        key: const ValueKey('profile-edit-domicile'),
                        controller: _domicileController,
                        icon: Icons.location_on_outlined,
                        hint: 'Kota atau alamat domisili',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: context.subtleBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isContributor
                                    ? (context.isDarkMode
                                          ? context.brandColor.withValues(alpha: 0.16)
                                          : AppColors.brandBluePastel)
                                    : context.dividerColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.verified_user_rounded,
                                size: 20,
                                color: isContributor
                                    ? context.brandColor
                                    : context.textMuted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Peran Akun Kontributor',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Akses Pusat Kreator & Manajemen Konten',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: context.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Read-only: the role is decided by the server.
                            Container(
                              key: const ValueKey('profile-edit-contributor-status'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isContributor
                                    ? (context.isDarkMode
                                          ? context.brandColor.withValues(alpha: 0.16)
                                          : AppColors.brandBluePastel)
                                    : context.dividerColor,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                isContributor ? 'Aktif' : 'Penjelajah',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isContributor
                                      ? (context.isDarkMode
                                            ? context.brandColor
                                            : AppColors.brandBlueDark)
                                      : context.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: state.isLoading
                              ? null
                              : () async {
                                  final candidateUsername =
                                      _usernameController.text.trim();
                                  if (!_usernamePattern.hasMatch(
                                    candidateUsername,
                                  )) {
                                    setState(() => _serverUsernameError = null);
                                    return;
                                  }
                                  setState(() => _serverUsernameError = null);
                                  final viewModel = ref.read(
                                    profileViewModelProvider.notifier,
                                  );
                                  final updated = profile.copyWith(
                                    name: _nameController.text.trim(),
                                    username: candidateUsername,
                                    bio: _bioController.text.trim(),
                                    phone: _phoneController.text.trim(),
                                    domicile: _domicileController.text.trim(),
                                    avatarPath:
                                        _newAvatarPath ?? profile.avatarPath,
                                    coverPath: _newCoverPath ?? profile.coverPath,
                                  );
                                  final success = await viewModel.updateProfile(
                                    updated,
                                  );
                                  if (!context.mounted) return;
                                  if (success && viewModel.isServerAccount) {
                                    unawaited(
                                      ref
                                          .read(accountSyncProvider.notifier)
                                          .refresh(),
                                    );
                                  }
                                  if (success) {
                                    _saved = true;
                                    await ProfileDialogs.showSuccess(
                                      context: context,
                                      message: 'Profil Berhasil Di update',
                                      onContinue: () {
                                        AppNav.pop(context);
                                      },
                                    );
                                  } else {
                                    final nextState = ref.read(
                                      profileViewModelProvider,
                                    );
                                    if (nextState.usernameError != null) {
                                      setState(
                                        () => _serverUsernameError =
                                            nextState.usernameError,
                                      );
                                      return;
                                    }
                                    ProfileDialogs.showError(
                                      context: context,
                                      message:
                                          nextState.errorMessage ??
                                          'Profil Gagal Di update',
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandBlue,
                            foregroundColor: AppColors.cardWhite,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: state.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.cardWhite,
                                  ),
                                )
                              : Text(
                                  'Simpan Perubahan',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: context.borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildUsernameHeader(String originalUsername) {
    final current = _usernameController.text.trim();
    final isValid = _usernamePattern.hasMatch(current);
    final isChanged = current != originalUsername.trim();

    String? badgeText;
    Color? badgeBg;
    Color? badgeFg;
    if (!isValid) {
      badgeText = 'Format tidak valid';
      badgeBg = context.isDarkMode
          ? AppColors.badgeRed.withValues(alpha: 0.16)
          : AppColors.socialPinkPastel;
      badgeFg = AppColors.badgeRed;
    } else if (isChanged) {
      badgeText = 'Dicek saat disimpan';
      badgeBg = context.isDarkMode
          ? context.brandColor.withValues(alpha: 0.16)
          : AppColors.skyBlueBadge;
      badgeFg = context.isDarkMode
          ? context.brandColor
          : AppColors.brandBlueDark;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildFieldLabel(label: 'Username'),
        if (badgeText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: badgeFg,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUsernameError() {
    final current = _usernameController.text.trim();
    final isValid = _usernamePattern.hasMatch(current);
    final message = !isValid
        ? 'Gunakan 3–30 huruf kecil, angka, atau garis bawah (_).'
        : _serverUsernameError;
    if (message == null || message.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        message,
        key: const ValueKey('profile-edit-username-error'),
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.badgeRed,
        ),
      ),
    );
  }

  Widget _buildFieldLabel({required String label}) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: context.textPrimary,
      ),
    );
  }

  Widget _buildTextInput({
    Key? key,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    int maxLines = 1,
    int? maxLength,
    bool readOnly = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: readOnly
            ? context.subtleBg
            : (context.isDarkMode ? context.elevatedBg : AppColors.cardWhite),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: TextField(
        key: key,
        controller: controller,
        maxLines: maxLines,
        minLines: 1,
        readOnly: readOnly,
        keyboardType: keyboardType,
        onChanged: onChanged,
        inputFormatters: maxLength == null
            ? null
            : [LengthLimitingTextInputFormatter(maxLength)],
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: readOnly ? context.textSecondary : context.textPrimary,
        ),
        decoration: InputDecoration(
          filled: false,
          prefixIcon: Icon(icon, size: 20, color: context.brandColor),
          suffixIcon: suffixIcon,
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: context.textMuted,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
