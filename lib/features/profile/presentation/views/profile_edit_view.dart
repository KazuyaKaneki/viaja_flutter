import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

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
  String _selectedDomicile = 'Kota Semarang';
  late bool _isContributor;

  final List<String> _domicileOptions = const [
    'Kota Semarang',
    'Kota Surakarta',
    'Kota Magelang',
    'Kota Yogyakarta',
    'Kota Surabaya',
    'Kota Bandung',
    'DKI Jakarta',
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileViewModelProvider).userProfile;
    _nameController = TextEditingController(text: profile.name);
    _usernameController = TextEditingController(text: profile.username);
    _bioController = TextEditingController(text: profile.bio);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
    _selectedDomicile = profile.domicile;
    _isContributor = profile.isContributor;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);
    final profile = state.userProfile;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 28,
            color: AppColors.cardWhite,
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
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: Image.asset(
                      profile.coverPath,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 60,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardWhite,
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
                        child: Image.asset(
                          profile.avatarPath,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => const Icon(
                            Icons.person,
                            size: 50,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ),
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
                color: AppColors.slateTextDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '@${profile.username}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.explore,
                        size: 12,
                        color: AppColors.brandBlueDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        profile.levelTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandBlueDark,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.rewardAmberBorder),
                  ),
                  child: Text(
                    profile.rankBadge,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.rewardAmberDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.slateDivider),
                  boxShadow: const [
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFieldLabel(label: 'Username'),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.successGreenPastel,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Tersedia',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.successGreenText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildTextInput(
                      controller: _usernameController,
                      icon: Icons.alternate_email_rounded,
                      hint: 'username',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFieldLabel(label: 'Bio Petualang'),
                        Text(
                          '${_bioController.text.length}/150',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.slateTextLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildTextInput(
                      controller: _bioController,
                      icon: Icons.edit_note_rounded,
                      hint: 'Tulis bio petualang Anda...',
                      maxLines: 3,
                      onChanged: (val) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel(label: 'Email'),
                    const SizedBox(height: 6),
                    _buildTextInput(
                      controller: _emailController,
                      icon: Icons.mail_outline_rounded,
                      hint: 'email@example.com',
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slateBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDomicile,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.slateTextMuted,
                          ),
                          items: _domicileOptions.map((domicile) {
                            return DropdownMenuItem<String>(
                              value: domicile,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: AppColors.brandBlue,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    domicile,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.slateTextDark,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedDomicile = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pageBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slateBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _isContributor
                                  ? AppColors.brandBluePastel
                                  : AppColors.slateDivider,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.verified_user_rounded,
                              size: 20,
                              color: _isContributor
                                  ? AppColors.brandBlue
                                  : AppColors.slateTextLight,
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
                                    color: AppColors.slateTextDark,
                                  ),
                                ),
                                Text(
                                  'Akses Pusat Kreator & Manajemen Konten',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.slateTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isContributor,
                            activeThumbColor: AppColors.brandBlue,
                            activeTrackColor: AppColors.brandBluePastel,
                            onChanged: (val) {
                              setState(() => _isContributor = val);
                            },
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
                                final updated = profile.copyWith(
                                  name: _nameController.text.trim(),
                                  username: _usernameController.text.trim(),
                                  bio: _bioController.text.trim(),
                                  email: _emailController.text.trim(),
                                  phone: _phoneController.text.trim(),
                                  domicile: _selectedDomicile,
                                  isContributor: _isContributor,
                                );
                                final success = await ref
                                    .read(profileViewModelProvider.notifier)
                                    .updateProfile(updated);
                                if (!context.mounted) return;
                                if (success) {
                                  await ProfileDialogs.showSuccess(
                                    context: context,
                                    message: 'Profil Berhasil Di update',
                                    onContinue: () {
                                      Navigator.of(context).pop();
                                    },
                                  );
                                } else {
                                  ProfileDialogs.showError(
                                    context: context,
                                    message: 'Profil Gagal Di update',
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
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.slateBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextMuted,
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
    );
  }

  Widget _buildFieldLabel({required String label}) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.slateTextDark,
      ),
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    int maxLines = 1,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.slateTextDark,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 20, color: AppColors.brandBlue),
          suffixIcon: suffixIcon,
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.slateTextLight,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
