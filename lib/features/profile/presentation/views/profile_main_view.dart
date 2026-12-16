import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';
import 'package:viaja_app/features/profile/presentation/view_models/admin_curation_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_style_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/admin_panel_section.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_curation_queue_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_explorer_id_card.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_travel_odometer.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/change_password_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/gallery_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_selection_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_info_sheets.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_application_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_destinations_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_missions_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_content_management_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_upload_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_account_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_badges_showcase.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_feed_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_gallery_preview.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_header_widget.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_stats_card.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ProfileMainView extends ConsumerWidget {
  final bool enableInteractiveDetails;
  final bool? isContributor;
  final bool? isAdmin;

  const ProfileMainView({
    super.key,
    this.enableInteractiveDetails = true,
    this.isContributor,
    this.isAdmin,
  });

  /// Visits carry only the place name, so the detail is found by it.
  void _openVisited(
    BuildContext context,
    WidgetRef ref,
    VisitedDestinationItem visit,
  ) {
    final name = visit.name.trim().toLowerCase();
    final id = ref
        .read(searchRepositoryProvider)
        .getDestinations()
        .where((d) => d.name.trim().toLowerCase() == name)
        .map((d) => d.id)
        .firstOrNull;
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Detail destinasi ini belum tersedia.')),
      );
      return;
    }
    AppNav.push(
      context,
      AppRoutes.destination(id),
      builder: (_) => DestinationDetailView(destinationId: id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final session = ref.watch(sessionProvider).value;
    final isUserAdmin =
        isAdmin ??
        canAccessAdminMenu(
          session: session,
          profileIsAdmin: state.userProfile.isAdmin,
          profileId: state.userProfile.id,
        );
    // Every role shares this layout; admins get the curation + creator admin
    // panel, while contributors get creator shortcuts and content management.
    final isUserContributor =
        isUserAdmin ||
        (isContributor ??
            canAccessContributorMenu(
              session: session,
              profileIsContributor: state.userProfile.isContributor,
              profileId: state.userProfile.id,
            ));
    final viewModel = ref.read(profileViewModelProvider.notifier);
    final isExplorer = ref.watch(profileStyleProvider) == ProfileStyle.explorer;
    final onLevelTap = enableInteractiveDetails
        ? () => ProfileLevelDetailSheet.show(context, state.userProfile)
        : null;
    final onDestinationsTap = enableInteractiveDetails
        ? () async {
            final picked = await DestinationsSummarySheet.show(
              context,
              state.destinations,
            );
            if (picked == null || !context.mounted) return;
            _openVisited(context, ref, picked);
          }
        : null;
    void onFollowersTap() {
      viewModel.setFollowTab(FollowTab.followers);
      AppNav.push(
        context,
        AppRoutes.followers,
        builder: (context) => const FollowersView(),
      );
    }

    void onPhotosTap() {
      AppNav.pushPage(
        context,
        AppRoutes.profileGallery,
        builder: (context) => const GalleryView(),
      );
    }

    final distanceText = state.userProfile.distanceKm
        .toStringAsFixed(1)
        .replaceAll('.', ',');
    final onDistanceTap = enableInteractiveDetails
        ? () => _showInfoSheet(
            context,
            title: 'Akumulasi Jarak Penjelajahan',
            emoji: '🚶‍♂️',
            badge: '$distanceText km',
            badgeColor: AppColors.infoCyanDark,
            description:
                'Total $distanceText km tercatat secara otomatis melalui sinkronisasi GPS dan verifikasi titik check-in.',
          )
        : null;

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        // Sebagai tab tidak ada tombol; kalau dibuka dari halaman lain, ada.
        leading: (ModalRoute.of(context)?.canPop ?? false)
            ? const Center(child: ProfileBackButton())
            : null,
        title: Text(
          'Profil',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.share_rounded,
              color: AppColors.cardWhite,
              size: 22,
            ),
            tooltip: 'Bagikan Profil',
            onPressed: () {
              ProfileShareSheet.show(context, state.userProfile);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide =
                constraints.maxWidth >= ResponsiveLayout.twoPaneBreakpoint;
            final hPadding = ResponsiveLayout.horizontalPaddingFor(
              constraints.maxWidth,
            );
            final headerWidget = isExplorer
                ? ProfileExplorerIdCard.fromProfile(
                    state.userProfile,
                    onLevelTap: onLevelTap,
                  )
                : ProfileHeaderWidget(
                    profile: state.userProfile,
                    onLevelTap: onLevelTap,
                    onRankTap: enableInteractiveDetails
                        ? () => RankInfoSheet.show(context, state.userProfile)
                        : null,
                  );

            final statsWidget = isExplorer
                ? ProfileTravelOdometer.fromProfile(
                    state.userProfile,
                    onDistanceTap: onDistanceTap,
                    onDestinationsTap: onDestinationsTap,
                    onFollowersTap: onFollowersTap,
                    onPhotosTap: onPhotosTap,
                  )
                : ProfileStatsCard(
                    profile: state.userProfile,
                    onDestinationsTap: onDestinationsTap,
                    onFollowersTap: onFollowersTap,
                    onDistanceTap: onDistanceTap,
                    onPhotosTap: onPhotosTap,
                    onExpeditionTap: enableInteractiveDetails
                        ? () {
                            _showInfoSheet(
                              context,
                              title: 'Ekspedisi Aktif',
                              emoji: '🌋',
                              badge: state.userProfile.activeExpeditionName,
                              badgeColor: AppColors.statMintIcon,
                              description:
                                  'Ekspedisi "${state.userProfile.activeExpeditionName}" sedang berjalan dengan progres +${state.userProfile.activeExpeditionKm} km. Selesaikan misi destinasi untuk klaim lencana ekspedisi.',
                            );
                          }
                        : null,
                  );

            final badgesWidget = ProfileBadgesShowcase(
              badges: state.featuredBadges,
              onViewAllTap: () {
                AppNav.push(
                  context,
                  AppRoutes.badges,
                  builder: (context) => const BadgesListView(),
                );
              },
              onBadgeTap: (badge) {
                BadgeDetailSheet.show(context, badge);
              },
              onAddTap: () {
                BadgeSelectionSheet.show(
                  context,
                  allBadges: viewModel.selectableFeaturedBadges(),
                  currentSelectedIds: state.selectedBadgeIds,
                  onSave: (newIds) async {
                    final saved = await viewModel.saveFeaturedBadges(newIds);
                    if (saved || !context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          viewModel.errorMessage ??
                              'Gagal menyimpan lencana terpilih',
                        ),
                      ),
                    );
                  },
                );
              },
            );

            final galleryWidget = ProfileGalleryPreview(
              photos: state.photos,
              categories: ref.watch(categoryNamesProvider),
              selectedFilters: state.selectedPhotoFilters,
              onFiltersChanged: viewModel.setSelectedPhotoFilters,
              onViewAllTap: () {
                AppNav.pushPage(
                  context,
                  AppRoutes.profileGallery,
                  builder: (context) => const GalleryView(),
                );
              },
              onUploadTap: () {
                PhotoUploadSheet.showForProfile(context, viewModel);
              },
              onPhotoTap: (photo) {
                PhotoDetailSheet.show(
                  context,
                  photo: photo,
                  onLikeToggle: () {
                    viewModel.togglePhotoLike(photo.id);
                  },
                  onDelete: () => viewModel.deletePhoto(photo.id),
                );
              },
            );

            final accountWidget = ProfileAccountSection(
              onEditProfileTap: () {
                AppNav.pushPage(
                  context,
                  AppRoutes.profileEdit,
                  builder: (context) => const ProfileEditView(),
                );
              },
              onContributorApplicationTap: isUserContributor
                  ? null
                  : () {
                      AppNav.pushPage(
                        context,
                        AppRoutes.withQuery(AppRoutes.contributorApplication, {
                          'name': state.userProfile.name,
                          'location': state.userProfile.domicile,
                        }),
                        builder: (context) => ContributorApplicationView(
                          initialName: state.userProfile.name,
                          initialLocation: state.userProfile.domicile,
                        ),
                      );
                    },
              onChangePasswordTap: () {
                AppNav.push(
                  context,
                  AppRoutes.changePassword,
                  builder: (context) => const ChangePasswordView(),
                );
              },
              onReportIssueTap: () {
                AppNav.push(
                  context,
                  AppRoutes.laporanMasalah,
                  builder: (context) => const LaporanMasalahView(),
                );
              },
              onDeleteAccountTap: () async {
                final deleted = await ProfileDialogs.showDeleteAccount(
                  context: context,
                  onConfirm: (password) =>
                      viewModel.deleteAccount(password: password),
                );
                if (deleted != true || !context.mounted) return;
                AppNav.go(
                  context,
                  AppRoutes.welcome,
                  builder: (_) => const WelcomeView(),
                );
              },
              onLogoutTap: () async {
                final confirmed = await ProfileDialogs.showConfirmLogout(
                  context: context,
                );
                if (confirmed != true || !context.mounted) return;
                await viewModel.logout();
                if (!context.mounted) return;
                AppNav.go(
                  context,
                  AppRoutes.welcome,
                  builder: (_) => const WelcomeView(),
                );
              },
            );

            return Column(
              children: [
                if (isWide)
                  ResponsiveCenter(maxWidth: 1120, child: headerWidget)
                else
                  headerWidget,
                const SizedBox(height: 16),
                ResponsiveCenter(
                  maxWidth: 1120,
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? hPadding : 20,
                  ),
                  child: isWide
                      ? Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      statsWidget,
                                      const SizedBox(height: 16),
                                      badgesWidget,
                                      const SizedBox(height: 16),
                                      galleryWidget,
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    children: [
                                      if (isUserContributor) ...[
                                        ..._contributorTools(
                                          context,
                                          ref,
                                          isAdmin: isUserAdmin,
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                      const ProfileFeedSection(),
                                      const SizedBox(height: 16),
                                      accountWidget,
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 100),
                          ],
                        )
                      : Column(
                          children: [
                            statsWidget,
                            const SizedBox(height: 16),
                            badgesWidget,
                            const SizedBox(height: 16),
                            galleryWidget,
                            if (isUserContributor) ...[
                              const SizedBox(height: 16),
                              ..._contributorTools(
                                context,
                                ref,
                                isAdmin: isUserAdmin,
                              ),
                            ],
                            const SizedBox(height: 16),
                            const ProfileFeedSection(),
                            const SizedBox(height: 16),
                            accountWidget,
                            const SizedBox(height: 100),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Creator or Admin shortcuts and the counts of own / queued content.
  List<Widget> _contributorTools(
    BuildContext context,
    WidgetRef ref, {
    required bool isAdmin,
  }) {
    final contributorState = ref.watch(contributorViewModelProvider);
    void open(String location, WidgetBuilder builder, {Object? extra}) =>
        AppNav.pushPage(context, location, extra: extra, builder: builder);
    if (isAdmin) {
      final adminState = ref.watch(adminCurationViewModelProvider);
      return [
        AdminPanelSection(
          pendingDestinationsCount: adminState.pendingDestinationsCount,
          pendingEventsCount: adminState.pendingEventsCount,
          pendingMissionsCount: adminState.pendingMissionsCount,
          onAddDestination: () => open(AppRoutes.contributorDestinationForm, (_) => const ContributorDestinationFormView()),
          onCreateEvent: () => open(AppRoutes.contributorEventForm, (_) => const ContributorEventFormView()),
          onCreateMission: () => open(AppRoutes.contributorMissionForm, (_) => const ContributorAddMissionView()),
          onOpenDestinationQueue: () =>
              open(
                AppRoutes.withQuery(AppRoutes.adminCuration, {'tab': '0'}),
                (_) => const AdminCurationQueueView(initialTab: 0),
              ),
          onOpenEventQueue: () =>
              open(
                AppRoutes.withQuery(AppRoutes.adminCuration, {'tab': '1'}),
                (_) => const AdminCurationQueueView(initialTab: 1),
              ),
          onOpenMissionQueue: () =>
              open(
                AppRoutes.withQuery(AppRoutes.adminCuration, {'tab': '2'}),
                (_) => const AdminCurationQueueView(initialTab: 2),
              ),
        ),
        const SizedBox(height: 16),
        ContributorContentManagementSection(
          activeDestinationsCount: contributorState.destinations.activeCount,
          activeEventsCount: contributorState.publishedEventsCount,
          activeMissionsCount: contributorState.publishedMissionsCount,
          onDestinationsTap: () => open(AppRoutes.contributorDestinations, (_) => const ContributorMyDestinationsView()),
          onEventsTap: () => open(AppRoutes.contributorEvents, (_) => const ContributorMyEventsView()),
          onMissionsTap: () => open(AppRoutes.contributorMissions, (_) => const ContributorMyMissionsView()),
        ),
      ];
    }
    return [
      ContributorCreatorSection(
        onAddDestination: () => open(AppRoutes.contributorDestinationForm, (_) => const ContributorDestinationFormView()),
        onCreateEvent: () => open(AppRoutes.contributorEventForm, (_) => const ContributorEventFormView()),
        onCreateMission: () => open(AppRoutes.contributorMissionForm, (_) => const ContributorAddMissionView()),
      ),
      const SizedBox(height: 16),
      ContributorContentManagementSection(
        activeDestinationsCount: contributorState.destinations.activeCount,
        activeEventsCount: contributorState.publishedEventsCount,
        activeMissionsCount: contributorState.publishedMissionsCount,
        onDestinationsTap: () => open(AppRoutes.contributorDestinations, (_) => const ContributorMyDestinationsView()),
        onEventsTap: () => open(AppRoutes.contributorEvents, (_) => const ContributorMyEventsView()),
        onMissionsTap: () => open(AppRoutes.contributorMissions, (_) => const ContributorMyMissionsView()),
      ),
    ];
  }

  void _showInfoSheet(
    BuildContext context, {
    required String title,
    required String emoji,
    required String badge,
    required Color badgeColor,
    required String description,
  }) {
    showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: badgeColor.withValues(alpha: 0.15),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => AppNav.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Tutup',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
