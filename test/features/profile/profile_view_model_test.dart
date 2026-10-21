import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

void main() {
  group('ProfileViewModel Tests', () {
    test('updates filter and layout modes correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final viewModel = container.read(profileViewModelProvider.notifier);

      viewModel.setGalleryLayoutMode(GalleryLayoutMode.masonry);
      expect(
        container.read(profileViewModelProvider).galleryLayoutMode,
        GalleryLayoutMode.masonry,
      );

      viewModel.setSelectedBadgeCategory(BadgeCategory.unesco);
      expect(
        container.read(profileViewModelProvider).selectedBadgeCategory,
        BadgeCategory.unesco,
      );

      viewModel.setFollowTab(FollowTab.followers);
      expect(
        container.read(profileViewModelProvider).activeFollowTab,
        FollowTab.followers,
      );

      viewModel.setSearchQuery('Bayu');
      expect(container.read(profileViewModelProvider).searchQuery, 'Bayu');
    });
  });
}
