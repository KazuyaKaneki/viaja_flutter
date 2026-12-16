import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

class ChangePasswordView extends ConsumerStatefulWidget {
  const ChangePasswordView({super.key});

  @override
  ConsumerState<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends ConsumerState<ChangePasswordView> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  PasswordStrength _strength = PasswordStrength.weak;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _calculateStrength(String text) {
    if (text.isEmpty || text.length < 6) {
      setState(() => _strength = PasswordStrength.weak);
    } else if (text.length >= 8 &&
        text.contains(RegExp(r'[A-Z]')) &&
        text.contains(RegExp(r'[0-9]')) &&
        text.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      setState(() => _strength = PasswordStrength.strong);
    } else {
      setState(() => _strength = PasswordStrength.medium);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
          ),
        ),
        title: Text(
          'Ubah Kata Sandi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveLayout.isTabletOrDesktop(context)
              ? ResponsiveLayout.horizontalPadding(context)
              : 24,
          vertical: 16,
        ),
        child: ResponsiveCenter(
          maxWidth: 680,
          child: Column(
            children: [
            const SizedBox(height: 10),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                border: Border.all(color: context.cardBg, width: 3),
                boxShadow: context.isDarkMode
                    ? null
                    : const [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
              ),
              child: Icon(
                Icons.lock_reset_rounded,
                size: 38,
                color: context.brandColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Amankan Akun Kamu',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Perbarui kata sandi kamu secara berkala untuk menjaga keamanan data akun penjelajah kamu.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Kata Sandi Saat Ini',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          AppNav.push(
                            context,
                            AppRoutes.forgotPassword,
                            builder: (_) => const ForgotPasswordView(),
                          );
                        },
                        child: Text(
                          'Lupa kata sandi?',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.brandColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildPasswordField(
                    controller: _currentPasswordController,
                    hint: 'Masukkan kata sandi saat ini',
                    obscureText: _obscureCurrent,
                    onToggleObscure: () {
                      setState(() => _obscureCurrent = !_obscureCurrent);
                    },
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Kata Sandi Baru',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_newPasswordController.text.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Kekuatan: ',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: context.textMuted,
                              ),
                            ),
                            Text(
                              _getStrengthLabel(_strength),
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _getStrengthColor(_strength),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildPasswordField(
                    controller: _newPasswordController,
                    hint: 'Masukkan kata sandi baru',
                    obscureText: _obscureNew,
                    onChanged: _calculateStrength,
                    onToggleObscure: () {
                      setState(() => _obscureNew = !_obscureNew);
                    },
                  ),
                  if (_newPasswordController.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: _getStrengthColor(_strength),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color:
                                  _strength == PasswordStrength.medium ||
                                      _strength == PasswordStrength.strong
                                  ? _getStrengthColor(_strength)
                                  : context.borderColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: _strength == PasswordStrength.strong
                                  ? AppColors.successGreen
                                  : context.borderColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'Konfirmasi Kata Sandi Baru',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildPasswordField(
                    controller: _confirmPasswordController,
                    hint: 'Ulangi kata sandi baru',
                    obscureText: _obscureConfirm,
                    onToggleObscure: () {
                      setState(() => _obscureConfirm = !_obscureConfirm);
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.14)
                          : AppColors.brandBluePastel.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: context.brandColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Gunakan minimal 8 karakter termasuk huruf besar, huruf kecil, angka, dan simbol.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.isDarkMode
                                  ? context.textSecondary
                                  : AppColors.brandBlueDark,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              final currentPw = _currentPasswordController.text
                                  .trim();
                              final newPw = _newPasswordController.text.trim();
                              final confirmPw = _confirmPasswordController.text
                                  .trim();

                              if (currentPw.isEmpty ||
                                  newPw.isEmpty ||
                                  confirmPw.isEmpty) {
                                ProfileDialogs.showError(
                                  context: context,
                                  message: 'Lengkapi semua kolom kata sandi',
                                );
                                return;
                              }
                              if (newPw.length < 8) {
                                ProfileDialogs.showError(
                                  context: context,
                                  message:
                                      'Kata sandi baru minimal 8 karakter.',
                                );
                                return;
                              }
                              if (newPw != confirmPw) {
                                ProfileDialogs.showError(
                                  context: context,
                                  message:
                                      'Konfirmasi kata sandi baru tidak cocok.',
                                );
                                return;
                              }

                              final success = await ref
                                  .read(profileViewModelProvider.notifier)
                                  .changePassword(
                                    currentPassword: currentPw,
                                    newPassword: newPw,
                                    confirmPassword: confirmPw,
                                  );

                              if (!context.mounted) return;
                              if (success) {
                                await ProfileDialogs.showSuccess(
                                  context: context,
                                  message: 'Kata sandi berhasil diperbarui',
                                  onContinue: () {
                                    AppNav.pop(context);
                                  },
                                );
                              } else {
                                ProfileDialogs.showError(
                                  context: context,
                                  message:
                                      ref
                                          .read(profileViewModelProvider)
                                          .errorMessage ??
                                      'Sandi Gagal Di update',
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
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.lock_outline, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Simpan Perubahan',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => AppNav.pop(context),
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
            const SizedBox(height: 24),
            Text(
              'Versi 1.1.1 • Viaja!',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: context.textMuted,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleObscure,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: context.isDarkMode ? context.subtleBg : AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        onChanged: onChanged,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: context.textPrimary,
        ),
        decoration: InputDecoration(
          filled: false,
          prefixIcon: Icon(
            Icons.lock_outline_rounded,
            size: 20,
            color: context.brandColor,
          ),
          suffixIcon: IconButton(
            onPressed: onToggleObscure,
            icon: Icon(
              obscureText
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: context.textSecondary,
            ),
          ),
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

  String _getStrengthLabel(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.weak:
        return 'Lemah';
      case PasswordStrength.medium:
        return 'Sedang';
      case PasswordStrength.strong:
        return 'Kuat';
    }
  }

  Color _getStrengthColor(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.weak:
        return AppColors.badgeRed;
      case PasswordStrength.medium:
        return AppColors.rewardAmber;
      case PasswordStrength.strong:
        return AppColors.successGreen;
    }
  }
}
