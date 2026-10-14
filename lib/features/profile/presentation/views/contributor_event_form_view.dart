import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_success_sheet.dart';

class ContributorEventFormView extends ConsumerStatefulWidget {
  const ContributorEventFormView({super.key});

  @override
  ConsumerState<ContributorEventFormView> createState() =>
      _ContributorEventFormViewState();
}

class _ContributorEventFormViewState
    extends ConsumerState<ContributorEventFormView> {
  String _selectedCategory = 'Open Trip';

  final TextEditingController _titleController =
      TextEditingController(text: 'Open Trip Ekspedisi Mt. Prau 3D2N');
  final TextEditingController _regionController =
      TextEditingController(text: 'Wonosobo, Jawa Tengah');
  final TextEditingController _startDateController =
      TextEditingController(text: '10/06/2026');
  final TextEditingController _endDateController =
      TextEditingController(text: '10/09/2026');
  final TextEditingController _mepoController = TextEditingController(
      text: 'Stasiun Purwokerto (Pintu Keluar Timur)');
  final TextEditingController _mepoTimeController =
      TextEditingController(text: '21:00 WIB');
  final TextEditingController _itineraryController = TextEditingController(
    text:
        '• Tenda Kapasitas 4 (Include setup di camp)\n• Makan Utama 5x selama pendakian\n• Simaksi & Asuransi Taman Nasional\n• Guide Berpengalaman & Porter Kelompok\n• Dokumentasi Foto & Drone Footage',
  );

  @override
  void dispose() {
    _titleController.dispose();
    _regionController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _mepoController.dispose();
    _mepoTimeController.dispose();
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
        leading: IconButton(
          icon: const Icon(
            Icons.chevron_left_rounded,
            color: AppColors.cardWhite,
            size: 28,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          children: [
            Text(
              'Buat Event & Ekspedisi',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            Text(
              'Lengkapi Detail Perjalanan & Publikasikan',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColors.brandBluePastel,
              ),
            ),
          ],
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
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.brandBlue,
                          content: Text(
                            'Draft event berhasil disimpan.',
                            style: GoogleFonts.poppins(color: AppColors.cardWhite),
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
                      final newEvent = ContributorEvent(
                        id: 'event-${DateTime.now().millisecondsSinceEpoch}',
                        title: _titleController.text.isNotEmpty
                            ? _titleController.text
                            : 'Event Ekspedisi Baru',
                        type: _selectedCategory == 'Open Trip'
                            ? ContributorEventType.openTrip
                            : _selectedCategory == 'Ekspedisi'
                                ? ContributorEventType.expedition
                                : ContributorEventType.privateTrip,
                        status: ContributorEventStatus.active,
                        startDate: _startDateController.text,
                        endDate: _endDateController.text,
                        meetingPoint: _mepoController.text,
                        region: _regionController.text,
                        imagePath: 'assets/images/feeds/feed_danau_toba.png',
                      );
                      ref
                          .read(contributorViewModelProvider.notifier)
                          .addEvent(newEvent);
                      ContributorSuccessSheet.show(
                        context,
                        title: 'Berhasil',
                        message: 'Event Baru Berhasil Disimpan',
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
          ],
        ),
      ),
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
            'Kategori Event *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildCategoryChip('Open Trip', Icons.explore_outlined),
              const SizedBox(width: 8),
              _buildCategoryChip('Ekspedisi', Icons.terrain_outlined),
              const SizedBox(width: 8),
              _buildCategoryChip('Private Trip', Icons.group_outlined),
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
          Container(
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
                  decoration: BoxDecoration(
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
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Judul Event & Ekspedisi *',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              Text(
                '33/70',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.slateTextLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _titleController,
            style: GoogleFonts.poppins(fontSize: 12),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
            'Destinasi / Wilayah *',
            style: GoogleFonts.poppins(
              fontSize: 11,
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
                color: AppColors.brandBlue,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                    'JADWAL & MEETING POINT',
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
                  '4 Hari 3 Malam',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ],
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
                            horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.slateBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.slateBorder),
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
                            horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.slateBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.slateBorder),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Meeting Point (Titik Kumpul) *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _mepoController,
            style: GoogleFonts.poppins(fontSize: 11),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              prefixIcon: const Icon(
                Icons.pin_drop_outlined,
                size: 16,
                color: AppColors.brandBlue,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
            'Jam Kumpul (Mepo) *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _mepoTimeController,
            style: GoogleFonts.poppins(fontSize: 11),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              prefixIcon: const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: AppColors.brandBlue,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                  '3',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'DESKRIPSI & FASILITAS DETAIL',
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ringkasan Itinerary & Fasilitas *',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
              Text(
                'Include paket',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.slateTextLight,
                ),
              ),
            ],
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
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tambah Fasilitas Cepat:',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              '+ Tenda',
              '+ Makan 5x',
              '+ Simaksi',
              '+ Dokumentasi',
              '+ Guide/Porter',
            ].map((facility) {
              return ActionChip(
                label: Text(
                  facility,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMedium,
                  ),
                ),
                backgroundColor: AppColors.pageBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.slateBorder),
                ),
                onPressed: () {
                  _itineraryController.text =
                      '${_itineraryController.text}\n• ${facility.replaceFirst('+ ', '')}';
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData icon) {
    final isSelected = _selectedCategory == label;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 14,
        color: isSelected ? AppColors.cardWhite : AppColors.brandBlue,
      ),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      onSelected: (val) {
        if (val) setState(() => _selectedCategory = label);
      },
    );
  }
}
