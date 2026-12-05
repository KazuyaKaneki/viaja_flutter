import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_header_widget.dart';
import 'package:viaja_app/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goToRegister() {
    ref.read(authViewModelProvider.notifier).resetForm();
    AppNav.pushReplacement(
      context,
      AppRoutes.register,
      fallback: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const RegisterView()),
      ),
    );
  }

  void _handleLogin() async {
    FocusScope.of(context).unfocus();
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final result = await authNotifier.login(
      _emailController.text,
      _passwordController.text,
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
      return;
    }

    if (result == AuthOutcome.signedIn) {
      final showPermissions = authNotifier.shouldShowPermissionFlow;
      SuccessDialog.show(
        context: context,
        title: 'Login Berhasil!',
        message:
            'Selamat datang kembali, Penjelajah! Semua misi dan peta ekspedisimu siap dilanjutkan.',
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

    return AuthSkyScaffold(
      children: [
        const AuthHeaderWidget(
          eyebrow: _RouteTrailEyebrow(),
          title: 'Selamat Datang Kembali!',
          subtitle: 'Lanjutkan jejak ekspedisimu di Nusantara.',
        ),
        AuthFloatingCard(
          margin: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthSegmentedTabs(
                isLoginActive: true,
                onSelectLogin: () {},
                onSelectRegister: _goToRegister,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Email',
                hintText: 'nama@email.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                errorText: authState.errorFor(AuthField.loginEmail),
                onChanged: (_) =>
                    authNotifier.clearFieldError(AuthField.loginEmail),
                prefixIcon: const Icon(Icons.mail_outline_rounded),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Kata Sandi',
                hintText: '••••••••••••',
                controller: _passwordController,
                obscureText: !authState.isPasswordVisible,
                errorText: authState.errorFor(AuthField.loginPassword),
                onChanged: (_) =>
                    authNotifier.clearFieldError(AuthField.loginPassword),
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Sesi terenkripsi aman',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.streakBodyText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        authNotifier.resetForm();
                        AppNav.push(
                          context,
                          AppRoutes.forgotPassword,
                          fallback: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordView(),
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        child: Text(
                          'Lupa Kata Sandi?',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.coastalSkyDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
              const SizedBox(height: 16),
              AuthPrimaryButton(
                label: 'Masuk ke Ekspedisi',
                trailingIcon: Icons.arrow_forward_rounded,
                isLoading: authState.isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 14),
              const AuthPerforatedDivider(),
              const SizedBox(height: 6),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      'Belum punya paspor Viaja?',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.streakBodyText,
                      ),
                    ),
                    Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _goToRegister,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          child: Text(
                            'Daftar',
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

class _RouteTrailEyebrow extends StatelessWidget {
  const _RouteTrailEyebrow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 16,
          height: 2,
          decoration: BoxDecoration(
            color: AppColors.coastalSkyLight,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.explore_outlined, size: 15, color: AppColors.white),
        const SizedBox(width: 8),
        Container(
          width: 16,
          height: 2,
          decoration: BoxDecoration(
            color: AppColors.coastalSkyLight,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.authCoralDot,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.white, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'AKUN PENJELAJAH',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.coastalSkyLight,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}
