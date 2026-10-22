import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

class ContributorEventFormView extends ConsumerStatefulWidget {
  const ContributorEventFormView({super.key});

  @override
  ConsumerState<ContributorEventFormView> createState() =>
      _ContributorEventFormViewState();
}

class _ContributorEventFormViewState
    extends ConsumerState<ContributorEventFormView> {
  String _selectedBadge = 'GRAND PRIZE';

  final TextEditingController _roundTitleController = TextEditingController(
    text: 'JEJAK NUSANTARA · BABAK 01',
  );
  final TextEditingController _titleController = TextEditingController(
    text: 'Berburu Cahaya Timur',
  );
  final TextEditingController _subtitleController = TextEditingController(
    text: 'Pilih lokasi, baca petunjuk, lalu temukan kodenya.',
  );
  final TextEditingController _startDateController = TextEditingController(
    text: '10/10/2026',
  );
  final TextEditingController _endDateController = TextEditingController(
    text: '24/10/2026',
  );
  final TextEditingController _grandPrizeTitleController =
      TextEditingController(text: 'Jersey Real Madrid');
  final TextEditingController _grandPrizeSubtitleController =
      TextEditingController(text: 'Original Official Match Edition');
  final TextEditingController _itineraryController = TextEditingController(
    text: '• Tenda Kapasitas 4 (Include setup di camp)\n• Makan Utama 5x selama pendakian\n• Simaksi & Asuransi Taman Nasional\n• Guide Berpengalaman & Porter Kelompok\n• Dokumentasi Foto & Drone Footage',
  );

  int _bonusWinnerXp = 500;
  int _bonusKeyHolderXp = 300;
  int _bonusParticipantXp = 100;

  final Set<String> _selectedTerms = {
    'Sistem 1 Kunci per Destinasi',
    'Batas Waktu Periode Countdown',
    'Penentuan Juara Durasi Tercepat',
    'Hadiah Hiburan & Bonus XP Partisipan',
    'Verifikasi Kode GPS Valid',
  };

  String? _coverPhotoPath;

  final List<ContributorEventDestination> _eventDestinations = [
    const ContributorEventDestination(
      id: 'kawah_ijen',
      name: 'Kawah Ijen',
      region: 'Banyuwangi, Jawa Timur',
      imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
      secretCode: 'IJEN01',
      clueLandmark:
          'Cari plang kayu tua elevasi 2.386 mdpl di bibir barat kaldera.',
      clueQrPosition:
          'Tersembunyi di balik tiang penyangga batu belerang sisi utara.',
      clueBestTime:
          'Pukul 03.00 - 05.00 WIB sebelum asap belerang tebal menutup jalur.',
    ),
    const ContributorEventDestination(
      id: 'ranu_kumbolo',
      name: 'Ranu Kumbolo',
      region: 'TN Bromo Tengger Semeru, Jawa Timur',
      imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
      secretCode: 'RANU02',
      clueLandmark: 'Dermaga kayu kecil di tepi danau dekat pos savanna.',
      clueQrPosition:
          'Di balik tiang plang informasi batas konservasi air danau.',
      clueBestTime:
          'Pukul 05.30 - 06.30 WIB saat matahari muncul di celah bukit.',
    ),
    const ContributorEventDestination(
      id: 'candi_borobudur',
      name: 'Candi Borobudur',
      region: 'Magelang, Jawa Tengah',
      imagePath: 'assets/images/search/borobudur_hd.jpg',
      secretCode: 'BORO03',
      clueLandmark:
          'Plat relief Karmawibhangga di lorong lantai dasar sisi tenggara.',
      clueQrPosition: 'Tersembunyi di dekat batu penanda zona inti candi.',
      clueBestTime: 'Pukul 06.00 - 08.00 WIB saat gerbang sunrise tour dibuka.',
    ),
  ];

  final List<Map<String, String>> _destinationCatalog = const [
    {
      'id': 'kawah_ijen',
      'name': 'Kawah Ijen',
      'region': 'Banyuwangi, Jawa Timur',
      'imagePath': 'assets/images/search/kawah_ijen_hd.jpg',
    },
    {
      'id': 'ranu_kumbolo',
      'name': 'Ranu Kumbolo',
      'region': 'TN Bromo Tengger Semeru, Jawa Timur',
      'imagePath': 'assets/images/search/ranu_kumbolo_hd.jpg',
    },
    {
      'id': 'candi_borobudur',
      'name': 'Candi Borobudur',
      'region': 'Magelang, Jawa Tengah',
      'imagePath': 'assets/images/search/borobudur_hd.jpg',
    },
    {
      'id': 'gunung_prau',
      'name': 'Gunung Prau',
      'region': 'Wonosobo, Jawa Tengah',
      'imagePath': 'assets/images/mountain-welcome.png',
    },
    {
      'id': 'candi_gedong_songo',
      'name': 'Candi Gedong Songo',
      'region': 'Bandungan, Semarang, Jawa Tengah',
      'imagePath': 'assets/images/destination_gedong_songo.png',
    },
    {
      'id': 'curug_lawe',
      'name': 'Curug Lawe Benowo',
      'region': 'Ungaran, Semarang, Jawa Tengah',
      'imagePath': 'assets/images/destination_curug_lawe.png',
    },
    {
      'id': 'lawang_sewu',
      'name': 'Lawang Sewu',
      'region': 'Semarang, Jawa Tengah',
      'imagePath': 'assets/images/search/lawang_sewu_hd.jpg',
    },
    {
      'id': 'coban_rondo',
      'name': 'Coban Rondo',
      'region': 'Malang, Jawa Timur',
      'imagePath': 'assets/images/search/coban_rondo_hd.jpg',
    },
    {
      'id': 'pantai_pink',
      'name': 'Pantai Pink',
      'region': 'Lombok Timur, Nusa Tenggara Barat',
      'imagePath': 'assets/images/search/pantai_pink_hd.jpg',
    },
    {
      'id': 'kota_lama_semarang',
      'name': 'Kota Lama Semarang',
      'region': 'Semarang, Jawa Tengah',
      'imagePath': 'assets/images/destination_kota_lama.png',
    },
  ];

  Future<void> _pickCoverPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _coverPhotoPath = file.path;
        });
      }
    } catch (_) {}
  }

  void _showCoverSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
                'Unggah Foto Cover Event',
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
                  'Gunakan kamera untuk mengambil foto cover',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickCoverPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.successGreenPastel,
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
                    color: AppColors.navyDarkText,
                  ),
                ),
                subtitle: Text(
                  'Pilih gambar banner dari galeri HP',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickCoverPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDestinationSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.55,
            child: Column(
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
                  'Pilih Destinasi untuk Pos Baru',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navyDarkText,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: _destinationCatalog.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, catIdx) {
                      final cat = _destinationCatalog[catIdx];
                      return Material(
                        color: AppColors.pageBackground,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            final nextIndex = _eventDestinations.length + 1;
                            final codePrefix = cat['name']!
                                .replaceAll(RegExp(r'[^a-zA-Z]'), '')
                                .toUpperCase();
                            final shortCode = codePrefix.length >= 4
                                ? codePrefix.substring(0, 4)
                                : codePrefix.padRight(4, 'X');
                            final codeStr =
                                '$shortCode${nextIndex.toString().padLeft(2, '0')}';

                            setState(() {
                              _eventDestinations.add(
                                ContributorEventDestination(
                                  id: '${cat['id']}_$nextIndex',
                                  name: cat['name']!,
                                  region: cat['region']!,
                                  imagePath: cat['imagePath']!,
                                  secretCode: codeStr,
                                  clueLandmark:
                                      'Landmark utama di area ${cat['name']}.',
                                  clueQrPosition:
                                      'Dekat plang penanda atau pos informasi.',
                                  clueBestTime:
                                      'Pukul 06.00 - 09.00 WIB waktu setempat.',
                                ),
                              );
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: _buildThumbnailImage(
                                    cat['imagePath']!,
                                    width: 44,
                                    height: 44,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat['name']!,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.slateTextDark,
                                        ),
                                      ),
                                      Text(
                                        cat['region']!,
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: AppColors.slateTextMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                  color: AppColors.brandBlue,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDestinationCluesSheet(int index) {
    final dest = _eventDestinations[index];
    final codeCtrl = TextEditingController(text: dest.secretCode);
    final clue1Ctrl = TextEditingController(text: dest.clueLandmark);
    final clue2Ctrl = TextEditingController(text: dest.clueQrPosition);
    final clue3Ctrl = TextEditingController(text: dest.clueBestTime);
    String selectedCatalogId = dest.id;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (dialogCtx, setSheetState) {
          final activeCatalogItem = _destinationCatalog.firstWhere(
            (c) => c['id'] == selectedCatalogId,
            orElse: () => {
              'id': dest.id,
              'name': dest.name,
              'region': dest.region,
              'imagePath': dest.imagePath,
            },
          );

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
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
                        'Kelola Destinasi Pos 0${index + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih Lokasi Destinasi Kunci',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _destinationCatalog.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, catIdx) {
                        final item = _destinationCatalog[catIdx];
                        final isSel = item['id'] == selectedCatalogId;
                        return InkWell(
                          onTap: () {
                            setSheetState(() {
                              selectedCatalogId = item['id']!;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 120,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? AppColors.brandBluePastel
                                  : AppColors.pageBackground,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel
                                    ? AppColors.brandBlue
                                    : AppColors.slateBorder,
                                width: isSel ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    item['imagePath']!,
                                    height: 42,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      height: 42,
                                      color: AppColors.cardWhite,
                                      child: const Icon(
                                        Icons.landscape_rounded,
                                        size: 18,
                                        color: AppColors.brandBlue,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['name']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: isSel
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: isSel
                                        ? AppColors.brandBlueDark
                                        : AppColors.slateTextDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Kode Rahasia Pos Kunci (6 Karakter)',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: codeCtrl,
                    textCapitalization: TextCapitalization.characters,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      hintText: 'Contoh: IJEN01',
                      prefixIcon: const Icon(
                        Icons.key_rounded,
                        size: 16,
                        color: AppColors.brandBlue,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Petunjuk 1: Titik Acuan Landmark',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: clue1Ctrl,
                    style: GoogleFonts.poppins(fontSize: 11),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      hintText: 'Cari plang kayu tua elevasi...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Petunjuk 2: Posisi QR Fisik',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: clue2Ctrl,
                    style: GoogleFonts.poppins(fontSize: 11),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      hintText: 'Di balik tiang penyangga...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Petunjuk 3: Waktu Terbaik',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: clue3Ctrl,
                    style: GoogleFonts.poppins(fontSize: 11),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      hintText: 'Pukul 05.00 - 07.00 WIB...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _eventDestinations[index] = _eventDestinations[index]
                              .copyWith(
                                id: activeCatalogItem['id'],
                                name: activeCatalogItem['name'],
                                region: activeCatalogItem['region'],
                                imagePath: activeCatalogItem['imagePath'],
                                secretCode: codeCtrl.text.trim().toUpperCase(),
                                clueLandmark: clue1Ctrl.text.trim(),
                                clueQrPosition: clue2Ctrl.text.trim(),
                                clueBestTime: clue3Ctrl.text.trim(),
                              );
                        });
                        Navigator.of(sheetContext).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Simpan Destinasi & Clue',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildThumbnailImage(
    String path, {
    double width = 54,
    double height = 54,
  }) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: AppColors.pageBackground,
          child: const Icon(
            Icons.terrain_rounded,
            color: AppColors.brandBlue,
            size: 20,
          ),
        ),
      );
    }
    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: AppColors.pageBackground,
        child: const Icon(
          Icons.terrain_rounded,
          color: AppColors.brandBlue,
          size: 20,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _roundTitleController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _grandPrizeTitleController.dispose();
    _grandPrizeSubtitleController.dispose();
    _itineraryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          'Buat Event & Ekspedisi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () {
                      ref
                          .read(contributorViewModelProvider.notifier)
                          .addEvent(
                            _buildEvent(ContributorEventStatus.inProgress),
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.brandBlue,
                          content: Text(
                            'Draft event disimpan di Event Saya. Publikasikan kapan saja.',
                            style: GoogleFonts.poppins(
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.slateTextDark,
                      side: const BorderSide(color: AppColors.slateBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Simpan Draft',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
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
                      final newEvent = _buildEvent(
                        ContributorEventStatus.active,
                      );
                      ref
                          .read(contributorViewModelProvider.notifier)
                          .addEvent(newEvent);
                      ProfileDialogs.showSuccess(
                        context: context,
                        title: 'Berhasil',
                        message: 'Event Baru Berhasil Disimpan',
                        buttonText: 'Lanjutkan',
                        onContinue: () => Navigator.of(context).pop(),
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
                      '+ Terbitkan Event Baru',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSection1(),
            const SizedBox(height: 16),
            _buildSection2(),
            const SizedBox(height: 16),
            _buildSection3(),
            const SizedBox(height: 16),
            _buildSection4(),
          ],
        ),
      ),
    );
  }

  ContributorEvent _buildEvent(ContributorEventStatus status) {
    return ContributorEvent(
      id: 'event-${DateTime.now().millisecondsSinceEpoch}',
      roundTitle: _roundTitleController.text.trim(),
      title: _titleController.text.isNotEmpty
          ? _titleController.text.trim()
          : 'Event Ekspedisi Baru',
      subtitle: _subtitleController.text.trim(),
      type: ContributorEventType.expedition,
      status: status,
      startDate: _startDateController.text.trim(),
      endDate: _endDateController.text.trim(),
      meetingPoint: '',
      region: _eventDestinations.isNotEmpty
          ? _eventDestinations.map((d) => d.name).join(' • ')
          : 'Indonesia',
      imagePath:
          _coverPhotoPath ??
          (_eventDestinations.isNotEmpty
              ? _eventDestinations.first.imagePath
              : 'assets/images/search/borobudur_hd.jpg'),
      destinations: _eventDestinations,
      grandPrizeTitle: _grandPrizeTitleController.text.trim(),
      grandPrizeSubtitle: _grandPrizeSubtitleController.text.trim(),
      grandPrizeBadge: _selectedBadge,
      bonusXpWinner: _bonusWinnerXp,
      bonusXpKeyHolder: _bonusKeyHolderXp,
      bonusXpParticipant: _bonusParticipantXp,
      terms: _selectedTerms.toList(),
    );
  }

  Widget _buildSection1() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '1',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'INFORMASI UTAMA EVENT',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Foto Cover Banner *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          if (_coverPhotoPath == null)
            InkWell(
              onTap: _showCoverSourceSheet,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: AppColors.pageBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.brandBlue.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.brandBluePastel,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        color: AppColors.brandBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Unggah Foto Cover (Maks 5MB)',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Format JPG, PNG (Rasio disarankan 16:9)',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _coverPhotoPath!.startsWith('assets/')
                        ? Image.asset(_coverPhotoPath!, fit: BoxFit.cover)
                        : Image.file(File(_coverPhotoPath!), fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: _showCoverSourceSheet,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadowLight,
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.edit_rounded,
                                  size: 13,
                                  color: AppColors.brandBlue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Ubah',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () {
                            setState(() => _coverPhotoPath = null);
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadowLight,
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: AppColors.badgeRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Text(
            'Judul Babak / Sub Babak *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _roundTitleController,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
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
            'Nama Event Ekspedisi *',
            style: GoogleFonts.poppins(
              fontSize: 11,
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
            'Deskripsi & Subtitle Misi *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _subtitleController,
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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanggal Mulai *',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _startDateController,
                      style: GoogleFonts.poppins(fontSize: 11),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pageBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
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
                      'Tanggal Selesai *',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _endDateController,
                      style: GoogleFonts.poppins(fontSize: 11),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pageBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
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
        ],
      ),
    );
  }

  Widget _buildSection2() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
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
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '2',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'DESTINASI EVENT',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_eventDestinations.length} Destinasi',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Tentukan pos destinasi petualangan dan clue pencarian kodenya',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _eventDestinations.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final dest = _eventDestinations[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.pageBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.slateBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _buildThumbnailImage(
                            dest.imagePath,
                            width: 52,
                            height: 52,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.brandBluePastel,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Pos ${(index + 1).toString().padLeft(2, '0')}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      dest.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.slateTextDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                dest.region,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.slateTextMuted,
                                ),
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
                                      color: AppColors.rewardAmberPastel,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.key_rounded,
                                          size: 10,
                                          color: AppColors.rewardAmberDark,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          'Kunci: ${dest.secretCode}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.rewardAmberDark,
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () =>
                                  _showEditDestinationCluesSheet(index),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.cardWhite,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.slateBorder,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: AppColors.brandBlue,
                                ),
                              ),
                            ),
                            if (_eventDestinations.length > 1) ...[
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    _eventDestinations.removeAt(index);
                                  });
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardWhite,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.slateBorder,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: AppColors.badgeRed,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    if (dest.clueLandmark.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Clue: ${dest.clueLandmark}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextMedium,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: _showAddDestinationSheet,
              icon: const Icon(
                Icons.add_location_alt_rounded,
                size: 16,
                color: AppColors.brandBlue,
              ),
              label: Text(
                '+ Tambah Destinasi Event',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.brandBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection3() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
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
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.rewardAmberPastel,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '3',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rewardAmberDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'HADIAH & BONUS REWARD XP',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _selectedBadge,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.rewardAmberDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Nama Hadiah Utama (Grand Prize) *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _grandPrizeTitleController,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              prefixIcon: const Icon(
                Icons.emoji_events_rounded,
                size: 18,
                color: AppColors.rewardAmber,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Subjudul / Edisi Hadiah *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _grandPrizeSubtitleController,
            style: GoogleFonts.poppins(fontSize: 11),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              hintText: 'Contoh: Original Official Match Edition',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Label Badge Hadiah',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildBadgeChip('GRAND PRIZE'),
              const SizedBox(width: 8),
              _buildBadgeChip('JUARA UTAMA'),
              const SizedBox(width: 8),
              _buildBadgeChip('EKSKLUSIF'),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Distribusi Bonus XP Berjenjang',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Column(
              children: [
                _buildXpRow(
                  label: 'Juara 1 (3 Kunci Tercepat)',
                  value: _bonusWinnerXp,
                  onChanged: (val) => setState(() => _bonusWinnerXp = val),
                ),
                const Divider(height: 18, color: AppColors.slateBorder),
                _buildXpRow(
                  label: 'Pemegang Kunci Pos',
                  value: _bonusKeyHolderXp,
                  onChanged: (val) => setState(() => _bonusKeyHolderXp = val),
                ),
                const Divider(height: 18, color: AppColors.slateBorder),
                _buildXpRow(
                  label: 'Partisipan Jelajah Event',
                  value: _bonusParticipantXp,
                  onChanged: (val) => setState(() => _bonusParticipantXp = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection4() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '4',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'KETENTUAN & REGULASI EVENT',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih ketentuan yang berlaku bagi peserta selama babak event berlangsung',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children:
                [
                  'Sistem 1 Kunci per Destinasi',
                  'Batas Waktu Periode Countdown',
                  'Penentuan Juara Durasi Tercepat',
                  'Hadiah Hiburan & Bonus XP Partisipan',
                  'Verifikasi Kode GPS Valid',
                ].map((term) {
                  final isSel = _selectedTerms.contains(term);
                  return FilterChip(
                    label: Text(
                      term,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                        color: isSel
                            ? AppColors.brandBlue
                            : AppColors.slateTextDark,
                      ),
                    ),
                    selected: isSel,
                    selectedColor: AppColors.brandBluePastel,
                    backgroundColor: AppColors.pageBackground,
                    checkmarkColor: AppColors.brandBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSel
                            ? AppColors.brandBlue
                            : AppColors.slateBorder,
                      ),
                    ),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedTerms.add(term);
                        } else {
                          _selectedTerms.remove(term);
                        }
                      });
                    },
                  );
                }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Catatan Tambahan / Fasilitas Itinerary',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _itineraryController,
            maxLines: 4,
            style: GoogleFonts.poppins(fontSize: 11, height: 1.4),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpRow({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: value > 50 ? () => onChanged(value - 50) : null,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.slateBorder),
                ),
                child: const Icon(
                  Icons.remove_rounded,
                  size: 14,
                  color: AppColors.slateTextDark,
                ),
              ),
            ),
            Container(
              width: 72,
              alignment: Alignment.center,
              child: Text(
                '+$value XP',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.rewardAmberDark,
                ),
              ),
            ),
            InkWell(
              onTap: () => onChanged(value + 50),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.slateBorder),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 14,
                  color: AppColors.slateTextDark,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadgeChip(String badge) {
    final isSelected = _selectedBadge == badge;
    return ChoiceChip(
      label: Text(
        badge,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w700,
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
        color: isSelected ? AppColors.rewardAmber : AppColors.slateBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (val) {
        if (val) setState(() => _selectedBadge = badge);
      },
    );
  }
}
