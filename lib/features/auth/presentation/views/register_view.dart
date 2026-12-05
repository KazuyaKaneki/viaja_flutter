import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';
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
        content: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            dialogContext,
            maxWidth: 460,
          ),
          child: SingleChildScrollView(
            child: Text(
              'Dengan mendaftar di Viaja, Anda menyetujui untuk menjaga kejujuran check-in lokasi, tidak mengunggah konten melanggar hukum atau ujaran kebencian, serta mengizinkan penggunaan data lokasi & aktivitas perjalanan untuk fitur misi, statistik eksplorasi, dan notifikasi aplikasi.',
              style: GoogleFonts.poppins(fontSize: 13, height: 1.5),
            ),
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

  void _goToLogin() {
    ref.read(authViewModelProvider.notifier).resetForm();
    AppNav.pushReplacement(
      context,
      AppRoutes.login,
      fallback: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginView()),
      ),
    );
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
      final email = _emailController.text.trim();
      AppNav.push(
        context,
        '${AppRoutes.verifyEmail}?email=${Uri.encodeQueryComponent(email)}',
        fallback: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VerifyEmailView(email: email),
          ),
        ),
      );
    } else if (result == AuthOutcome.signedIn) {
      final showPermissions = authNotifier.shouldShowPermissionFlow;
      SuccessDialog.show(
        context: context,
        title: 'Pendaftaran Berhasil!',
        message:
            'Akun anda telah terdaftar. Selamat datang di ekspedisi Nusantara!',
        buttonText: 'Mulai Menjelajah',
        onContinue: () {
          AppNav.go(
            context,
            showPermissions ? AppRoutes.locationPermission : AppRoutes.home,
            fallback: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => showPermissions
                    ? const LocationPermissionView()
                    : const MainNavigationScaffold(),
              ),
              (route) => false,
            ),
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

    return AuthSkyScaffold(
      children: [
        const AuthHeaderWidget(
          title: 'Buat Paspor Penjelajah',
          subtitle: 'Gabung Viaja & temukan permata tersembunyi.',
          titleFontSize: 22,
          subtitleFontSize: 12,
        ),
        AuthFloatingCard(
          margin: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthSegmentedTabs(
                isLoginActive: false,
                height: 42,
                borderRadius: 13,
                fontSize: 13,
                onSelectLogin: _goToLogin,
                onSelectRegister: () {},
              ),
              const SizedBox(height: 11),
              CustomTextField(
                label: 'Nama Lengkap',
                hintText: 'Nama lengkap Anda',
                height: 44,
                borderRadius: 13,
                controller: _nameController,
                errorText: authState.errorFor(AuthField.registerName),
                onChanged: (_) =>
                    authNotifier.clearFieldError(AuthField.registerName),
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              const SizedBox(height: 11),
              CustomTextField(
                label: 'Email',
                hintText: 'nama@email.com',
                height: 44,
                borderRadius: 13,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                errorText: authState.errorFor(AuthField.registerEmail),
                onChanged: (_) =>
                    authNotifier.clearFieldError(AuthField.registerEmail),
                prefixIcon: const Icon(Icons.mail_outline_rounded),
              ),
              const SizedBox(height: 11),
              CustomTextField(
                label: 'Kata Sandi',
                hintText: 'Minimal 8 karakter',
                height: 44,
                borderRadius: 13,
                controller: _passwordController,
                obscureText: !authState.isPasswordVisible,
                errorText: authState.errorFor(AuthField.registerPassword),
                onChanged: (val) {
                  authNotifier.clearFieldError(AuthField.registerPassword);
                  authNotifier.updatePasswordStrength(val);
                  setState(() {});
                },
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: authNotifier.togglePasswordVisibility,
                  icon: Icon(
                    authState.isPasswordVisible
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    size: 18,
                    color: AppColors.streakBodyText,
                  ),
                ),
              ),
              if (_passwordController.text.isNotEmpty) ...[
                const SizedBox(height: 10),
                AuthPasswordStrengthCard(
                  password: _passwordController.text,
                  strengthLabel: authState.passwordStrength,
                ),
              ],
              const SizedBox(height: 11),
              CustomTextField(
                label: 'Konfirmasi Kata Sandi',
                hintText: 'Ulangi kata sandi',
                height: 44,
                borderRadius: 13,
                controller: _confirmPasswordController,
                obscureText: !authState.isConfirmPasswordVisible,
                errorText: authState.errorFor(AuthField.registerConfirmPassword),
                onChanged: (_) => authNotifier.clearFieldError(
                  AuthField.registerConfirmPassword,
                ),
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: authNotifier.toggleConfirmPasswordVisibility,
                  icon: Icon(
                    authState.isConfirmPasswordVisible
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    size: 18,
                    color: AppColors.streakBodyText,
                  ),
                ),
              ),
              const SizedBox(height: 11),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: authNotifier.toggleAgreeTerms,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1, right: 10),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: authState.isAgreeTerms
                              ? AppColors.coastalSkyDeep
                              : AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: termsError != null
                                ? AppColors.badgeRed
                                : authState.isAgreeTerms
                                ? AppColors.coastalSkyDeep
                                : AppColors.slateBorderLight,
                            width: 1.5,
                          ),
                        ),
                        child: authState.isAgreeTerms
                            ? const Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: AppColors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: authNotifier.toggleAgreeTerms,
                          child: Text(
                            'Saya menyetujui Syarat Layanan dan Kebijakan Privasi.',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: AppColors.slateTextMedium,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: () => _showTermsDialog(context),
                          child: Text(
                            'Baca Syarat & Kebijakan Privasi',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.coastalSkyDeep,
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
                Text(
                  termsError,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.badgeRed,
                  ),
                ),
              ],
              if (authState.errorMessage != null &&
                  authState.errorMessage!.isNotEmpty &&
                  authState.fieldErrors.isEmpty) ...[
                const SizedBox(height: 11),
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
              const SizedBox(height: 14),
              AuthPrimaryButton(
                label: 'Daftar Sekarang',
                trailingIcon: Icons.arrow_forward_rounded,
                height: 50,
                borderRadius: 15,
                isLoading: authState.isLoading,
                onPressed: _handleRegister,
              ),
              const SizedBox(height: 10),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 5,
                  children: [
                    Text(
                      'Sudah punya akun?',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.streakBodyText,
                      ),
                    ),
                    Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _goToLogin,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(
                            'Masuk',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.coastalSkyDeep,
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
      ],
    );
  }
}
