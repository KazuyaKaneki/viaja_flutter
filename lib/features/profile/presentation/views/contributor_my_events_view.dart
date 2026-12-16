import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_manage_participants_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// `12 Okt 08.00` in the phone's local time.
String contributorDateText(DateTime? time) {
  if (time == null) return '-';
  final local = time.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${_monthNames[local.month - 1]} ${local.year} $hour.$minute';
}

/// The contributor's event proposals and published events.
class ContributorMyEventsView extends ConsumerStatefulWidget {
  const ContributorMyEventsView({super.key});

  @override
  ConsumerState<ContributorMyEventsView> createState() =>
      _ContributorMyEventsViewState();
}

class _ContributorMyEventsViewState
    extends ConsumerState<ContributorMyEventsView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ContributionStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openForm(BuildContext context, {ContributorEvent? event}) {
    AppNav.pushPage(
      context,
      AppRoutes.contributorEventForm,
      extra: event,
      builder: (_) => ContributorEventFormView(event: event),
    );
  }

  Future<void> _delete(
    BuildContext context,
    ContributorEvent event,
  ) async {
    final confirmed = await confirmContributorAction(
      context,
      title: 'Hapus event?',
      message: event.status == ContributionStatus.published
          ? '${event.title} belum dimulai. Penjelajah tidak akan melihatnya lagi.'
          : 'Usulan ${event.title} dihapus dan tidak ditinjau admin.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) return;
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .deleteEvent(event.id);
    if (!context.mounted) return;
    showContributorSnack(context, error ?? 'Event dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final allEvents = state.events;
    final q = _searchQuery.trim().toLowerCase();
    final events = allEvents
        .where((e) {
          if (_statusFilter != null && e.status != _statusFilter) return false;
          if (q.isNotEmpty) {
            final matches =
                e.title.toLowerCase().contains(q) ||
                (e.description ?? '').toLowerCase().contains(q);
            if (!matches) return false;
          }
          return true;
        })
        .toList(growable: false);

    Widget body;
    if (state.isLoading && allEvents.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.errorMessage != null && allEvents.isEmpty) {
      body = ContributorMessageView(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal memuat event',
        message: state.errorMessage!,
        actionLabel: 'Coba Lagi',
        onAction: () => ref.read(contributorViewModelProvider.notifier).load(),
      );
    } else if (allEvents.isEmpty) {
      body = const ContributorMessageView(
        icon: Icons.flag_outlined,
        title: 'Belum ada event',
        message:
            'Buat event berburu kode di beberapa destinasi yang berdekatan. '
            'Admin meninjau jadwal dan pos sebelum event terbit.',
      );
    } else {
      body = Column(
        children: [
          ResponsiveCenter(
            maxWidth: 1120,
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              12,
              ResponsiveLayout.horizontalPadding(context),
              4,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.poppins(fontSize: 13, color: context.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Cari judul atau deskripsi event…',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: context.textSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 19,
                      color: context.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: context.textSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    filled: true,
                    fillColor: context.cardBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry
                          in <(String, ContributionStatus?)>[
                            ('Semua', null),
                            ('Terbit', ContributionStatus.published),
                            ('Menunggu', ContributionStatus.pending),
                            ('Ditolak', ContributionStatus.rejected),
                          ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(entry.$1),
                            selected: _statusFilter == entry.$2,
                            onSelected: (_) =>
                                setState(() => _statusFilter = entry.$2),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: events.isEmpty
                ? const ContributorMessageView(
                    icon: Icons.search_off_rounded,
                    title: 'Event tidak ditemukan',
                    message: 'Coba ubah kata kunci pencarian atau filter status.',
                  )
                : RefreshIndicator(
        onRefresh: () => ref.read(contributorViewModelProvider.notifier).load(),
        child: ResponsiveCenter(
          maxWidth: 1120,
          child: ResponsiveLayout.isTabletOrDesktop(context)
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    ResponsiveLayout.horizontalPadding(context),
                    16,
                    ResponsiveLayout.horizontalPadding(context),
                    96,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = ResponsiveLayout.gridColumns(
                        context,
                        mobile: 1,
                        tablet: 2,
                        desktop: 3,
                      );
                      const spacing = 12.0;
                      final itemWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final event in events)
                            SizedBox(
                              width: itemWidth,
                              child: _EventCard(
                                event: event,
                                onEdit: event.status.isEditable
                                    ? () => _openForm(context, event: event)
                                    : null,
                                onParticipants:
                                    event.status == ContributionStatus.published
                                    ? () => AppNav.pushPage(
                                        context,
                                        AppRoutes.contributorEventParticipants,
                                        extra: event,
                                        builder: (_) =>
                                            ContributorManageParticipantsView(
                                              event: event,
                                            ),
                                      )
                                    : null,
                                onDelete:
                                    (event.status !=
                                            ContributionStatus.published ||
                                        !event.hasStarted)
                                    ? () => _delete(context, event)
                                    : null,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: events.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final canDelete =
                        event.status != ContributionStatus.published ||
                        !event.hasStarted;
                    return _EventCard(
                      event: event,
                      onEdit: event.status.isEditable
                          ? () => _openForm(context, event: event)
                          : null,
                      onParticipants:
                          event.status == ContributionStatus.published
                          ? () => AppNav.pushPage(
                              context,
                              AppRoutes.contributorEventParticipants,
                              extra: event,
                              builder: (_) =>
                                  ContributorManageParticipantsView(
                                    event: event,
                                  ),
                            )
                          : null,
                      onDelete: canDelete
                          ? () => _delete(context, event)
                          : null,
                    );
                  },
                ),
        ),
      ),
      ),
        ],
      );
    }

    return ContributorScaffold(
      title: 'Event Saya',
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('event-add-button'),
        onPressed: () => _openForm(context),
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Ajukan Event',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final ContributorEvent event;
  final VoidCallback? onEdit;
  final VoidCallback? onParticipants;
  final VoidCallback? onDelete;

  const _EventCard({
    required this.event,
    this.onEdit,
    this.onParticipants,
    this.onDelete,
  });

  String get _phase {
    if (event.status != ContributionStatus.published) return event.status.label;
    if (event.hasEnded) return 'Selesai';
    if (event.hasStarted) return 'Berlangsung';
    return 'Terjadwal';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('contributor-event-${event.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ContributorStatusChip(
                label: _phase,
                positive: event.status == ContributionStatus.published,
                negative: event.status == ContributionStatus.rejected,
              ),
            ],
          ),
          const SizedBox(height: 6),
          _Fact(
            icon: Icons.event_rounded,
            text:
                '${contributorDateText(event.startTime)} – '
                '${contributorDateText(event.endTime)}',
          ),
          _Fact(
            icon: Icons.place_outlined,
            text:
                '${event.posts.length} pos · sebaran '
                '${event.spreadKm.toStringAsFixed(1)} km',
          ),
          if (event.status == ContributionStatus.published)
            _Fact(
              icon: Icons.groups_outlined,
              text: '${event.participantsCount} penjelajah ikut',
            ),
          if (event.grandPrizeName != null)
            _Fact(
              icon: Icons.card_giftcard_rounded,
              text: event.grandPrizeName!,
            ),
          if (event.status == ContributionStatus.pending) ...[
            const SizedBox(height: 6),
            Text(
              'Menunggu peninjauan admin. Kamu akan mendapat notifikasi saat '
              'diputuskan.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: context.textSecondary,
              ),
            ),
          ],
          if (event.reviewNotes != null) ...[
            const SizedBox(height: 10),
            ContributorReviewNote(note: event.reviewNotes!),
          ],
          if (onEdit != null || onParticipants != null || onDelete != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onEdit != null)
                    OutlinedButton.icon(
                      key: ValueKey('event-edit-${event.id}'),
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: Text(
                        event.status == ContributionStatus.rejected
                            ? 'Perbaiki & Kirim Ulang'
                            : 'Ubah Usulan',
                      ),
                    ),
                  if (onParticipants != null)
                    OutlinedButton.icon(
                      key: ValueKey('event-participants-${event.id}'),
                      onPressed: onParticipants,
                      icon: const Icon(Icons.leaderboard_outlined, size: 16),
                      label: const Text('Peserta'),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      key: ValueKey('event-delete-${event.id}'),
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppColors.badgeRed,
                      ),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(color: AppColors.badgeRed),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Fact({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: context.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
