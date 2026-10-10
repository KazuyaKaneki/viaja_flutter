import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_reviews_view.dart';
import 'package:viaja_app/features/search/presentation/views/write_review_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/destination_review_card.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';

class DestinationDetailView extends ConsumerWidget {
  final String destinationId;

  const DestinationDetailView({required this.destinationId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final destination = viewModel.destinationById(destinationId);
    if (destination == null) return const _DestinationNotFoundView();
    final state = ref.watch(searchViewModelProvider);
    final reviews = viewModel.reviewsFor(destinationId);
    final currentRating = viewModel.averageRatingFor(destinationId);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 64,
        leading: const SearchBackButton(),
        title: Text(
          'Detail Destinasi',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _HeroImage(destination: destination)),
          SliverToBoxAdapter(
            child: _DestinationOverview(
              destination: destination,
              rating: currentRating,
              reviewCount: destination.reviewCount +
                  reviews.where((review) => review.isCurrentUser).length,
              isFavorite: state.favorites.contains(destination.id),
              onFavoriteTap: () => viewModel.toggleFavorite(destination.id),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            sliver: SliverList.list(
              children: [
                _VisitInfo(destination: destination),
                const SizedBox(height: 14),
                _MissionCard(destination: destination),
                const SizedBox(height: 14),
                const _WeatherCard(),
                const SizedBox(height: 22),
                _SectionTitle(title: 'Tentang Destinasi'),
                const SizedBox(height: 8),
                Text(
                  destination.about,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextMedium,
                    fontSize: 12,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 22),
                const _SectionTitle(title: 'Fasilitas & Akses'),
                const SizedBox(height: 10),
                _FacilitiesGrid(facilities: destination.facilities),
                const SizedBox(height: 22),
                _ReviewPrompt(
                  destination: destination,
                  onWrite: () async {
                    viewModel.beginReview(destination.id);
                    await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (context) => WriteReviewView(
                          destinationId: destination.id,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SectionTitle(
                        title: 'Ulasan Penjelajah',
                        subtitle: '${reviews.length} ulasan',
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => DestinationReviewsView(
                            destinationId: destination.id,
                          ),
                        ),
                      ),
                      child: Text(
                        'Lihat Semua',
                        style: GoogleFonts.poppins(
                          color: AppColors.brandBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...reviews.take(2).map(
                  (review) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DestinationReviewCard(review: review),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final Destination destination;

  const _HeroImage({required this.destination});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 236,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            destination.imagePath,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
          Positioned(
            left: 18,
            bottom: 28,
            child: Wrap(
              spacing: 8,
              children: [
                _HeroTag(label: destination.category),
                _HeroTag(label: '${destination.distanceKm.toStringAsFixed(1)} km'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  final String label;

  const _HeroTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: AppColors.slateTextDark,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DestinationOverview extends StatelessWidget {
  final Destination destination;
  final double rating;
  final int reviewCount;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const _DestinationOverview({
    required this.destination,
    required this.rating,
    required this.reviewCount,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  destination.name,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextDark,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: onFavoriteTap,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border,
                  color: isFavorite
                      ? AppColors.socialPinkDark
                      : AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.rewardAmber, size: 18),
              const SizedBox(width: 3),
              Text(
                rating.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                  color: AppColors.slateTextDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '($reviewCount ulasan)',
                style: GoogleFonts.poppins(
                  color: AppColors.slateTextMuted,
                  fontSize: 10,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.brandBlue,
                size: 16,
              ),
              Expanded(
                child: Text(
                  destination.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextMuted,
                    fontSize: 10,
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

class _VisitInfo extends StatelessWidget {
  final Destination destination;

  const _VisitInfo({required this.destination});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InfoTile(
            icon: Icons.schedule_rounded,
            title: 'Jam buka',
            value: destination.openingHours,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _InfoTile(
            icon: Icons.confirmation_number_outlined,
            title: 'Tiket masuk',
            value: destination.ticketPrice,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brandBlue, size: 18),
          const SizedBox(height: 5),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: AppColors.slateTextMuted,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: AppColors.slateTextDark,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final Destination destination;

  const _MissionCard({required this.destination});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.brandBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: AppColors.cardWhite,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Misi aktif di sini',
                  style: GoogleFonts.poppins(
                    color: AppColors.cardWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Kunjungi dan kumpulkan XP',
                  style: GoogleFonts.poppins(
                    color: AppColors.cardWhite.withValues(alpha: 0.85),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+${destination.xpReward} XP',
            style: GoogleFonts.poppins(
              color: AppColors.rewardAmberPastel,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.infoCyanPastel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny_rounded, color: AppColors.rewardAmber, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Cuaca cerah, cocok untuk menjelajah',
              style: GoogleFonts.poppins(
                color: AppColors.slateTextMedium,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '27°',
            style: GoogleFonts.poppins(
              color: AppColors.infoCyanText,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: AppColors.slateTextDark,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: GoogleFonts.poppins(
              color: AppColors.slateTextMuted,
              fontSize: 10,
            ),
          ),
      ],
    );
  }
}

class _FacilitiesGrid extends StatelessWidget {
  final List<String> facilities;

  const _FacilitiesGrid({required this.facilities});

  static const _icons = [
    Icons.local_parking_outlined,
    Icons.wc_rounded,
    Icons.tour_outlined,
    Icons.chair_alt_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(facilities.length, (index) {
        return Container(
          width: (MediaQuery.sizeOf(context).width - 52) / 3,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: Column(
            children: [
              Icon(
                _icons[index % _icons.length],
                color: AppColors.brandBlue,
                size: 21,
              ),
              const SizedBox(height: 5),
              Text(
                facilities[index],
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColors.slateTextMedium,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ReviewPrompt extends StatelessWidget {
  final Destination destination;
  final VoidCallback onWrite;

  const _ReviewPrompt({required this.destination, required this.onWrite});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.brandBluePastel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.rate_review_outlined, color: AppColors.brandBlue, size: 27),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pernah ke ${destination.name}?',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Bagikan ulasanmu untuk penjelajah lain.',
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextMedium,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onWrite,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              foregroundColor: AppColors.cardWhite,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Tulis Ulasan',
              style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationNotFoundView extends StatelessWidget {
  const _DestinationNotFoundView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        leadingWidth: 64,
        leading: const SearchBackButton(),
      ),
      body: Center(
        child: Text(
          'Destinasi tidak ditemukan',
          style: GoogleFonts.poppins(color: AppColors.slateTextMedium),
        ),
      ),
    );
  }
}
