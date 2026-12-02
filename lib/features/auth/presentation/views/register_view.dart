import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_header_widget.dart';
import 'package:viaja_app/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';

class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  void _showTermsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Syarat & Kebijakan Privasi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: Text(
            'Dengan mendaftar di Viaja, Anda menyetujui untuk menjaga kejujuran check-in lokasi, tidak mengunggah konten melanggar hukum atau ujaran kebencian, serta mengizinkan penggunaan data lokasi & aktivitas perjalanan untuk fitur misi, statistik eksplorasi, dan notifikasi aplikasi.',
            style: GoogleFonts.poppins(fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    FocusScope.of(context).unfocus();
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final result = await authNotifier.register(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!mounted) return;

    if (result == AuthOutcome.needsVerification) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyEmailView(email: _emailController.text.trim()),
        ),
      );
    } else if (result == AuthOutcome.signedIn) {
      final showPermissions = authNotifier.shouldShowPermissionFlow;
      SuccessDialog.show(
        context: context,
        title: 'Berhasil',
        message: 'Akun anda telah terdaftar',
        buttonText: 'Lanjutkan',
        onContinue: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => showPermissions
                  ? const LocationPermissionView()
                  : const MainNavigationScaffold(),
            ),
            (route) => false,
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final termsError = authState.errorFor(AuthField.registerTerms);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.screenGradient),
        child: Column(
          children: [
            const AuthHeaderWidget(
              title: 'Gabung Viaja & Temukan Permata Tersembunyi!',
            ),
            Expanded(
              child: ClippedSheetSurface(
                color: AppColors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(61),
                  topRight: Radius.circular(61),
                ),
                padding: const EdgeInsets.only(top: 24),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 0, 26, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Daftar',
                        style: GoogleFonts.poppins(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: AppColors.lightBlueTitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bergabunglah dengan Viaja dan mulailah petualangan Anda.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black.withValues(alpha: 0.5),
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        label: 'Nama Lengkap',
                        hintText: 'Nama lengkap Anda',
                        controller: _nameController,
                        errorText: authState.errorFor(AuthField.registerName),
                        onChanged: (_) => authNotifier.clearFieldError(
                          AuthField.registerName,
                        ),
                        prefixIcon: const Icon(
                          Icons.person_outline,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Email',
                        hintText: 'nama@email.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        errorText: authState.errorFor(AuthField.registerEmail),
                        onChanged: (_) => authNotifier.clearFieldError(
                          AuthField.registerEmail,
                        ),
                        prefixIcon: const Icon(
                          Icons.mail_outline,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Kata Sandi',
                        hintText: 'Minimal 8 karakter',
                        controller: _passwordController,
                        obscureText: !authState.isPasswordVisible,
                        errorText: authState.errorFor(
                          AuthField.registerPassword,
                        ),
                        onChanged: (val) {
                          authNotifier.clearFieldError(
                            AuthField.registerPassword,
                          );
                          authNotifier.updatePasswordStrength(val);
                        },
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            authState.isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                          onPressed: authNotifier.togglePasswordVisibility,
                        ),
                      ),
                      if (_passwordController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kekuatan Sandi',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.black.withValues(alpha: 0.55),
                              ),
                            ),
                            Text(
                              authState.passwordStrength,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: authState.passwordStrength == 'Kuat'
                                    ? AppColors.successGreen
                                    : (authState.passwordStrength == 'Sedang'
                                          ? AppColors.streakOrange
                                          : AppColors.badgeRed),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Konfirmasi Kata Sandi',
                        hintText: 'Ulangi kata sandi',
                        controller: _confirmPasswordController,
                        obscureText: !authState.isConfirmPasswordVisible,
                        errorText: authState.errorFor(
                          AuthField.registerConfirmPassword,
                        ),
                        onChanged: (_) => authNotifier.clearFieldError(
                          AuthField.registerConfirmPassword,
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            authState.isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                          onPressed:
                              authNotifier.toggleConfirmPasswordVisibility,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: authState.isAgreeTerms,
                              activeColor: AppColors.primaryBlue,
                              side: termsError != null
                                  ? const BorderSide(
                                      color: AppColors.badgeRed,
                                      width: 1.5,
                                    )
                                  : null,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: (_) => authNotifier.toggleAgreeTerms(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: authNotifier.toggleAgreeTerms,
                                  child: Text(
                                    'Saya menyetujui Syarat Layanan dan Kebijakan Privasi.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                      color: AppColors.black.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _showTermsDialog(context),
                                  child: Text(
                                    'Baca Syarat & Kebijakan Privasi',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (termsError != null) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            termsError,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.badgeRed,
                            ),
                          ),
                        ),
                      ],
                      if (authState.errorMessage != null &&
                          authState.errorMessage!.isNotEmpty &&
                          authState.fieldErrors.isEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.badgeRed.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.badgeRed.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            authState.errorMessage!,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.badgeRed,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadowBrand,
                              blurRadius: 13,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: authState.isLoading
                              ? null
                              : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.transparent,
                            foregroundColor: AppColors.white,
                            shadowColor: AppColors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: authState.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: AppColors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  'Daftar',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Sudah punya akun? ',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                              color: AppColors.black.withValues(alpha: 0.55),
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () {
                                authNotifier.resetForm();
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginView(),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Masuk',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textRed.withValues(
                                          alpha: 0.8,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward,
                                      size: 14,
                                      color: AppColors.textRed.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ],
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
            ),
          ],
        ),
      ),
    );
  }
}
