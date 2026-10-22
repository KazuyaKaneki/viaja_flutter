import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_route_map_widget.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

class ContributorDestinationFormView extends ConsumerStatefulWidget {
  const ContributorDestinationFormView({super.key});

  @override
  ConsumerState<ContributorDestinationFormView> createState() =>
      _ContributorDestinationFormViewState();
}

class _ContributorDestinationFormViewState
    extends ConsumerState<ContributorDestinationFormView> {
  int _currentStep = 1;
  int? _selectedPoiIndex;

  final TextEditingController _titleController = TextEditingController(
    text: 'Gunung Andong via Sawit',
  );
  final TextEditingController _regionController = TextEditingController(
    text: 'Ngablak, Magelang, Jawa Tengah, Indonesia',
  );
  final TextEditingController _storyController = TextEditingController(
    text: 'Jalur ini menyuguhkan panorama perkebunan teh berkabut sebelum memasuki tanjakan vegetasi lebat \'Sambalado\' yang terjal dengan titian kayu. Disarankan mendaki sebelum pukul 07.00 WIB untuk menghindari kabut tebal di puncak savana dan menikmati view Telaga Warna dari ketinggian.',
  );
  final TextEditingController _accessTimeController = TextEditingController(
    text: '5 mnt Jalan Kaki',
  );
  final TextEditingController _openingHoursController = TextEditingController(
    text: '06:30 - 17:00 WIB',
  );
  final TextEditingController _ticketPriceController = TextEditingController(
    text: 'Rp 50.000',
  );
  final TextEditingController _entryRouteController = TextEditingController(
    text: 'Rute ke Gerbang Utama • 350 m dari area parkir',
  );

  String _selectedCategory = 'Gunung & Alam';
  String _selectedDifficulty = 'Sedang';

  bool _facilityParking = true;
  bool _facilityToilet = true;
  bool _facilityCulinary = true;
  bool _facilityPhotoSpot = true;
  bool _facilityGuide = false;
  bool _facilityInfoCenter = true;

  final List<Map<String, String>> _photoSpots = [
    {
      'imagePath': 'assets/images/destination_borobudur.png',
      'label': 'Sampul Utama',
    },
    {
      'imagePath': 'assets/images/destination_curug_lawe.png',
      'label': 'Pos 1 Lembah',
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _regionController.dispose();
    _storyController.dispose();
    _accessTimeController.dispose();
    _openingHoursController.dispose();
    _ticketPriceController.dispose();
    _entryRouteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentStep == 3) {
      return _buildSuccessStep();
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 14),
            child: ProfileBackButton(
              onPressed: () {
                if (_currentStep > 1) {
                  setState(() => _currentStep--);
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
        ),
        title: Text(
          'Destinasi Saya',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(),
            const SizedBox(height: 16),
            if (_currentStep == 1) _buildStep1Content(),
            if (_currentStep == 2) _buildStep2Content(),
            const SizedBox(height: 24),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final titles = [
      'Langkah 1 dari 2: Informasi & Detail Destinasi',
      'Langkah 2 dari 2: Pemetaan & Titik Koordinat GPS',
    ];
    final percentages = ['50%', '100%'];
    final progressValues = [0.5, 1.0];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              titles[_currentStep - 1],
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.brandBlue,
              ),
            ),
            Text(
              percentages[_currentStep - 1],
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brandBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progressValues[_currentStep - 1],
            minHeight: 6,
            backgroundColor: AppColors.brandBluePastel,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.brandBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep1Content() {
    return Column(
      children: [
        Container(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.collections_outlined,
                        size: 18,
                        color: AppColors.successGreenDark,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Gallery & Visual Spot',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${_photoSpots.length} foto',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._photoSpots.asMap().entries.map((entry) {
                      final index = entry.key;
                      final spot = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _buildPhotoThumbnail(
                          imagePath: spot['imagePath'] ?? '',
                          label: spot['label'] ?? 'Foto Spot',
                          showDelete: _photoSpots.length > 1,
                          onDelete: () {
                            setState(() {
                              _photoSpots.removeAt(index);
                            });
                          },
                        ),
                      );
                    }),
                    _buildAddPhotoBox(onTap: _showAddPhotoSpotDialog),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.slateDivider),
              const SizedBox(height: 12),
              Text(
                'Nama Destinasi & Jalur Utama',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                style: GoogleFonts.poppins(fontSize: 12),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.pageBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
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
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Kategori Destinasi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildSelectChip('Gunung & Alam'),
                    const SizedBox(width: 8),
                    _buildSelectChip('Wisata Budaya'),
                    const SizedBox(width: 8),
                    _buildSelectChip('Bahari'),
                    const SizedBox(width: 8),
                    _buildSelectChip('Kuliner'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Wilayah Administratif',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _regionController,
                style: GoogleFonts.poppins(fontSize: 12),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.pageBackground,
                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.slateTextMuted,
                  ),
                  suffixIcon: Container(
                    margin: const EdgeInsets.all(6),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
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
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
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
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Informasi Utama Kunjungan',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Informasi operasional utama seperti di halaman Detail Destinasi untuk memandu wisatawan.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Estimasi Akses / Waktu Tempuh',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _accessTimeController,
                style: GoogleFonts.poppins(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Misal: 5 mnt Jalan Kaki',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextLight,
                  ),
                  filled: true,
                  fillColor: AppColors.pageBackground,
                  prefixIcon: const Icon(
                    Icons.directions_walk_rounded,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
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
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jam Buka / Operasional',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _openingHoursController,
                          style: GoogleFonts.poppins(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: '06:30 - 17:00 WIB',
                            hintStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.slateTextLight,
                            ),
                            filled: true,
                            fillColor: AppColors.pageBackground,
                            prefixIcon: const Icon(
                              Icons.access_time_rounded,
                              size: 18,
                              color: AppColors.brandBlue,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.slateBorder,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.slateBorder,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Biaya / Tiket Masuk',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _ticketPriceController,
                          style: GoogleFonts.poppins(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'Rp 50.000 / Gratis',
                            hintStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.slateTextLight,
                            ),
                            filled: true,
                            fillColor: AppColors.pageBackground,
                            prefixIcon: const Icon(
                              Icons.confirmation_number_outlined,
                              size: 18,
                              color: AppColors.brandBlue,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.slateBorder,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.slateBorder,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Panduan Akses & Rute Masuk',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _entryRouteController,
                style: GoogleFonts.poppins(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Rute ke Gerbang Utama • 350 m dari area parkir',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextLight,
                  ),
                  filled: true,
                  fillColor: AppColors.pageBackground,
                  prefixIcon: const Icon(
                    Icons.alt_route_rounded,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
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
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Tingkat Kesulitan / Aksesibilitas',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildDifficultyChip('Mudah'),
                    const SizedBox(width: 8),
                    _buildDifficultyChip('Sedang'),
                    const SizedBox(width: 8),
                    _buildDifficultyChip('Menantang'),
                    const SizedBox(width: 8),
                    _buildDifficultyChip('Ekstrem'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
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
                  const Icon(
                    Icons.description_outlined,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Deskripsi & Daya Tarik Destinasi',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Jelaskan keunikan, latar belakang sejarah, daya tarik utama, dan tips bagi wisatawan.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _storyController,
                maxLines: 4,
                style: GoogleFonts.poppins(fontSize: 12, height: 1.4),
                decoration: InputDecoration(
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
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '75 / 120 kata',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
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
                  const Icon(
                    Icons.verified_outlined,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Fasilitas Destinasi',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih fasilitas umum dan layanan yang tersedia di area destinasi.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildCheckboxItem(
                      'Area Parkir Kendaraan',
                      _facilityParking,
                      (val) => setState(() => _facilityParking = val ?? false),
                    ),
                  ),
                  Expanded(
                    child: _buildCheckboxItem(
                      'Toilet Umum & Mushola',
                      _facilityToilet,
                      (val) => setState(() => _facilityToilet = val ?? false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildCheckboxItem(
                      'Warung Makan & Kuliner',
                      _facilityCulinary,
                      (val) => setState(() => _facilityCulinary = val ?? false),
                    ),
                  ),
                  Expanded(
                    child: _buildCheckboxItem(
                      'Spot Foto Estetik',
                      _facilityPhotoSpot,
                      (val) =>
                          setState(() => _facilityPhotoSpot = val ?? false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildCheckboxItem(
                      'Pemandu Lokal',
                      _facilityGuide,
                      (val) => setState(() => _facilityGuide = val ?? false),
                    ),
                  ),
                  Expanded(
                    child: _buildCheckboxItem(
                      'Pusat Informasi & Registrasi',
                      _facilityInfoCenter,
                      (val) =>
                          setState(() => _facilityInfoCenter = val ?? false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2Content() {
    final state = ref.watch(contributorViewModelProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.map_rounded,
                  size: 18,
                  color: AppColors.brandBlue,
                ),
                const SizedBox(width: 8),
                Text(
                  'Peta Interactive & Jalur (Route)',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.successGreenPastel,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 11,
                    color: AppColors.successGreenDark,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Jalur Terhubung',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.successGreenDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ContributorRouteMapWidget(
          pois: state.pois,
          height: 240,
          selectedPoiIndex: _selectedPoiIndex,
          onPoiMarkerTap: (index) {
            setState(() => _selectedPoiIndex = index);
          },
          onMapTap: (point) {
            _showAddPoiDialog(
              context,
              initialLat: point.latitude,
              initialLng: point.longitude,
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Titik Koordinat Ditambahkan',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showAddPoiDialog(context),
              icon: const Icon(
                Icons.add_rounded,
                size: 14,
                color: AppColors.brandBlue,
              ),
              label: Text(
                'Tambah Titik',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.pois.length,
          separatorBuilder: (ctx, idx) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final poi = state.pois[index];
            return InkWell(
              onTap: () {
                setState(() => _selectedPoiIndex = index);
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _selectedPoiIndex == index
                      ? AppColors.brandBluePastel.withValues(alpha: 0.35)
                      : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _selectedPoiIndex == index
                        ? AppColors.brandBlue
                        : AppColors.slateBorder,
                    width: _selectedPoiIndex == index ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        poi.name.contains('Puncak')
                            ? Icons.terrain_rounded
                            : poi.name.contains('Air')
                            ? Icons.water_drop_rounded
                            : poi.name.contains('Camp')
                            ? Icons.night_shelter_rounded
                            : Icons.flag_rounded,
                        size: 20,
                        color: AppColors.brandBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            poi.name,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                '${poi.type} • ',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.slateTextMuted,
                                ),
                              ),
                              Text(
                                '${poi.elevationMdpl} mdpl',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'GPS: ${poi.lat}, ${poi.lng}',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: AppColors.slateTextLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: index > 0
                              ? () {
                                  ref
                                      .read(
                                        contributorViewModelProvider.notifier,
                                      )
                                      .movePoiUp(index);
                                  setState(() {
                                    if (_selectedPoiIndex == index) {
                                      _selectedPoiIndex = index - 1;
                                    } else if (_selectedPoiIndex == index - 1) {
                                      _selectedPoiIndex = index;
                                    }
                                  });
                                }
                              : null,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: index > 0
                                  ? AppColors.pageBackground
                                  : AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.keyboard_arrow_up_rounded,
                              size: 22,
                              color: index > 0
                                  ? AppColors.brandBlue
                                  : AppColors.slateBorder,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: index < state.pois.length - 1
                              ? () {
                                  ref
                                      .read(
                                        contributorViewModelProvider.notifier,
                                      )
                                      .movePoiDown(index);
                                  setState(() {
                                    if (_selectedPoiIndex == index) {
                                      _selectedPoiIndex = index + 1;
                                    } else if (_selectedPoiIndex == index + 1) {
                                      _selectedPoiIndex = index;
                                    }
                                  });
                                }
                              : null,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: index < state.pois.length - 1
                                  ? AppColors.pageBackground
                                  : AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 22,
                              color: index < state.pois.length - 1
                                  ? AppColors.brandBlue
                                  : AppColors.slateBorder,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () {
                            ref
                                .read(contributorViewModelProvider.notifier)
                                .deletePoi(index);
                            if (_selectedPoiIndex == index) {
                              setState(() => _selectedPoiIndex = null);
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.pageBackground,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.badgeRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.infoCyanPastel,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.infoCyanPastel),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_rounded,
                size: 18,
                color: AppColors.infoCyanDark,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tips Lapangan Contributor:',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.infoCyanText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pastikan posisi koordinat Pos Sumber Air dan Shelter diisi seakurat mungkin karena informasi ini sangat kritikal untuk tim SAR dan keselamatan pendaki.',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.infoCyanText,
                        height: 1.3,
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

  Widget _buildSuccessStep() {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'Destinasi Saya',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.brandBluePastel,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 64,
                color: AppColors.brandBlue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Rute Berhasil Dikirim!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Terima kasih! Rute \'Pendakian Mt. Gede via Cibodas\' sedang dalam proses verifikasi tim kurator.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMedium,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.slateBorder),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Status Verifikasi Rute',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandBluePastel,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Step 2 dari 3',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStepperItem(
                          icon: Icons.check_rounded,
                          iconColor: AppColors.cardWhite,
                          iconBgColor: AppColors.successGreen,
                          title: 'Dikirim',
                          status: 'Selesai',
                          statusColor: AppColors.successGreenDark,
                          statusBgColor: AppColors.successGreenPastel,
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 2,
                        color: AppColors.successGreen,
                      ),
                      Expanded(
                        child: _buildStepperItem(
                          icon: Icons.search_rounded,
                          iconColor: AppColors.rewardAmberDark,
                          iconBgColor: AppColors.rewardAmberPastel,
                          title: 'Proses Kurasi',
                          status: 'Tinjauan',
                          statusColor: AppColors.rewardAmberDark,
                          statusBgColor: AppColors.rewardAmberPastel,
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 2,
                        color: AppColors.slateBorder,
                      ),
                      Expanded(
                        child: _buildStepperItem(
                          icon: Icons.public_rounded,
                          iconColor: AppColors.slateTextLight,
                          iconBgColor: AppColors.slateDivider,
                          title: 'Publikasi',
                          status: 'Menunggu',
                          statusColor: AppColors.slateTextMuted,
                          statusBgColor: AppColors.slateDivider,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: AppColors.slateTextMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Estimasi waktu tinjauan oleh Field Guide: 1x24 jam.',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextMedium,
                          ),
                        ),
                      ],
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
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Cek Status di Destinasi Saya',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: Text(
                'Kembali ke Beranda',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String status,
    required Color statusColor,
    required Color statusBgColor,
  }) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.slateTextDark,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: statusBgColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    final nextLabels = ['Lanjut: Titik Koordinat GPS', 'Kirim untuk Kurasi'];

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: () {
                if (_currentStep > 1) {
                  setState(() => _currentStep--);
                } else {
                  Navigator.of(context).pop();
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.slateTextDark,
                side: const BorderSide(color: AppColors.slateBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.arrow_back_rounded,
                    size: 16,
                    color: AppColors.slateTextDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Kembali',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep < 2) {
                  setState(() => _currentStep++);
                } else {
                  final activeFacilities = <String>[];
                  if (_facilityParking) {
                    activeFacilities.add('Area Parkir Kendaraan');
                  }
                  if (_facilityToilet) {
                    activeFacilities.add('Toilet Umum & Mushola');
                  }
                  if (_facilityCulinary) {
                    activeFacilities.add('Warung Makan & Kuliner');
                  }
                  if (_facilityPhotoSpot) {
                    activeFacilities.add('Spot Foto Estetik');
                  }
                  if (_facilityGuide) activeFacilities.add('Pemandu Lokal');
                  if (_facilityInfoCenter) {
                    activeFacilities.add('Pusat Informasi & Registrasi');
                  }

                  final newDest = ContributorDestination(
                    id: 'dest-${DateTime.now().millisecondsSinceEpoch}',
                    title: _titleController.text.isNotEmpty
                        ? _titleController.text
                        : 'Jalur Pendakian Baru',
                    category: '$_selectedCategory • $_selectedDifficulty',
                    difficulty: _selectedDifficulty,
                    region: _regionController.text.isNotEmpty
                        ? _regionController.text
                        : 'Wonosobo, Jawa Tengah',
                    status: ContributorDestinationStatus.pending,
                    distanceKm: 4.8,
                    elevationMdpl: 1803,
                    submissionTime: 'Baru saja',
                    curationNotice: 'Review Tim Viaja! maks. 1x24 jam. Kami memverifikasi koordinat GPS dan kepatuhan konservasi.',
                    imagePath: _photoSpots.isNotEmpty
                        ? _photoSpots.first['imagePath']!
                        : 'assets/images/destination_borobudur.png',
                    openingHours: _openingHoursController.text.isNotEmpty
                        ? _openingHoursController.text
                        : '06:30 - 17:00 WIB',
                    ticketPrice: _ticketPriceController.text.isNotEmpty
                        ? _ticketPriceController.text
                        : 'Rp 50.000',
                    accessTime: _accessTimeController.text.isNotEmpty
                        ? _accessTimeController.text
                        : '5 mnt Jalan Kaki',
                    entryRoute: _entryRouteController.text.isNotEmpty
                        ? _entryRouteController.text
                        : 'Rute ke Gerbang Utama',
                    facilities: activeFacilities,
                  );
                  ref
                      .read(contributorViewModelProvider.notifier)
                      .addDestination(newDest);
                  setState(() => _currentStep = 3);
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      nextLabels[_currentStep - 1],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.cardWhite,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoThumbnail({
    required String imagePath,
    required String label,
    bool showDelete = false,
    VoidCallback? onDelete,
  }) {
    return Column(
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imagePath.startsWith('assets/')
                  ? Image.asset(
                      imagePath,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.slateDivider,
                      ),
                    )
                  : Image.file(
                      File(imagePath),
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.slateDivider,
                      ),
                    ),
            ),
            if (showDelete)
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: AppColors.shadowLight, blurRadius: 2),
                      ],
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 15,
                      color: AppColors.badgeRed,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 72,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMedium,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddPhotoBox({VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.brandBlue.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 20,
                  color: AppColors.brandBlue,
                ),
                const SizedBox(height: 4),
                Text(
                  '+ Foto Spot',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  void _showAddPhotoSpotDialog() {
    final labelController = TextEditingController(
      text: 'Pos ${_photoSpots.length} Shelter',
    );
    String selectedAsset = 'assets/images/destination_gedong_songo.png';
    final availableAssets = [
      'assets/images/curuglawe.jpg',
      'assets/images/kotatuasemarang.jpg',
      'assets/images/feeds/feed_danau_toba.png',
      'assets/images/destination_borobudur.png',
      'assets/images/destination_curug_lawe.png',
      'assets/images/destination_gedong_songo.png',
      'assets/images/search/kawah_ijen_hd.jpg',
      'assets/images/search/ranu_kumbolo_hd.jpg',
      'assets/images/search/coban_rondo_hd.jpg',
      'assets/images/search/lawang_sewu_hd.jpg',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 20,
              ),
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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tambah Foto Spot Rute',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nama / Label Spot',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: labelController,
                    style: GoogleFonts.poppins(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Pos 2 Sumber Air, Puncak',
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pilihan Sumber Foto',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            try {
                              final picker = ImagePicker();
                              final file = await picker.pickImage(
                                source: ImageSource.camera,
                                maxWidth: 1920,
                                maxHeight: 1080,
                                imageQuality: 85,
                              );
                              if (file != null) {
                                setSheetState(() => selectedAsset = file.path);
                              }
                            } catch (_) {}
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.brandBluePastel,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: !selectedAsset.startsWith('assets/')
                                    ? AppColors.brandBlue
                                    : AppColors.brandBluePastel,
                                width: !selectedAsset.startsWith('assets/')
                                    ? 1.5
                                    : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.camera_alt_rounded,
                                  color: AppColors.brandBlue,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Ambil Kamera',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            try {
                              final picker = ImagePicker();
                              final file = await picker.pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 1920,
                                maxHeight: 1080,
                                imageQuality: 85,
                              );
                              if (file != null) {
                                setSheetState(() => selectedAsset = file.path);
                              }
                            } catch (_) {}
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.successGreenPastel,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: !selectedAsset.startsWith('assets/')
                                    ? AppColors.successGreen
                                    : AppColors.successGreenPastel,
                                width: !selectedAsset.startsWith('assets/')
                                    ? 1.5
                                    : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.photo_library_rounded,
                                  color: AppColors.successGreen,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Pilih Galeri',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.successGreenDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!selectedAsset.startsWith('assets/')) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(
                        children: [
                          Image.file(
                            File(selectedAsset),
                            height: 90,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.cardWhite,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.brandBlue,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Atau Pilih dari Galeri Destinasi',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: availableAssets.length,
                      separatorBuilder: (c, i) => const SizedBox(width: 8),
                      itemBuilder: (c, i) {
                        final asset = availableAssets[i];
                        final isSelected = asset == selectedAsset;
                        return GestureDetector(
                          onTap: () {
                            setSheetState(() => selectedAsset = asset);
                          },
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.brandBlue
                                    : AppColors.slateBorder,
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    asset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (ctx, err, stack) =>
                                        Container(
                                          color: AppColors.slateDivider,
                                        ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      color: AppColors.brandBlue.withValues(
                                        alpha: 0.25,
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.cardWhite,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        final label = labelController.text.trim().isNotEmpty
                            ? labelController.text.trim()
                            : 'Spot ${_photoSpots.length + 1}';
                        setState(() {
                          _photoSpots.add({
                            'imagePath': selectedAsset,
                            'label': label,
                          });
                        });
                        Navigator.of(dialogCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.brandBlue,
                            content: Text(
                              'Foto spot "$label" berhasil ditambahkan.',
                              style: GoogleFonts.poppins(
                                color: AppColors.cardWhite,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Tambahkan Foto Spot',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSelectChip(String label) {
    final isSelected = _selectedCategory == label;
    return ChoiceChip(
      label: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? AppColors.cardWhite : AppColors.slateTextMedium,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.brandBlue,
      backgroundColor: AppColors.pageBackground,
      showCheckmark: false,
      side: BorderSide(
        color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (val) {
        if (val) setState(() => _selectedCategory = label);
      },
    );
  }

  Widget _buildDifficultyChip(String label) {
    final isSelected = _selectedDifficulty == label;
    return ChoiceChip(
      label: Text(
        isSelected ? '✓ $label' : label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? AppColors.rewardAmberDark
              : AppColors.slateTextMedium,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.rewardAmberPastel,
      backgroundColor: AppColors.pageBackground,
      showCheckmark: false,
      side: BorderSide(
        color: isSelected ? AppColors.rewardAmberBorder : AppColors.slateBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (val) {
        if (val) setState(() => _selectedDifficulty = label);
      },
    );
  }

  Widget _buildCheckboxItem(
    String label,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: value,
            activeColor: AppColors.brandBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            side: const BorderSide(color: AppColors.slateBorder),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
      ],
    );
  }

  void _showAddPoiDialog(
    BuildContext context, {
    double? initialLat,
    double? initialLng,
  }) {
    final nameCtrl = TextEditingController(text: 'Pos Baru');
    final typeCtrl = TextEditingController(text: 'Pos Shelter');
    final eleCtrl = TextEditingController(text: '1200');
    final latCtrl = TextEditingController(
      text: initialLat != null ? initialLat.toStringAsFixed(4) : '-8.3850',
    );
    final lngCtrl = TextEditingController(
      text: initialLng != null ? initialLng.toStringAsFixed(4) : '116.4180',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: AppColors.cardWhite,
          title: Text(
            'Tambah Titik Koordinat',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nama Pos / Waypoint',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: nameCtrl,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.slateBorder,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tipe / Kategori',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: typeCtrl,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.slateBorder,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Elevasi (mdpl)',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: eleCtrl,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.slateBorder,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Latitude',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: latCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.poppins(fontSize: 12),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.pageBackground,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.slateBorder,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Longitude',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: lngCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.poppins(fontSize: 12),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.pageBackground,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.slateBorder,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Batal',
                style: GoogleFonts.poppins(
                  color: AppColors.slateTextMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim().isEmpty
                    ? 'Pos Titik Baru'
                    : nameCtrl.text.trim();
                final type = typeCtrl.text.trim().isEmpty
                    ? 'Waypoint'
                    : typeCtrl.text.trim();
                final ele = int.tryParse(eleCtrl.text) ?? 1000;
                final lat = double.tryParse(latCtrl.text) ?? -8.3850;
                final lng = double.tryParse(lngCtrl.text) ?? 116.4180;
                final newPoi = ContributorPoi(
                  id: 'poi-${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  type: type,
                  elevationMdpl: ele,
                  lat: lat,
                  lng: lng,
                );
                ref.read(contributorViewModelProvider.notifier).addPoi(newPoi);
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.successGreenDark,
                    content: Text(
                      'Titik koordinat berhasil ditambahkan ke rute.',
                      style: GoogleFonts.poppins(color: AppColors.cardWhite),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Tambahkan',
                style: GoogleFonts.poppins(
                  color: AppColors.cardWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
