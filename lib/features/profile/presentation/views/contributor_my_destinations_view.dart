import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_detail_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

enum _DestinationFilter { all, active, pending, rejected }

/// The contributor's destinations and proposals, straight from the
/// server, with what an admin said about each one.
class ContributorMyDestinationsView extends ConsumerStatefulWidget {
  const ContributorMyDestinationsView({super.key});

  @override
  ConsumerState<ContributorMyDestinationsView> createState() =>
      _ContributorMyDestinationsViewState();
}

class _ContributorMyDestinationsViewState
    extends ConsumerState<ContributorMyDestinationsView> {
  _DestinationFilter _filter = _DestinationFilter.all;

  bool _matches(ContributorDestinationEntry entry) {
    switch (_filter) {
      case _DestinationFilter.all:
        return true;
      case _DestinationFilter.active:
        return entry.status == DestinationEntryStatus.active;
      case _DestinationFilter.pending:
        return entry.status.isPending;
      case _DestinationFilter.rejected:
        return entry.status == DestinationEntryStatus.rejected;
    }
  }

  void _openDetail(ContributorDestinationEntry entry) {
    AppNav.pushPage(
      context,
      AppRoutes.contributorDestination,
      extra: entry,
      builder: (_) => ContributorDestinationDetailView(initialEntry: entry),
    );
  }

  void _openForm({ContributorDestinationEntry? entry}) {
    AppNav.pushPage(
      context,
      AppRoutes.contributorDestinationForm,
      extra: entry,
      builder: (_) => ContributorDestinationFormView(entry: entry),
    );
  }

  Future<void> _proposeRemoval(ContributorDestinationEntry entry) async {
    final confirmed = await confirmContributorAction(
      context,
      title: 'Ajukan penghapusan?',
      message:
          '${entry.name} tetap tampil sampai admin menyetujui penghapusan. '
          'Ulasan dan riwayat kunjungan penjelajah ikut terhapus setelah disetujui.',
      confirmLabel: 'Ajukan Hapus',
    );
    if (!confirmed || !mounted) return;
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .proposeDestinationRemoval(entry.destinationId!);
    if (!mounted) return;
    showContributorSnack(
      context,
      error ?? 'Pengajuan penghapusan dikirim ke admin.',
    );
  }

  Future<void> _withdraw(ContributorDestinationEntry entry) async {
    final confirmed = await confirmContributorAction(
      context,
      title: 'Tarik pengajuan?',
      message: 'Pengajuan ${entry.name} dibatalkan dan tidak ditinjau admin.',
      confirmLabel: 'Tarik',
    );
    if (!confirmed || !mounted) return;
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .withdrawSubmission(entry.submissionId!);
    if (!mounted) return;
    showContributorSnack(context, error ?? 'Pengajuan ditarik.');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contributorViewModelProvider);
    final list = state.destinations;
    final entries = list.entries.where(_matches).toList();

    Widget body;
    if (state.isLoading && list.entries.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.errorMessage != null && list.entries.isEmpty) {
      body = ContributorMessageView(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal memuat destinasi',
        message: state.errorMessage!,
        actionLabel: 'Coba Lagi',
        onAction: () => ref.read(contributorViewModelProvider.notifier).load(),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => ref.read(contributorViewModelProvider.notifier).load(),
        child: ResponsiveCenter(
          maxWidth: 1120,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              16,
              ResponsiveLayout.horizontalPadding(context),
              96,
            ),
            children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (filter, label) in [
                  (_DestinationFilter.all, 'Semua (${list.entries.length})'),
                  (_DestinationFilter.active, 'Aktif (${list.activeCount})'),
                  (
                    _DestinationFilter.pending,
                    'Menunggu (${list.pendingCount})',
                  ),
                  (
                    _DestinationFilter.rejected,
                    'Ditolak (${list.rejectedCount})',
                  ),
                ])
                  ChoiceChip(
                    key: ValueKey('destination-filter-${filter.name}'),
                    label: Text(label),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                    labelStyle: GoogleFonts.poppins(fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              ContributorMessageView(
                icon: Icons.landscape_outlined,
                title: list.entries.isEmpty
                    ? 'Belum ada destinasi'
                    : 'Tidak ada di filter ini',
                message: list.entries.isEmpty
                    ? 'Ajukan destinasi pertamamu. Tim Viaja meninjau setiap '
                          'pengajuan sebelum tampil untuk penjelajah.'
                    : 'Pilih filter lain untuk melihat destinasimu.',
              )
            else if (ResponsiveLayout.isTabletOrDesktop(context))
              LayoutBuilder(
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
                      for (final entry in entries)
                        SizedBox(
                          width: itemWidth,
                          child: _DestinationCard(
                            entry: entry,
                            onTap: () => _openDetail(entry),
                            onEdit: entry.canEdit
                                ? () => _openForm(entry: entry)
                                : null,
                            onRemove: entry.status == DestinationEntryStatus.active
                                ? () => _proposeRemoval(entry)
                                : null,
                            onWithdraw:
                                entry.status.isPending &&
                                    entry.submissionId != null
                                ? () => _withdraw(entry)
                                : null,
                          ),
                        ),
                    ],
                  );
                },
              )
            else
              for (final entry in entries) ...[
                _DestinationCard(
                  entry: entry,
                  onTap: () => _openDetail(entry),
                  onEdit: entry.canEdit ? () => _openForm(entry: entry) : null,
                  onRemove: entry.status == DestinationEntryStatus.active
                      ? () => _proposeRemoval(entry)
                      : null,
                  onWithdraw:
                      entry.status.isPending && entry.submissionId != null
                      ? () => _withdraw(entry)
                      : null,
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
        ),
      );
    }

    return ContributorScaffold(
      title: 'Destinasi Saya',
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('destination-add-button'),
        onPressed: () => _openForm(),
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Ajukan Destinasi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  final ContributorDestinationEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final VoidCallback? onWithdraw;

  const _DestinationCard({
    required this.entry,
    this.onTap,
    this.onEdit,
    this.onRemove,
    this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    final cover = entry.coverImageUrl;
    final rating = entry.averageRating;
    return Material(
      key: ValueKey('contributor-destination-${entry.key}'),
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.slateBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 120,
            width: double.infinity,
            child: cover == null
                ? const ColoredBox(
                    color: AppColors.pageBackground,
                    child: Icon(
                      Icons.image_outlined,
                      size: 36,
                      color: AppColors.slateTextLight,
                    ),
                  )
                : Image(
                    image: destinationImageProvider(cover),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: AppColors.pageBackground),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        entry.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ContributorStatusChip.forDestination(entry.status),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                if (entry.destinationId != null) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      _Stat(
                        icon: Icons.star_rounded,
                        text: rating == null
                            ? 'Belum ada ulasan'
                            : '${rating.toStringAsFixed(1)} (${entry.reviewsCount})',
                      ),
                      _Stat(
                        icon: Icons.favorite_border_rounded,
                        text: '${entry.favoritesCount} favorit',
                      ),
                      _Stat(
                        icon: Icons.location_on_outlined,
                        text: '${entry.visitsCount} kunjungan',
                      ),
                    ],
                  ),
                ],
                if (entry.status.isPending) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Menunggu peninjauan admin. Kamu akan mendapat notifikasi '
                    'saat diputuskan.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
                if (entry.reviewNotes != null) ...[
                  const SizedBox(height: 10),
                  ContributorReviewNote(note: entry.reviewNotes!),
                ],
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (onTap != null)
                        OutlinedButton.icon(
                          key: ValueKey('destination-detail-${entry.key}'),
                          onPressed: onTap,
                          icon: const Icon(Icons.visibility_outlined, size: 16),
                          label: const Text('Lihat Detail'),
                        ),
                      if (onEdit != null)
                        OutlinedButton.icon(
                          key: ValueKey('destination-edit-${entry.key}'),
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: Text(
                            entry.status == DestinationEntryStatus.rejected
                                ? 'Perbaiki & Kirim Ulang'
                                : (entry.isEditingPendingSubmission
                                      ? 'Edit Pengajuan'
                                      : 'Ajukan Perubahan'),
                          ),
                        ),
                      if (onWithdraw != null)
                        OutlinedButton.icon(
                          key: ValueKey('destination-withdraw-${entry.key}'),
                          onPressed: onWithdraw,
                          icon: const Icon(Icons.undo_rounded, size: 16),
                          label: const Text('Tarik Pengajuan'),
                        ),
                      if (onRemove != null)
                        TextButton.icon(
                          key: ValueKey('destination-remove-${entry.key}'),
                          onPressed: onRemove,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: AppColors.badgeRed,
                          ),
                          label: const Text(
                            'Ajukan Hapus',
                            style: TextStyle(color: AppColors.badgeRed),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Stat({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.slateTextMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.slateTextMedium,
          ),
        ),
      ],
    );
  }
}
