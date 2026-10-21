import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

class ContributorAddMissionView extends ConsumerStatefulWidget {
  final String? initialDestinationId;

  const ContributorAddMissionView({super.key, this.initialDestinationId});

  @override
  ConsumerState<ContributorAddMissionView> createState() =>
      _ContributorAddMissionViewState();
}

class _ContributorAddMissionViewState
    extends ConsumerState<ContributorAddMissionView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _requirementController = TextEditingController();
  final TextEditingController _customBadgeNameController =
      TextEditingController();

  String? _selectedDestinationId;
  int _selectedXp = 150;
  String _selectedBadge = 'Candi Borobudur';
  String _selectedVerificationType = 'Foto Bukti Lapangan';
  bool _showAllDestinations = false;
  bool _isCustomBadge = false;
  String? _customBadgePhotoPath;

  final List<int> _xpPresets = const [100, 150, 200, 300, 500];
  final List<String> _badgePresets = const [
    'Candi Borobudur',
    'Suhu Dingin',
    'Waypoint',
    'Biosphere Reserve',
    'Eco Pin',
    'Stamp Puncak',
  ];
  final List<String> _verificationTypes = const [
    'Foto Bukti Lapangan',
    'GPS Geofencing',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDestinationId = widget.initialDestinationId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _requirementController.dispose();
    _customBadgeNameController.dispose();
    super.dispose();
  }

  void _showBadgePhotoSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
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
                    color: AppColors.slateDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Unggah Desain Badge',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyDarkText,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera_rounded,
                    color: AppColors.brandBlue,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Ambil dari Kamera',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navyDarkText,
                  ),
                ),
                subtitle: Text(
                  'Gunakan kamera untuk mengambil foto desain badge',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickBadgePhoto(ImageSource.camera);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.rewardAmberPastel,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.rewardAmberDark,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Pilih dari Galeri',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navyDarkText,
                  ),
                ),
                subtitle: Text(
                  'Pilih file foto atau gambar desain dari galeri HP',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickBadgePhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickBadgePhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _customBadgePhotoPath = file.path;
        });
      }
    } catch (_) {}
  }

  void _submitMission(List<ContributorDestination> destinations) {
    if (_selectedDestinationId == null || _selectedDestinationId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Silakan pilih destinasi terlebih dahulu!',
            style: GoogleFonts.poppins(color: AppColors.cardWhite),
          ),
          backgroundColor: AppColors.badgeRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_isCustomBadge && _customBadgeNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Silakan isi nama badge kustom terlebih dahulu!',
            style: GoogleFonts.poppins(color: AppColors.cardWhite),
          ),
          backgroundColor: AppColors.badgeRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final targetDest = destinations.firstWhere(
      (d) => d.id == _selectedDestinationId,
      orElse: () => destinations.first,
    );

    final missionsCount = ref
        .read(contributorViewModelProvider)
        .missions
        .length;
    final missionNumberStr =
        'Misi #${(missionsCount + 1).toString().padLeft(2, '0')}';

    final effectiveBadgeName = _isCustomBadge
        ? _customBadgeNameController.text.trim()
        : _selectedBadge;

    final newMission = ContributorMissionVerification(
      id: 'm-${DateTime.now().millisecondsSinceEpoch}',
      missionNumber: missionNumberStr,
      title: _titleController.text.trim(),
      requirement: 'Syarat: ${_requirementController.text.trim()}',
      rewardXp: _selectedXp,
      badgeReward: effectiveBadgeName,
      customBadgeIconPath: _isCustomBadge ? _customBadgePhotoPath : null,
      explorerName: 'Penjelajah Menunggu',
      explorerUsername: '@explorer_lapangan',
      explorerAvatar: 'assets/images/feeds/avatar_farel.png',
      timeAgo: 'Baru saja',
      proofPhotoPath: targetDest.imagePath,
      destinationId: targetDest.id,
      destinationName: targetDest.title,
    );

    ref.read(contributorViewModelProvider.notifier).addMission(newMission);

    ProfileDialogs.showSuccess(
      context: context,
      title: 'Berhasil',
      message: 'Misi Baru Berhasil Disimpan',
      buttonText: 'Lanjutkan',
      onContinue: () {
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final destinations = state.destinations;

    if (_selectedDestinationId == null && destinations.isNotEmpty) {
      _selectedDestinationId = destinations.first.id;
    }

    final selectedDest =
        destinations.where((d) => d.id == _selectedDestinationId).isNotEmpty
        ? destinations.firstWhere((d) => d.id == _selectedDestinationId)
        : null;

    final nextMissionNumber =
        'Misi #${(state.missions.length + 1).toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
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
          'Tambahkan Misi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDestinationPickerSection(destinations),
              const SizedBox(height: 16),
              _buildMissionDetailsSection(nextMissionNumber),
              const SizedBox(height: 16),
              _buildLivePreviewCard(selectedDest, nextMissionNumber),
              const SizedBox(height: 24),
              _buildSubmitButton(destinations),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationPickerSection(
    List<ContributorDestination> destinations,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.place_rounded,
                  size: 18,
                  color: AppColors.brandBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Pilih Destinasi Buatan Anda',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    Text(
                      'Pilih lokasi yang akan diberikan tantangan jelajah ini',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (destinations.isEmpty)
            _buildEmptyDestinationsNotice()
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _showAllDestinations
                  ? destinations.length
                  : (destinations.length > 3 ? 3 : destinations.length),
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final dest = destinations[index];
                final isSelected = dest.id == _selectedDestinationId;
                return _buildDestinationCard(dest, isSelected);
              },
            ),
            if (destinations.length > 3) ...[
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _showAllDestinations = !_showAllDestinations;
                    });
                  },
                  icon: Icon(
                    _showAllDestinations
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  label: Text(
                    _showAllDestinations
                        ? 'Sembunyikan'
                        : 'Lihat Semua (${destinations.length})',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandBlue,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyDestinationsNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 32,
            color: AppColors.brandBlue,
          ),
          const SizedBox(height: 8),
          Text(
            'Belum Ada Destinasi Terdaftar',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Anda harus membuat rute destinasi terlebih dahulu sebelum dapat menambahkan misi.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ContributorDestinationFormView(),
                ),
              );
            },
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(
              'Buat Rute Destinasi Sekarang',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              foregroundColor: AppColors.cardWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationCard(ContributorDestination dest, bool isSelected) {
    return Material(
      color: isSelected
          ? AppColors.brandBluePastel.withValues(alpha: 0.35)
          : AppColors.cardWhite,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedDestinationId = dest.id;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: dest.imagePath.startsWith('assets/')
                      ? Image.asset(
                          dest.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: AppColors.brandBluePastel,
                                child: const Icon(
                                  Icons.landscape_rounded,
                                  color: AppColors.brandBlue,
                                ),
                              ),
                        )
                      : Image.file(
                          File(dest.imagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: AppColors.brandBluePastel,
                                child: const Icon(
                                  Icons.landscape_rounded,
                                  color: AppColors.brandBlue,
                                ),
                              ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dest.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 12,
                          color: AppColors.slateTextMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            dest.region,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandBluePastel,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            dest.category.split('•').first.trim(),
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandBlueDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                dest.status ==
                                    ContributorDestinationStatus.active
                                ? AppColors.successGreenPastel
                                : AppColors.rewardAmberPastel,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            dest.status == ContributorDestinationStatus.active
                                ? 'Aktif'
                                : 'Pending',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color:
                                  dest.status ==
                                      ContributorDestinationStatus.active
                                  ? AppColors.successGreenText
                                  : AppColors.rewardAmberText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColors.brandBlue
                      : AppColors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brandBlue
                        : AppColors.slateBorderLight,
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppColors.cardWhite,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMissionDetailsSection(String missionNumber) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.flag_rounded,
                  size: 18,
                  color: AppColors.rewardAmber,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2. Spesifikasi Misi & Tantangan',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    Text(
                      'Rincian tugas yang harus diselesaikan explorer di lapangan',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.rewardAmberBorder),
                ),
                child: Text(
                  missionNumber,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.rewardAmberText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Judul Misi / Nama Tantangan *',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _titleController,
            onChanged: (val) => setState(() {}),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Judul misi wajib diisi!';
              }
              return null;
            },
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.slateTextDark,
            ),
            decoration: InputDecoration(
              hintText: 'Contoh: Foto Check-in Tugu Puncak 2.565 MDPL',
              hintStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextLight,
              ),
              filled: true,
              fillColor: AppColors.pageBackground,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.brandBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Syarat & Panduan Verifikasi Lapangan *',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _requirementController,
            maxLines: 3,
            onChanged: (val) => setState(() {}),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Syarat & instruksi misi wajib diisi!';
              }
              return null;
            },
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.slateTextDark,
            ),
            decoration: InputDecoration(
              hintText: 'Contoh: Explorer wajib berfoto selfie memegang plang titik puncak dengan latar belakang kawah belerang.',
              hintStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextLight,
              ),
              filled: true,
              fillColor: AppColors.pageBackground,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.brandBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Reward XP Explorer',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _xpPresets.map((xp) {
              final isSelected = _selectedXp == xp;
              return Material(
                color: isSelected
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberPastel,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedXp = xp;
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.rewardAmberDark
                            : AppColors.rewardAmberBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          size: 14,
                          color: isSelected
                              ? AppColors.cardWhite
                              : AppColors.rewardAmberText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+$xp XP',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.cardWhite
                                : AppColors.rewardAmberText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Badge',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._badgePresets.map((badge) {
                final isSelected = !_isCustomBadge && _selectedBadge == badge;
                return Material(
                  color: isSelected
                      ? AppColors.brandBlue
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isCustomBadge = false;
                        _selectedBadge = badge;
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandBlueDark
                              : AppColors.brandBlueLight,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.military_tech_rounded,
                            size: 14,
                            color: isSelected
                                ? AppColors.cardWhite
                                : AppColors.brandBlueDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            badge,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.cardWhite
                                  : AppColors.brandBlueDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              Material(
                color: _isCustomBadge
                    ? AppColors.brandBlue
                    : AppColors.cardWhite,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isCustomBadge = true;
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isCustomBadge
                            ? AppColors.brandBlueDark
                            : AppColors.brandBlue,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          size: 14,
                          color: _isCustomBadge
                              ? AppColors.cardWhite
                              : AppColors.brandBlue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+ Buat Badge Sendiri',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _isCustomBadge
                                ? AppColors.cardWhite
                                : AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isCustomBadge) ...[
            const SizedBox(height: 12),
            _buildCustomBadgeEditor(),
          ],
          const SizedBox(height: 16),
          Text(
            'Metode Verifikasi Submisi',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: _verificationTypes.map((type) {
              final isSelected = _selectedVerificationType == type;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: type == _verificationTypes.first ? 8 : 0,
                  ),
                  child: Material(
                    color: isSelected
                        ? AppColors.brandBluePastel.withValues(alpha: 0.35)
                        : AppColors.pageBackground,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedVerificationType = type;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.brandBlue
                                : AppColors.slateBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              type == 'Foto Bukti Lapangan'
                                  ? Icons.camera_alt_rounded
                                  : Icons.my_location_rounded,
                              size: 16,
                              color: isSelected
                                  ? AppColors.brandBlue
                                  : AppColors.slateTextMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              type,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? AppColors.brandBlue
                                    : AppColors.slateTextDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomBadgeEditor() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brandBlueLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _showBadgePhotoSourceSheet,
                child: Stack(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardWhite,
                        border: Border.all(
                          color: AppColors.brandBlue,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: _customBadgePhotoPath != null
                            ? Image.file(
                                File(_customBadgePhotoPath!),
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: AppColors.brandBluePastel,
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_rounded,
                                      size: 22,
                                      color: AppColors.brandBlue,
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Desain',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.brandBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    if (_customBadgePhotoPath != null)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppColors.brandBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 12,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Desain & Foto Badge',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketuk lingkaran untuk mengunggah dari kamera atau galeri',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                    if (_customBadgePhotoPath != null) ...[
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _customBadgePhotoPath = null;
                          });
                        },
                        child: Text(
                          'Hapus Foto',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.badgeRed,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _customBadgeNameController,
            onChanged: (_) => setState(() {}),
            validator: (value) {
              if (_isCustomBadge && (value == null || value.trim().isEmpty)) {
                return 'Nama badge tidak boleh kosong';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: 'Nama Badge Baru (cth: Pendaki Tangguh)',
              hintStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextLight,
              ),
              labelText: 'Nama Badge Kustom',
              labelStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.brandBlue,
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: const Icon(
                Icons.military_tech_rounded,
                size: 18,
                color: AppColors.brandBlue,
              ),
              filled: true,
              fillColor: AppColors.cardWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.brandBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLivePreviewCard(
    ContributorDestination? selectedDest,
    String missionNumber,
  ) {
    final titleText = _titleController.text.trim().isEmpty
        ? 'Pratinjau Judul Misi'
        : _titleController.text.trim();
    final requirementText = _requirementController.text.trim().isEmpty
        ? 'Panduan dan instruksi verifikasi tantangan akan tampil di sini...'
        : _requirementController.text.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_rounded,
                size: 16,
                color: AppColors.brandBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'Pratinjau Tampilan Kartu Misi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        missionNumber,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmberText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedDest != null
                            ? selectedDest.title
                            : 'Pilih Destinasi di Langkah 1',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  titleText,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Syarat: $requirementText',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '+$_selectedXp XP',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.rewardAmberText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isCustomBadge &&
                              _customBadgePhotoPath != null) ...[
                            ClipOval(
                              child: Image.file(
                                File(_customBadgePhotoPath!),
                                width: 14,
                                height: 14,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            _isCustomBadge
                                ? (_customBadgeNameController.text
                                          .trim()
                                          .isEmpty
                                      ? 'Badge Kustom'
                                      : _customBadgeNameController.text.trim())
                                : _selectedBadge,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandBlueDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _selectedVerificationType,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(List<ContributorDestination> destinations) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () => _submitMission(destinations),
        icon: const Icon(
          Icons.add_task_rounded,
          size: 18,
          color: AppColors.cardWhite,
        ),
        label: Text(
          'Terbitkan Misi Baru',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
