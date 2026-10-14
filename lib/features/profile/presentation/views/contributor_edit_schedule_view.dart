import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_success_sheet.dart';

class ContributorEditScheduleView extends StatefulWidget {
  const ContributorEditScheduleView({super.key});

  @override
  State<ContributorEditScheduleView> createState() =>
      _ContributorEditScheduleViewState();
}

class _ContributorEditScheduleViewState
    extends State<ContributorEditScheduleView> {
  final TextEditingController _startDateController =
      TextEditingController(text: '10/12/2026');
  final TextEditingController _endDateController =
      TextEditingController(text: '10/14/2026');
  final TextEditingController _mepoTimeController =
      TextEditingController(text: '09:00 PM');
  final TextEditingController _cutoffController =
      TextEditingController(text: '10/10/2026, 11:59 PM');
  final TextEditingController _mepoLocationController = TextEditingController(
      text: 'Stasiun Purwokerto - Pintu Keluar Timur');
  final TextEditingController _destinationController =
      TextEditingController(text: 'Basecamp Kalilembu, Wonosobo');
  final TextEditingController _mapsLinkController = TextEditingController(
      text: 'https://maps.google.com/?q=-7.25,109.95');

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _mepoTimeController.dispose();
    _cutoffController.dispose();
    _mepoLocationController.dispose();
    _destinationController.dispose();
    _mapsLinkController.dispose();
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
              'Edit Jadwal & Detail Trip',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            Text(
              'Kelola Jadwal & Kuota Peserta',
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
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.slateTextDark,
                      side: const BorderSide(color: AppColors.slateBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Batal',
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
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ContributorSuccessSheet.show(
                        context,
                        title: 'Berhasil',
                        message: 'Jadwal Berhasil Disimpan',
                        onContinue: () => Navigator.of(context).pop(),
                      );
                    },
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text(
                      'Simpan & Broadcast Perubahan',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandBlue,
                      foregroundColor: AppColors.cardWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
            _buildActiveBanner(),
            const SizedBox(height: 12),
            _buildQuotaCard(),
            const SizedBox(height: 16),
            _buildScheduleCard(),
            const SizedBox(height: 16),
            _buildMepoCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.eventNavyStart,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'OPERASIONAL LAPANGAN AKTIF',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Basecamp Kalilembu',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.brandBluePastel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Mt. Prau via Kalilembu (2.565 MDPL)',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.cardWhite,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 13,
                color: AppColors.brandBluePastel,
              ),
              const SizedBox(width: 4),
              Text(
                '12 - 14 Okt 2026 • Briefing: 16:30 WIB Hari Ini',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.brandBluePastel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: AppColors.brandBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STATUS KUOTA LAPANGAN',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBlue,
                ),
              ),
              Text(
                '12 Peserta Terdaftar',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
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
                  const Icon(
                    Icons.access_time_rounded,
                    size: 18,
                    color: AppColors.brandBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'WAKTU & BATAS PENDAFTARAN',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.infoCyanPastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'WIB (GMT+7)',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.infoCyanText,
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jam Kumpul Mepo *',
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
                    const SizedBox(height: 4),
                    Text(
                      'Briefing basecamp: 16:30 WIB',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColors.slateTextLight,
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
                      'Batas Registrasi (Cut-Off)',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _cutoffController,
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
                    const SizedBox(height: 4),
                    Text(
                      'H-2 sebelum keberangkatan',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColors.slateTextLight,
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

  Widget _buildMepoCard() {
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
              const Icon(
                Icons.pin_drop_rounded,
                size: 18,
                color: AppColors.brandBlue,
              ),
              const SizedBox(width: 8),
              Text(
                'TITIK TEMU & RUTE EKSPEDISI',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Lokasi Meeting Point (Mepo) *',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _mepoLocationController,
            style: GoogleFonts.poppins(fontSize: 11),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.pageBackground,
              prefixIcon: const Icon(
                Icons.location_on_outlined,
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wilayah / Destinasi Utama',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _destinationController,
                      style: GoogleFonts.poppins(fontSize: 11),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pageBackground,
                        prefixIcon: const Icon(
                          Icons.landscape_outlined,
                          size: 16,
                          color: AppColors.slateTextMuted,
                        ),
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
                      'Link Google Maps Mepo',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _mapsLinkController,
                      style: GoogleFonts.poppins(fontSize: 11),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pageBackground,
                        prefixIcon: const Icon(
                          Icons.link_rounded,
                          size: 16,
                          color: AppColors.slateTextMuted,
                        ),
                        suffixIcon: Container(
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.brandBluePastel,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.open_in_new_rounded,
                                size: 12,
                                color: AppColors.brandBlue,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'Pin',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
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
        ],
      ),
    );
  }
}
