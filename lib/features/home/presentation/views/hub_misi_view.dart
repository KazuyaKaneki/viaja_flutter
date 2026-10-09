import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class HubMisiView extends ConsumerWidget {
  final bool showBackButton;

  const HubMisiView({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hubMisiViewModelProvider);
    final viewModel = ref.read(hubMisiViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Text(
          'Hub Misi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildMergedLeagueCard(state),
            _buildTwoWeeklyStatCards(),
            _buildActiveEventCard(state),
            _buildOngoingMissionCard(),
            _buildDailyQuestsCard(),
            _buildRegionalMissionsSection(state, viewModel),
            _buildCompletedMissionsSection(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildMergedLeagueCard(HubMisiState state) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: AppColors.leagueSilverGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.tierSilverBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextMedium.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardWhite, width: 1.5),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/avatar_user.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ArkansasPP',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tierSilverText,
                      ),
                    ),
                    Text(
                      'Level 14 Wanderer · 4.200/5.000 XP',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateTextMedium,
                      ),
                    ),
                  ],
                ),
              ),
              ViajaChip(
                label: '5 hari streak',
                icon: Icons.local_fire_department_rounded,
                iconColor: AppColors.streakOrange,
                backgroundColor: AppColors.streakOrangePastel,
                textColor: AppColors.streakOrangeText,
                fontSize: 11,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.tierSilverBorder),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.slateTextMedium.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '2',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.tierSilverText,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'TIER',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ViajaChip(
                          label: 'LIGA PERAK',
                          backgroundColor: AppColors.cardWhite,
                          textColor: AppColors.tierSilverText,
                          fontSize: 10,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                        ),
                        Text(
                          '#7 dari 30 penjelajah',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tierSilverText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.arrow_upward_rounded,
                            color: AppColors.successGreenAlt, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          'naik 2 peringkat',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.successGreenAlt,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 5,
                        backgroundColor:
                            AppColors.cardWhite.withValues(alpha: 0.5),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.brandBlue),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '320 XP lagi ke Liga Emas · reset 3 hari lagi',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppColors.tierSilverText,
                            ),
                          ),
                        ),
                        ViajaChip(
                          label: '880 XP minggu ini',
                          icon: Icons.bolt_rounded,
                          iconColor: AppColors.rewardAmberDark,
                          backgroundColor: AppColors.rewardAmberPastel,
                          textColor: AppColors.rewardAmberText,
                          fontSize: 9,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                        ),
                      ],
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

  Widget _buildTwoWeeklyStatCards() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: AppColors.statMintPastel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.successGreenPastel),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.navigation_rounded,
                          color: AppColors.statMintIcon, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Jarak tempuh',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.statMintText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1.428 km',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    '+12,6 km minggu ini',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: AppColors.statMintText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: AppColors.statPeachPastel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.streakOrangePastel),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          color: AppColors.statPeachIcon, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Streak',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.statPeachText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '5 hari',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    'Rekor 12 hari',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: AppColors.statPeachText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveEventCard(HubMisiState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.infoCyan.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ViajaChip(
                label: 'EVENT AKTIF',
                backgroundColor: Colors.transparent,
                textColor: AppColors.streakOrange,
                fontSize: 10,
                border: Border.all(color: AppColors.streakOrange, width: 1),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      color: AppColors.cardWhite, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '02:28:15',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Berburu Cahaya Timur',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.cardWhite,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Eksplorasi sunrise point eksotis · 3/8 lokasi (38%)',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.infoCyan,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(8, (index) {
              final isFilled = index < 3;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index == 7 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: isFilled
                        ? AppColors.infoCyan
                        : AppColors.cardWhite.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ViajaChip(
                label: '+1.200 XP',
                backgroundColor: AppColors.rewardAmberPastel,
                textColor: AppColors.rewardAmberText,
                fontSize: 10,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
              const SizedBox(width: 6),
              ViajaChip(
                label: 'Lencana Cahaya Timur · Epic',
                backgroundColor: AppColors.missionPurplePastel,
                textColor: AppColors.missionPurpleText,
                fontSize: 10,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppColors.rewardAmber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Peringkat ${state.eventRank}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.play_arrow_rounded,
                    size: 16, color: AppColors.navyDarkText),
                label: Text(
                  'Lanjutkan Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cardWhite,
                  foregroundColor: AppColors.navyDarkText,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOngoingMissionCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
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
              ViajaChip(
                label: 'SEDANG BERJALAN',
                backgroundColor: AppColors.rewardAmberPastel,
                textColor: AppColors.rewardAmberText,
                fontSize: 10,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
              Text(
                'Tantangan #01',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/destination_borobudur.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tantangan Borobudur',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    Text(
                      'Mode Tantangan · Sisa 01:49:30',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.6,
                        minHeight: 5,
                        backgroundColor: AppColors.slateDivider,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.brandBlue),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Waypoint 3 dari 5',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                        Text(
                          '60%',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ViajaChip(
                label: '+1.200 XP',
                backgroundColor: AppColors.rewardAmberPastel,
                textColor: AppColors.rewardAmberText,
                fontSize: 10,
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.stars_rounded,
                  color: AppColors.rewardAmberDark, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Lencana: Borobudur Master Kuil',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ViajaChip(
                label: 'LEGENDARY',
                backgroundColor: AppColors.rarityLegendaryPastel,
                textColor: AppColors.rarityLegendaryText,
                fontSize: 9,
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.play_arrow_rounded,
                  size: 18, color: AppColors.cardWhite),
              label: Text(
                'Lanjutkan Misi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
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
          ),
        ],
      ),
    );
  }

  Widget _buildDailyQuestsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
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
              Text(
                'Misi Harian',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              Text(
                'Reset 18j lagi',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progres Harian',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.slateTextMuted,
                ),
              ),
              Text(
                '1 dari 3 selesai',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: const LinearProgressIndicator(
              value: 0.33,
              minHeight: 4,
              backgroundColor: AppColors.slateDivider,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandBlue),
            ),
          ),
          const SizedBox(height: 12),
          _buildMissionItem(
            title: 'Login ke Viaja',
            subtitle: 'Masuk ke aplikasi hari ini',
            xp: '+10 XP',
            tileIcon: Icons.login_rounded,
            tileColor: AppColors.brandBluePastel,
            tileIconColor: AppColors.brandBlue,
            isDone: true,
          ),
          const Divider(height: 16, color: AppColors.slateDivider),
          _buildMissionItem(
            title: 'Beri 3 stempel',
            subtitle: 'Beri stempel di postingan penjelajah lain',
            xp: '+15 XP',
            tileIcon: Icons.favorite_rounded,
            tileColor: AppColors.socialPinkPastel,
            tileIconColor: AppColors.socialPink,
            progress: '2/3',
            isDone: false,
          ),
          const Divider(height: 16, color: AppColors.slateDivider),
          _buildMissionItem(
            title: 'Bagikan 1 postingan',
            subtitle: 'Ceritakan perjalananmu ke Feeds',
            xp: '+25 XP',
            tileIcon: Icons.share_rounded,
            tileColor: AppColors.infoCyanPastel,
            tileIconColor: AppColors.infoCyanDark,
            isDone: false,
            buttonText: 'Bagikan',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.rewardAmberPastel,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.rewardAmberBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.card_giftcard_rounded,
                    color: AppColors.rewardAmberDark, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Selesaikan 3 misi harian · bonus +100 XP',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rewardAmberText,
                    ),
                  ),
                ),
                Text(
                  '1/3',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.rewardAmberText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionItem({
    required String title,
    required String subtitle,
    required String xp,
    required IconData tileIcon,
    required Color tileColor,
    required Color tileIconColor,
    bool isDone = false,
    String? progress,
    String? buttonText,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(tileIcon, size: 16, color: tileIconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDone
                      ? AppColors.slateTextMuted
                      : AppColors.slateTextDark,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.slateTextLight,
                ),
              ),
            ],
          ),
        ),
        if (progress != null) ...[
          ViajaChip(
            label: progress,
            backgroundColor: AppColors.socialPinkPastel,
            textColor: AppColors.socialPinkText,
            fontSize: 10,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          ),
          const SizedBox(width: 6),
        ],
        if (buttonText != null)
          SizedBox(
            height: 28,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.brandBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
            ),
          )
        else
          ViajaChip(
            label: xp,
            backgroundColor: AppColors.rewardAmberPastel,
            textColor: AppColors.rewardAmberText,
            fontSize: 10,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          ),
        if (isDone) ...[
          const SizedBox(width: 6),
          const Icon(Icons.check_circle_rounded,
              size: 18, color: AppColors.successGreen),
        ],
      ],
    );
  }

  Widget _buildRegionalMissionsSection(
      HubMisiState state, HubMisiViewModel viewModel) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Misi di Wilayah Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                Text(
                  'Magelang, Jawa Tengah · 5 misi tersedia',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              itemCount: state.regions.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == state.selectedRegionIndex;
                return InkWell(
                  onTap: () => viewModel.selectRegion(index),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandBlue
                          : AppColors.slateDivider,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        state.regions[index],
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.cardWhite
                              : AppColors.slateTextMuted,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            itemCount: state.regionalQuests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final quest = state.regionalQuests[index];
              return _buildQuestCard(quest, state, viewModel);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuestCard(
      QuestItem quest, HubMisiState state, HubMisiViewModel viewModel) {
    final isLocked = quest.isLocked(state.userLevel);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quest.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: isLocked
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            AppColors.slateTextMuted,
                            BlendMode.saturation,
                          ),
                          child: Image.asset(
                            quest.imagePath!,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.slateTextDark.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_rounded,
                            size: 15,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ],
                    )
                  : Image.asset(
                      quest.imagePath!,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quest.title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isLocked
                        ? AppColors.slateTextMuted
                        : AppColors.slateTextDark,
                  ),
                ),
                Text(
                  quest.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: isLocked
                        ? AppColors.slateTextLight
                        : AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ViajaChip(
                      label: '${quest.waypointCount} waypoint',
                      backgroundColor: isLocked
                          ? AppColors.slateDivider
                          : AppColors.waypointPastel,
                      textColor: isLocked
                          ? AppColors.slateTextLight
                          : AppColors.waypointText,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                    ),
                    const SizedBox(width: 4),
                    ViajaChip(
                      label: viewModel.formatDuration(quest.durationMinutes),
                      backgroundColor: isLocked
                          ? AppColors.slateDivider
                          : AppColors.durationPastel,
                      textColor: isLocked
                          ? AppColors.slateTextLight
                          : AppColors.durationText,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                    ),
                    const SizedBox(width: 4),
                    _buildDifficultyChip(quest.difficulty, isLocked),
                  ],
                ),
                const SizedBox(height: 6),
                if (isLocked)
                  Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded,
                          size: 14, color: AppColors.slateTextLight),
                      const SizedBox(width: 4),
                      Text(
                        'Butuh Level ${quest.requiredLevel}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.slateBorderLight,
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      const Icon(Icons.stars_rounded,
                          size: 15, color: AppColors.missionPurple),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Lencana: ${quest.badgeTitle ?? quest.title}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (quest.badgeRarity != null) ...[
                        _buildRarityChip(quest.badgeRarity!),
                        const SizedBox(width: 4),
                      ],
                      ViajaChip(
                        label: '+${quest.xpReward} XP',
                        backgroundColor: AppColors.rewardAmberPastel,
                        textColor: AppColors.rewardAmberText,
                        fontSize: 9,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.slateTextLight,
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

  Widget _buildDifficultyChip(MissionDifficulty difficulty, bool isLocked) {
    if (isLocked) {
      return ViajaChip(
        label: 'Tantangan',
        backgroundColor: AppColors.slateDivider,
        textColor: AppColors.slateTextLight,
        fontSize: 9,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );
    }
    switch (difficulty) {
      case MissionDifficulty.easy:
        return ViajaChip(
          label: 'Mudah',
          backgroundColor: AppColors.difficultyEasyPastel,
          textColor: AppColors.difficultyEasyText,
          fontSize: 9,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionDifficulty.medium:
        return ViajaChip(
          label: 'Sedang',
          backgroundColor: AppColors.difficultyMediumPastel,
          textColor: AppColors.difficultyMediumText,
          fontSize: 9,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionDifficulty.hard:
        return ViajaChip(
          label: 'Tantangan',
          backgroundColor: AppColors.difficultyHardPastel,
          textColor: AppColors.difficultyHardText,
          fontSize: 9,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
    }
  }

  Widget _buildRarityChip(MissionRarity rarity) {
    switch (rarity) {
      case MissionRarity.common:
        return ViajaChip(
          label: 'Common',
          backgroundColor: AppColors.rarityCommonPastel,
          textColor: AppColors.rarityCommonText,
          fontSize: 8,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        );
      case MissionRarity.rare:
        return ViajaChip(
          label: 'Rare',
          backgroundColor: AppColors.rarityRarePastel,
          textColor: AppColors.rarityRareText,
          fontSize: 8,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        );
      case MissionRarity.epic:
        return ViajaChip(
          label: 'Epic',
          backgroundColor: AppColors.rarityEpicPastel,
          textColor: AppColors.rarityEpicText,
          fontSize: 8,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        );
      case MissionRarity.legendary:
        return ViajaChip(
          label: 'Legendary',
          backgroundColor: AppColors.rarityLegendaryPastel,
          textColor: AppColors.rarityLegendaryText,
          fontSize: 8,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        );
    }
  }

  Widget _buildCompletedMissionsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.successGreenPastel,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.successGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jejak Kota Lama',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                Text(
                  'Selesai 28 Sep 2026 · +400 XP',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.successGreenText,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Lihat Semua →',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.brandBlue,
            ),
          ),
        ],
      ),
    );
  }
}
