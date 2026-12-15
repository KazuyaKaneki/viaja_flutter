import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_ketentuan_dialog.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Confirmation before joining the running event. Claiming keys needs it, and
/// there is no way to leave afterwards, so the rules are shown first.
class EventJoinDialog extends ConsumerStatefulWidget {
  const EventJoinDialog({super.key});

  /// Whether joining went through.
  static Future<bool> show(BuildContext context) async {
    final joined = await showViajaDialog<bool>(
      context: context,
      barrierColor: AppColors.eventModalOverlay,
      builder: (_) => const EventJoinDialog(),
    );
    return joined ?? false;
  }

  @override
  ConsumerState<EventJoinDialog> createState() => _EventJoinDialogState();
}

class _EventJoinDialogState extends ConsumerState<EventJoinDialog> {
  bool _joining = false;
  String? _error;

  Future<void> _join() async {
    setState(() {
      _joining = true;
      _error = null;
    });
    final error = await ref.read(eventViewModelProvider.notifier).joinEvent();
    if (!mounted) return;
    if (error == null) {
      AppNav.pop(context, true);
      return;
    }
    setState(() {
      _joining = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventViewModelProvider);
    final babak = state.activeBabak;
    final prize = babak.grandPrize.title;

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.eventSurfaceDark,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.eventCardBorder, width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ikuti Event?',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  babak.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextLight,
                  ),
                ),
                const SizedBox(height: 14),
                _InfoRow(
                  icon: Icons.access_time_filled_rounded,
                  label: 'Sisa waktu',
                  value: state.remainingTimeFormatted,
                ),
                _InfoRow(
                  icon: Icons.place_rounded,
                  label: 'Jumlah pos',
                  value:
                      '${state.locations.isNotEmpty ? state.locations.length : state.totalDestinations} pos',
                ),
                _InfoRow(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Hadiah utama',
                  value: prize,
                ),
                _InfoRow(
                  icon: Icons.groups_rounded,
                  label: 'Peserta',
                  value: '${babak.totalParticipants} penjelajah',
                ),
                const SizedBox(height: 12),
                Text(
                  'Aturan singkat',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(height: 6),
                const _Rule(
                  'Kumpulkan kunci dengan memindai kode di tiap pos, langsung di lokasinya. Banyak peserta bisa mengklaim pos yang sama.',
                ),
                const _Rule(
                  'Pemenang diurutkan dari poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir.',
                ),
                const _Rule(
                  'Hanya peserta yang bisa mengklaim kode dan masuk klasemen. Setelah ikut, kamu tidak bisa keluar dari event.',
                ),
                TextButton(
                  onPressed: _joining
                      ? null
                      : () => EventKetentuanDialog.show(
                          context,
                          terms: babak.terms,
                          eventTitle: babak.title,
                        ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Baca ketentuan lengkap',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.infoCyan,
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _error!,
                    key: const Key('event-join-error'),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.errorRedPastel,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _joining
                            ? null
                            : () => AppNav.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.cardWhite,
                          side: BorderSide(
                            color: AppColors.cardWhite.withValues(alpha: 0.3),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        key: const Key('event-join-confirm'),
                        onPressed: _joining ? null : _join,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.infoCyan,
                          foregroundColor: AppColors.cardWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _joining
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cardWhite,
                                ),
                              )
                            : Text(
                                'Ya, ikuti',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.rewardAmber),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextLight,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  final String text;

  const _Rule(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, right: 8),
            child: Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.infoCyan,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.slateTextLight,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Call before opening a scan screen: a player who has not joined is sent to
/// the join dialog instead. Returns whether scanning may go on.
Future<bool> ensureEventJoined(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  if (container.read(eventViewModelProvider).joinStatus !=
      EventJoinStatus.canJoin) {
    return true;
  }
  final joined = await EventJoinDialog.show(context);
  return joined == true;
}
