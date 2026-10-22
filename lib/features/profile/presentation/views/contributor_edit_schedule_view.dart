import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

class ContributorEditScheduleView extends ConsumerStatefulWidget {
  final ContributorEvent? event;
  final String eventId;

  const ContributorEditScheduleView({
    super.key,
    this.event,
    this.eventId = 'event-1',
  });

  @override
  ConsumerState<ContributorEditScheduleView> createState() =>
      _ContributorEditScheduleViewState();
}

class _ContributorEditScheduleViewState
    extends ConsumerState<ContributorEditScheduleView> {
  late final TextEditingController _startDateController;
  late final TextEditingController _endDateController;
  late final TextEditingController _briefingController;
  late final TextEditingController _cutoffController;
  late final TextEditingController _regionController;
  late final TextEditingController _meetingPointController;

  @override
  void initState() {
    super.initState();
    final initialEvent = widget.event;
    _startDateController = TextEditingController(
      text: initialEvent?.startDate ?? '10 Okt 2026',
    );
    _endDateController = TextEditingController(
      text: initialEvent?.endDate ?? '24 Okt 2026',
    );
    _briefingController = TextEditingController(
      text: initialEvent?.briefingTime ?? '10 Okt 2026 • 08:00 WIB',
    );
    _cutoffController = TextEditingController(text: '09 Okt 2026, 23:59 WIB');
    _regionController = TextEditingController(
      text: initialEvent?.region ?? 'Jawa Timur & Jawa Tengah',
    );
    _meetingPointController = TextEditingController(
      text: initialEvent?.meetingPoint ?? 'Basecamp Eksplorasi Timur',
    );
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _briefingController.dispose();
    _cutoffController.dispose();
    _regionController.dispose();
    _meetingPointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final viewModel = ref.read(contributorViewModelProvider.notifier);

    final event = widget.event != null
        ? state.events.firstWhere(
            (e) => e.id == widget.event!.id,
            orElse: () => widget.event!,
          )
        : state.events.firstWhere(
            (e) => e.id == widget.eventId,
            orElse: () => state.events.first,
          );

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
          'Edit Jadwal & Detail Event',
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
                      final updated = event.copyWith(
                        startDate: _startDateController.text,
                        endDate: _endDateController.text,
                        briefingTime: _briefingController.text,
                        region: _regionController.text,
                        meetingPoint: _meetingPointController.text,
                      );
                      viewModel.updateEvent(updated);
                      ProfileDialogs.showSuccess(
                        context: context,
                        title: 'Jadwal Disimpan',
                        message: 'Perubahan jadwal dan detail event berhasil disimpan dan disiarkan.',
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
            _buildActiveBanner(event),
            const SizedBox(height: 12),
            _buildQuotaCard(event),
            const SizedBox(height: 16),
            _buildScheduleCard(),
            const SizedBox(height: 16),
            _buildDestinationsCard(event),
            const SizedBox(height: 16),
            _buildPrizeCard(event),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveBanner(ContributorEvent event) {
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
              Flexible(
                child: Text(
                  event.region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.brandBluePastel,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            event.title,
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
              Expanded(
                child: Text(
                  '${event.startDate} - ${event.endDate} • ${event.roundTitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.brandBluePastel,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaCard(ContributorEvent event) {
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
                'STATUS KUOTA PESERTA',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBlue,
                ),
              ),
              Text(
                '${event.participantsCount} Peserta Terdaftar (Kuota: ${event.maxParticipants})',
                style: GoogleFonts.poppins(
                  fontSize: 13,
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
                          horizontal: 10,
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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jam Mulai / Briefing *',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _briefingController,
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
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.slateBorder,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jadwal pembukaan babak resmi',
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
                          horizontal: 10,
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
                    const SizedBox(height: 4),
                    Text(
                      'H-1 sebelum babak dimulai',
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

  Widget _buildDestinationsCard(ContributorEvent event) {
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
                'WILAYAH & DESTINASI KUNCI BABAK',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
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
                      'Wilayah Utama *',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _regionController,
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
                          horizontal: 10,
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
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Titik Koordinasi *',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _meetingPointController,
                      style: GoogleFonts.poppins(fontSize: 11),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pageBackground,
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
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
          const SizedBox(height: 14),
          Text(
            'Destinasi Kunci Event (${event.destinations.length})',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: event.destinations.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final dest = event.destinations[index];
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.pageBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slateBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.key_rounded,
                        color: AppColors.brandBlue,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                dest.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slateTextDark,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandBluePastel,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  dest.secretCode,
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dest.clueLandmark.isNotEmpty
                                ? dest.clueLandmark
                                : dest.region,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPrizeCard(ContributorEvent event) {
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
                Icons.emoji_events_rounded,
                size: 18,
                color: AppColors.rewardAmberDark,
              ),
              const SizedBox(width: 8),
              Text(
                'HADIAH & BONUS XP BABAK',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    event.grandPrizeBadge,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rewardAmberDark,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.grandPrizeTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      Text(
                        event.grandPrizeSubtitle,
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '+${event.bonusXpWinner} XP Juara',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rewardAmberDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.infoCyanPastel,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '+${event.bonusXpKeyHolder} XP Kunci',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.infoCyanText,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.pageBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.slateBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '+${event.bonusXpParticipant} XP Explorer',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextMedium,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
