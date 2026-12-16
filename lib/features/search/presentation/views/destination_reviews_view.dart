import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/rating_stars.dart';
import 'package:viaja_app/core/widgets/infinite_scroll_listener.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/write_review_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/destination_review_card.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';

class DestinationReviewsView extends ConsumerStatefulWidget {
  final String destinationId;

  const DestinationReviewsView({required this.destinationId, super.key});

  @override
  ConsumerState<DestinationReviewsView> createState() =>
      _DestinationReviewsViewState();
}

class _DestinationReviewsViewState
    extends ConsumerState<DestinationReviewsView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(searchViewModelProvider.notifier)
          .loadReviews(widget.destinationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinationId = widget.destinationId;
    ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final destination = viewModel.destinationById(destinationId);
    if (destination == null) return const _ReviewsNotFoundView();
    final reviews = viewModel.reviewsFor(destinationId);
    final rating = viewModel.averageRatingFor(destinationId);
    final total = viewModel.reviewCountFor(destinationId);
    final fromServer = viewModel.hasServerReviews(destinationId);
    final distribution = List.generate(5, (index) {
      final star = 5 - index;
      final matching = reviews
          .where((review) => review.rating.round() == star)
          .length;
      if (fromServer) {
        return reviews.isEmpty ? 0.0 : matching / reviews.length;
      }
      if (total <= 0) return 0.0;
      return (matching +
              (star == destination.rating.round()
                  ? total - reviews.length
                  : 0)) /
          total;
    });

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 64,
        leading: const SearchBackButton(),
        title: Text(
          'Ulasan Destinasi',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ResponsiveCenter(
        maxWidth: 900,
        child: RefreshIndicator(
          onRefresh: () async {
            await viewModel.loadReviews(destinationId);
          },
          child: InfiniteScrollListener(
            hasMore: viewModel.hasMoreReviews(destinationId),
            isLoading: viewModel.isLoadingMoreReviews(destinationId),
            onLoadMore: () => viewModel.loadMoreReviews(destinationId),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  sliver: SliverToBoxAdapter(
                    child: _RatingSummary(
                      rating: rating,
                      total: total,
                      distribution: distribution,
                    ),
                  ),
                ),
                if (reviews.isEmpty && total == 0)
                  SliverToBoxAdapter(
                    child: _EmptyReviews(
                      onWrite: () {
                        viewModel.beginReview(destinationId);
                        AppNav.pushPage<bool>(
                          context,
                          AppRoutes.withQuery(AppRoutes.writeReview, {
                            'destinationId': destinationId,
                          }),
                          builder: (_) =>
                              WriteReviewView(destinationId: destinationId),
                        );
                      },
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                  sliver: SliverList.separated(
                    itemCount: reviews.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return DestinationReviewCard(
                        review: review,
                        onDelete: review.isCurrentUser
                            ? () async {
                                final ok = await viewModel.deleteMyReview(
                                  destinationId,
                                  reviewId: review.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? 'Ulasan berhasil dihapus.'
                                          : 'Gagal menghapus ulasan.',
                                    ),
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                  ),
                ),
                if (viewModel.isLoadingMoreReviews(destinationId))
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyReviews extends StatelessWidget {
  final VoidCallback onWrite;

  const _EmptyReviews({required this.onWrite});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 20),
      child: Column(
        children: [
          ViajaLottie(
            asset: ViajaLottieAssets.emptySearch,
            width: 96,
            height: 96,
            fallback: Icon(
              Icons.rate_review_outlined,
              size: 34,
              color: context.brandColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada ulasan untuk destinasi ini.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onWrite,
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: Text(
              'Tulis Ulasan',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              foregroundColor: AppColors.cardWhite,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  final double rating;
  final int total;
  final List<double> distribution;

  const _RatingSummary({
    required this.rating,
    required this.total,
    required this.distribution,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Column(
              children: [
                Text(
                  rating.toStringAsFixed(1),
                  style: GoogleFonts.poppins(
                    color: context.textPrimary,
                    fontSize: 31,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                RatingStars(rating: rating, size: 13),
                const SizedBox(height: 5),
                Text(
                  '$total ulasan',
                  style: GoogleFonts.poppins(
                    color: context.textMuted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final star = 5 - index;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        child: Text(
                          '$star',
                          style: GoogleFonts.poppins(
                            color: context.textMuted,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.rewardAmber,
                        size: 12,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: distribution[index].clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: context.dividerColor,
                            color: AppColors.rewardAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsNotFoundView extends StatelessWidget {
  const _ReviewsNotFoundView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        leadingWidth: 64,
        leading: const SearchBackButton(),
      ),
      body: Center(
        child: Text(
          'Destinasi tidak ditemukan',
          style: GoogleFonts.poppins(color: context.textSecondary),
        ),
      ),
    );
  }
}
