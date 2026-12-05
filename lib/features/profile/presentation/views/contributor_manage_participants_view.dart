import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

/// Who joined an event and how many codes each found. Read-only: people
/// join by redeeming a code on site, so there is nothing to approve.
class ContributorManageParticipantsView extends ConsumerStatefulWidget {
  final ContributorEvent event;

  const ContributorManageParticipantsView({super.key, required this.event});

  @override
  ConsumerState<ContributorManageParticipantsView> createState() =>
      _ContributorManageParticipantsViewState();
}

class _ContributorManageParticipantsViewState
    extends ConsumerState<ContributorManageParticipantsView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final participants = ref.watch(
      contributorEventParticipantsProvider(widget.event.id),
    );
    return ContributorScaffold(
      title: 'Peserta Event',
      body: participants.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ContributorMessageView(
          icon: Icons.cloud_off_rounded,
          title: 'Gagal memuat peserta',
          message: ContributorViewModel.messageOf(error),
          actionLabel: 'Coba Lagi',
          onAction: () => ref.invalidate(
            contributorEventParticipantsProvider(widget.event.id),
          ),
        ),
        data: (list) => _buildList(list),
      ),
    );
  }

  Widget _buildList(List<ContributorParticipant> all) {
    final query = _query.toLowerCase();
    final list = all
        .where(
          (p) =>
              query.isEmpty ||
              p.name.toLowerCase().contains(query) ||
              (p.username ?? '').toLowerCase().contains(query),
        )
        .toList();
    final finished = all.where((p) => p.hasAllKeys).length;
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(contributorEventParticipantsProvider(widget.event.id)),
      child: ResponsiveCenter(
        maxWidth: 960,
        child: ListView(
          padding: EdgeInsets.all(ResponsiveLayout.horizontalPadding(context)),
          children: [
          Text(
            widget.event.title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          Text(
            '${all.length} peserta · $finished menemukan semua kode',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('participant-search'),
            decoration: contributorInputDecoration('Cari nama atau username'),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 12),
          if (all.isEmpty)
            const ContributorMessageView(
              icon: Icons.groups_outlined,
              title: 'Belum ada peserta',
              message:
                  'Penjelajah tercatat di sini setelah menebus kode pertama '
                  'di salah satu pos.',
            )
          else if (list.isEmpty)
            const ContributorMessageView(
              icon: Icons.search_off_rounded,
              title: 'Tidak ditemukan',
              message: 'Coba nama lain.',
            )
          else if (ResponsiveLayout.isTabletOrDesktop(context))
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                final itemWidth = (constraints.maxWidth - spacing) / 2;
                return Wrap(
                  spacing: spacing,
                  runSpacing: 2,
                  children: [
                    for (final participant in list)
                      SizedBox(
                        width: itemWidth,
                        child: _ParticipantTile(participant),
                      ),
                  ],
                );
              },
            )
          else
            for (final participant in list) _ParticipantTile(participant),
        ],
      ),
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  final ContributorParticipant participant;

  const _ParticipantTile(this.participant);

  @override
  Widget build(BuildContext context) {
    final avatar = participant.avatarUrl;
    return Container(
      key: ValueKey('participant-${participant.userId}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          ClipOval(
            child: avatar != null
                ? Image.network(
                    avatar,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                    errorBuilder: (_, _, _) => Container(
                      width: 40,
                      height: 40,
                      color: AppColors.brandBluePastel,
                      alignment: Alignment.center,
                      child: Text(
                        participant.name.characters.first.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: 40,
                    height: 40,
                    color: AppColors.brandBluePastel,
                    alignment: Alignment.center,
                    child: Text(
                      participant.name.characters.first.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Kode terakhir ${contributorDateText(participant.lastClaimedAt)}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          ),
          ContributorStatusChip(
            label: '${participant.keysFound}/${participant.totalKeys} kode',
            positive: participant.hasAllKeys,
          ),
        ],
      ),
    );
  }
}
