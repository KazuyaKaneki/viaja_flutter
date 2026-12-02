import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_card.dart';

class StreakShieldCard extends StatelessWidget {
  final StreakState state;
  final VoidCallback onShowInfo;

  const StreakShieldCard({
    super.key,
    required this.state,
    required this.onShowInfo,
  });

  @override
  Widget build(BuildContext context) {
    return StreakCard(
      key: const ValueKey('streak-shield-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  size: 18,
                  color: AppColors.streakPrimaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pelindung Streak',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              Text(
                '${state.shieldsOwned}/${state.shieldCapacity} tersimpan',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Menjaga api tetap menyala saat kamu absen satu hari.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.4,
              color: AppColors.streakBodyText,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < state.shieldCapacity; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: StreakShieldSlot(
                    key: ValueKey('streak-shield-slot-$i'),
                    isFilled: i < state.shieldsOwned,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          _NextShieldProgress(state: state),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ProtectionStatus(isProtected: state.isProtected),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const ValueKey('streak-shield-info'),
                onPressed: onShowInfo,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.streakPrimaryBlue,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(
                  'Cara kerja',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

class StreakShieldSlot extends StatelessWidget {
  final bool isFilled;
  final double height;

  const StreakShieldSlot({super.key, required this.isFilled, this.height = 64});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isFilled ? 'Pelindung tersedia' : 'Slot pelindung kosong',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: isFilled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandBlueLight,
                    AppColors.streakPrimaryBlue,
                  ],
                )
              : null,
          color: isFilled ? null : AppColors.pageBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isFilled
                ? AppColors.streakPrimaryBlue
                : AppColors.slateBorder,
            width: isFilled ? 1 : 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              isFilled ? Icons.shield_rounded : Icons.shield_outlined,
              size: height * 0.55,
              color: isFilled
                  ? AppColors.cardWhite
                  : AppColors.slateTextLight.withValues(alpha: 0.6),
            ),
            if (isFilled)
              Icon(
                Icons.local_fire_department_rounded,
                size: height * 0.26,
                color: AppColors.streakOrange,
              ),
          ],
        ),
      ),
    );
  }
}

class _NextShieldProgress extends StatelessWidget {
  final StreakState state;

  const _NextShieldProgress({required this.state});

  @override
  Widget build(BuildContext context) {
    final full = state.isShieldFull;
    final label = full
        ? 'Slot penuh. Pakai dulu agar bisa mengisi lagi.'
        : '${state.daysToNextShield} hari beruntun lagi untuk pelindung berikutnya';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            key: const ValueKey('streak-shield-progress'),
            value: full ? 1 : state.shieldProgress,
            minHeight: 8,
            backgroundColor: AppColors.slateDivider,
            valueColor: const AlwaysStoppedAnimation(
              AppColors.streakPrimaryBlue,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: AppColors.slateTextMuted,
          ),
        ),
      ],
    );
  }
}

class _ProtectionStatus extends StatelessWidget {
  final bool isProtected;

  const _ProtectionStatus({required this.isProtected});

  @override
  Widget build(BuildContext context) {
    final background = isProtected
        ? AppColors.successGreenPastel
        : AppColors.streakOrangePastel;
    final foreground = isProtected
        ? AppColors.successGreenText
        : AppColors.streakOrangeText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            isProtected ? Icons.verified_user_rounded : Icons.gpp_maybe_rounded,
            size: 15,
            color: foreground,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isProtected
                  ? 'Streak-mu terlindungi besok'
                  : 'Belum ada pelindung tersimpan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showStreakShieldInfo(BuildContext context, StreakState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) => _StreakShieldInfoSheet(state: state),
  );
}

class _StreakShieldInfoSheet extends StatelessWidget {
  final StreakState state;

  const _StreakShieldInfoSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final steps = [
      (
        Icons.local_fire_department_rounded,
        'Kumpulkan',
        state.data.shieldEarnEveryDays > 0
            ? 'Dapatkan 1 pelindung setiap ${state.data.shieldEarnEveryDays} hari streak beruntun, maksimal ${state.shieldCapacity} tersimpan.'
            : 'Kumpulkan pelindung dari pencapaian streak beruntun, maksimal ${state.shieldCapacity} tersimpan.',
      ),
      (
        Icons.shield_rounded,
        'Terpakai otomatis',
        'Jika kamu melewatkan satu hari, 1 pelindung terpakai dan api tetap menyala.',
      ),
      (
        Icons.restart_alt_rounded,
        'Saat habis',
        'Tanpa pelindung, streak kembali ke 0 ketika kamu absen.',
      ),
    ];
    return ClippedSheetSurface(
      key: const ValueKey('streak-shield-sheet'),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + bottom),
      color: AppColors.cardWhite,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.slateBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < state.shieldCapacity; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  child: StreakShieldSlot(
                    isFilled: i < state.shieldsOwned,
                    height: 48,
                  ),
                ),
              ],
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pelindung Streak',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    Text(
                      '${state.shieldsOwned} tersimpan · ${state.shieldsUsed} digunakan',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      step.$1,
                      size: 18,
                      color: AppColors.streakPrimaryBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.$2,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        Text(
                          step.$3,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.4,
                            color: AppColors.streakBodyText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              key: const ValueKey('streak-shield-sheet-close'),
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.streakPrimaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Mengerti',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
