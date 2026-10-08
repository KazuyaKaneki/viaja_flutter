import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_header_widget.dart';
import 'package:viaja_app/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';

class ForgotPasswordView extends ConsumerStatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  ConsumerState<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends ConsumerState<ForgotPasswordView> {
  int _currentStep = 0;

  final TextEditingController _emailController = TextEditingController(text: 'name@example.com');
  final List<TextEditingController> _otpControllers = List.generate(5, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(5, (_) => FocusNode());
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleStep1Submit() {
    setState(() => _currentStep = 1);
  }

  void _handleStep2Submit() {
    setState(() => _currentStep = 2);
  }

  void _handleStep3Submit() async {
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final success = await authNotifier.simulateResetPassword(_newPasswordController.text);

    if (success && mounted) {
      SuccessDialog.show(
        context: context,
        title: 'Berhasil',
        message: 'Password berhasil di ubah!\nSilahkan login kembali',
        buttonText: 'Continue',
        onContinue: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  Widget _buildStep1() {
    return Column(
      children: [
        Text(
          'Reset Sandi',
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.titleBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukan email anda untuk intruksi pemulihan akun.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'Email',
          hintText: 'name@example.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(
            Icons.mail_outline,
            size: 20,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 24),
        _buildActionButton(
          label: 'Kirim Instruksi',
          onPressed: _handleStep1Submit,
        ),
        _buildDividerAndBackToLogin(),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      children: [
        Text(
          'Verifikasi',
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.titleBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan 5 digit code yang kami kirimkan ke email anda.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return Container(
              width: 50,
              height: 56,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.inputBorder,
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Center(
                child: TextField(
                  controller: _otpControllers[index],
                  focusNode: _otpFocusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (val) {
                    if (val.isNotEmpty && index < 4) {
                      _otpFocusNodes[index + 1].requestFocus();
                    } else if (val.isEmpty && index > 0) {
                      _otpFocusNodes[index - 1].requestFocus();
                    }
                  },
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 28),
        _buildActionButton(
          label: 'Verifikasi',
          onPressed: _handleStep2Submit,
        ),
        _buildDividerAndBackToLogin(),
      ],
    );
  }

  Widget _buildStep3(AuthState authState) {
    return Column(
      children: [
        Text(
          'Password Baru',
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.titleBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan password baru\nuntuk akun anda',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Kata Sandi Baru',
          hintText: 'Masukkan kata sandi baru',
          controller: _newPasswordController,
          obscureText: !authState.isPasswordVisible,
          prefixIcon: const Icon(
            Icons.lock_outline,
            size: 20,
            color: Color(0xFF64748B),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              authState.isPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              size: 20,
              color: const Color(0xFF64748B),
            ),
            onPressed: () {
              ref.read(authViewModelProvider.notifier).togglePasswordVisibility();
            },
          ),
          onChanged: (val) {
            ref.read(authViewModelProvider.notifier).updatePasswordStrength(val);
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kekuatan Sandi',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.black.withValues(alpha: 0.55),
              ),
            ),
            Text(
              authState.passwordStrength,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: authState.passwordStrength == 'Kuat'
                    ? Colors.green
                    : (authState.passwordStrength == 'Sedang'
                        ? Colors.orange
                        : Colors.red),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Konfirmasi Kata Sandi Baru',
          hintText: 'Ulangi kata sandi baru',
          controller: _confirmPasswordController,
          obscureText: !authState.isConfirmPasswordVisible,
          prefixIcon: const Icon(
            Icons.lock_outline,
            size: 20,
            color: Color(0xFF64748B),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              authState.isConfirmPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              size: 20,
              color: const Color(0xFF64748B),
            ),
            onPressed: () {
              ref.read(authViewModelProvider.notifier).toggleConfirmPasswordVisibility();
            },
          ),
        ),
        const SizedBox(height: 24),
        _buildActionButton(
          label: 'Verifikasi',
          onPressed: _handleStep3Submit,
          isLoading: authState.isLoading,
        ),
        _buildDividerAndBackToLogin(),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x400EA5E9),
            blurRadius: 13,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
      ),
    );
  }

  Widget _buildDividerAndBackToLogin() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                color: const Color(0xFFDADADA),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'ATAU',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                color: const Color(0xFFDADADA),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Ingat kata sandi? ',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: Colors.black.withValues(alpha: 0.55),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Text(
                'Masuk',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.screenGradient,
        ),
        child: Column(
          children: [
            AuthHeaderWidget(
              title: 'Lupa Kata Sandi?',
              subtitle: 'Jangan khawatir! Kami siap bantu kembalikan akun petualangan Anda.',
              onBack: () {
                if (_currentStep > 0) {
                  setState(() => _currentStep--);
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(61),
                    topRight: Radius.circular(61),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 26, 26, 40),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _currentStep == 0
                        ? _buildStep1()
                        : (_currentStep == 1
                            ? _buildStep2()
                            : _buildStep3(authState)),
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
