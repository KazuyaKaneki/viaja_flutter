import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';

/// Shown when there is no running event (release builds have no demo event).
class EventEmptyView extends ConsumerWidget {
  const EventEmptyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      eventViewModelProvider.select((state) => state.isLoading),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Event')),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 560,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.event_busy_rounded,
                  size: 56,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum ada event yang berjalan',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Event berikutnya akan muncul di Home dan Hub Misi.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => ref
                            .read(eventViewModelProvider.notifier)
                            .refreshFromServer(),
                  icon: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(isLoading ? 'Memuat...' : 'Muat Ulang'),
                ),
              ],
            ),
        ),
      ),
    );
  }
}
