import 'package:flutter/material.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_ketentuan_dialog.dart';

class EventPrizeView extends ConsumerWidget {
  const EventPrizeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventViewModelProvider);
    final viewModel = ref.read(eventViewModelProvider.notifier);
    final role = viewModel.getUserRole();
    final topEntry = state.leaderboard.isNotEmpty
        ? state.leaderboard.first
        : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.eventBackgroundDark,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              10,
              ResponsiveLayout.horizontalPadding(context),
              24,
            ),
            child: ResponsiveCenter(
              maxWidth: 1080,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(
                    context,
                    roundTitle: state.activeBabak.roundTitle,
                  ),
                  const SizedBox(height: 16),
                  if (ResponsiveLayout.isTabletOrDesktop(context))
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildGrandPrizeCard(
                                state.activeBabak.grandPrize,
                              ),
                              const SizedBox(height: 12),
                              _buildClaimXpButton(
                                context,
                                state,
                                viewModel,
                                role,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 5,
                          child: _buildTopRankCard(context, state, topEntry),
                        ),
                      ],
                    )
                  else ...[
                    _buildGrandPrizeCard(state.activeBabak.grandPrize),
                    const SizedBox(height: 12),
                    _buildClaimXpButton(context, state, viewModel, role),
                    const SizedBox(height: 20),
                    _buildTopRankCard(context, state, topEntry),
                  ],
                  const SizedBox(height: 20),
                  _buildMenuEvent(context, state),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, {String roundTitle = ''}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.cardWhite,
            size: 20,
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.cardWhite.withValues(alpha: 0.1),
            shape: const CircleBorder(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                roundTitle.isNotEmpty
                    ? roundTitle
                    : 'EVENT PENJELAJAH',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppColors.infoCyan,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hadiah & Menu Event',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Pilih lokasi, baca petunjuk, lalu temukan kodenya.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGrandPrizeCard(EventPrizeInfo prize) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.eventCardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.eventCardBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.rewardAmber.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        prize.badgeText,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: AppColors.goldPillText,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.infoCyan.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        prize.countText,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.infoCyan,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  prize.title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  prize.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 84,
            height: 94,
            decoration: BoxDecoration(
              color: AppColors.eventSurfaceDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.infoCyan.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.infoCyan.withValues(alpha: 0.15),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.infoCyan,
                  size: 38,
                ),
                const SizedBox(height: 4),
                Text(
                  'GRAND PRIZE',
                  style: GoogleFonts.poppins(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.cardWhite.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimXpButton(
    BuildContext context,
    EventState state,
    EventViewModel viewModel,
    EventParticipantRole role,
  ) {
    final isCompleted = state.activeBabak.status == EventStatus.completed;
    final isAlreadyClaimed = state.activeBabak.bonusClaimed;
    final isNonParticipant = role == EventParticipantRole.nonParticipant;

    String buttonLabel;
    bool isEnabled;
    VoidCallback? onPressed;

    if (!isCompleted) {
      buttonLabel = 'Tersedia setelah event berakhir';
      isEnabled = false;
      onPressed = null;
    } else if (isAlreadyClaimed) {
      buttonLabel = 'XP Sudah Diklaim';
      isEnabled = false;
      onPressed = null;
    } else if (isNonParticipant) {
      buttonLabel = 'Mulai Berburu Kunci';
      isEnabled = true;
      onPressed = () => Navigator.of(context).pop();
    } else {
      buttonLabel = 'Klaim XP';
      isEnabled = true;
      onPressed = () async {
        final result = await viewModel.claimBonus();
        if (context.mounted) _showClaimXpFeedback(context, result);
      };
    }

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isEnabled
              ? const LinearGradient(
                  colors: [AppColors.cyanVibrant, AppColors.brandBlue],
                )
              : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: isEnabled
                ? AppColors.transparent
                : AppColors.eventCardDark,
            shadowColor: AppColors.transparent,
            disabledBackgroundColor: AppColors.eventCardDark,
            foregroundColor: AppColors.cardWhite,
            disabledForegroundColor: AppColors.slateTextMuted,
            side: isEnabled
                ? BorderSide.none
                : const BorderSide(color: AppColors.eventCardBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isAlreadyClaimed
                    ? Icons.check_circle_rounded
                    : (isNonParticipant
                          ? Icons.vpn_key_rounded
                          : Icons.bolt_rounded),
                size: 18,
                color: isEnabled
                    ? AppColors.rewardAmber
                    : AppColors.slateTextMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  buttonLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClaimXpFeedback(
    BuildContext context,
    EventBonusClaimResult result,
  ) {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.eventModalOverlay,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.transparent,
        child: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            ctx,
            maxWidth: 460,
          ),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.eventSurfaceDark,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.eventCardBorder, width: 1.2),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmberPastel,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.rewardAmber.withValues(alpha: 0.5),
                    ),
                  ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.rewardAmber,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                result.isSuccess
                    ? 'Bonus XP Berhasil Diklaim!'
                    : 'Info Bonus XP',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                result.message,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.slateTextLight,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Tutup',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
      ),
    );
  }

  Widget _buildTopRankCard(
    BuildContext context,
    EventState state,
    dynamic topEntry,
  ) {
    final isCompleted = state.activeBabak.status == EventStatus.completed;
    final topName = topEntry != null ? topEntry.name : 'Belum ada peringkat';
    final topKeys = topEntry != null ? topEntry.keysCount : 0;
    final topInitials = topEntry != null ? topEntry.initials : '-';

    String statusChipText;
    Color chipColor;
    if (!isCompleted) {
      statusChipText = 'Peluang Tertinggi';
      chipColor = AppColors.rewardAmber;
    } else {
      if (topKeys == 3) {
        statusChipText = 'Pemenang Grand Prize';
        chipColor = AppColors.rewardAmber;
      } else {
        statusChipText = 'Tidak Ada Pemenang';
        chipColor = AppColors.slateTextMuted;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'PUNCAK KLASEMEN',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.goldPillText,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isCompleted ? 'BABAK SELESAI' : 'BABAK BERJALAN',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.slateTextMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.eventCardDark,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.rewardAmber.withValues(alpha: 0.5),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.rewardAmber,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      topInitials,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: const BoxDecoration(
                        color: AppColors.rewardAmber,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '#1',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: AppColors.eventBackgroundDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      topName,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: chipColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusChipText,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: chipColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$topKeys Kunci',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rewardAmber,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  AppNav.push(
                    context,
                    AppRoutes.eventLeaderboard,
                    fallback: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => eventLeaderboardPage(context),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.eventSurfaceDark,
                  foregroundColor: AppColors.cardWhite,
                  side: const BorderSide(color: AppColors.eventCardBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Klasemen',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuEvent(BuildContext context, EventState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MENU EVENT',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.cardWhite.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.eventCardDark,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.eventCardBorder, width: 1),
          ),
          child: Column(
            children: [
              _buildMenuItem(
                icon: Icons.article_outlined,
                title: 'Ketentuan Event',
                subtitle: 'Syarat & mekanisme misi',
                hasChevron: true,
                onTap: () {
                  EventKetentuanDialog.show(
                    context,
                    terms: state.activeBabak.terms,
                    eventTitle: state.activeBabak.title,
                  );
                },
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.eventCardBorder.withValues(alpha: 0.5),
              ),
              _buildMenuItem(
                icon: Icons.location_on_outlined,
                title: 'Tempat & Lokasi Event',
                subtitle: '${state.totalDestinations} Titik Pos Event',
                hasChevron: true,
                onTap: () {
                  final nav = Navigator.of(context);
                  if (nav.canPop()) {
                    nav.pop();
                  } else {
                    AppNav.pushReplacement(
                      context,
                      AppRoutes.events,
                      fallback: () => nav.pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const EventView(),
                        ),
                      ),
                    );
                  }
                },
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.eventCardBorder.withValues(alpha: 0.5),
              ),
              _buildMenuItem(
                icon: Icons.calendar_today_outlined,
                title: 'Periode Event',
                subtitle: state.activeBabak.periodText.isNotEmpty
                    ? state.activeBabak.periodText
                    : '-',
                hasChevron: true,
                onTap: () {
                  _showPeriodScheduleDialog(context, state.activeBabak);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool hasChevron,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.infoCyan.withValues(alpha: 0.4),
                ),
              ),
              child: Icon(icon, color: AppColors.infoCyan, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: AppColors.slateTextLight,
                    ),
                  ),
                ],
              ),
            ),
            if (hasChevron)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.slateTextLight,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  void _showPeriodScheduleDialog(BuildContext context, EventBabak babak) {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.eventModalOverlay,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.transparent,
        child: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            ctx,
            maxWidth: 460,
          ),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.eventSurfaceDark,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.eventCardBorder, width: 1.2),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.cyanVibrant.withValues(alpha: 0.5),
                  ),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.cyanVibrant,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Jadwal Resmi Event',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.eventCardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.eventCardBorder),
                ),
                child: Text(
                  babak.periodText.isNotEmpty
                      ? 'Jadwal: ${babak.periodText}'
                      : 'Jadwal event aktif',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cyanVibrant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Seluruh pos perburuan kunci aktif selama periode babak ini berlangsung. Pastikan menyelesaikan seluruh pos sebelum periode berakhir.',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: AppColors.slateTextLight,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cyanVibrant,
                    foregroundColor: AppColors.eventBackgroundDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  child: Text(
                    'Tutup',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
      ),
    );
  }
}
