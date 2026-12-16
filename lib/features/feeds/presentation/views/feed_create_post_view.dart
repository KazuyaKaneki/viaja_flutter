import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_history.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_badge_providers.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_location_resolver.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_post_xp_provider.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_badge_attachment_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/mention_text.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart'
    as history_models;
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class FeedCreatePostView extends ConsumerStatefulWidget {
  final String? initialDestinationName;
  final String? initialLocation;
  final String? initialSpot;
  final String? initialImagePath;
  final String? initialCaption;
  final String? initialMissionName;
  final int? initialXp;
  final FeedBadgeAttachment? initialBadge;
  final bool awardPostXp;

  /// Server mission this post shares; the server gives the share XP once.
  final int? missionServerId;

  const FeedCreatePostView({
    super.key,
    this.initialDestinationName,
    this.initialLocation,
    this.initialSpot,
    this.initialImagePath,
    this.initialCaption,
    this.initialMissionName,
    this.initialXp,
    this.initialBadge,
    this.awardPostXp = true,
    this.missionServerId,
  });

  @override
  ConsumerState<FeedCreatePostView> createState() => _FeedCreatePostViewState();
}

class _FeedCreatePostViewState extends ConsumerState<FeedCreatePostView> {
  late final TextEditingController _captionController;
  late bool _hasSelectedMission;
  late bool _isMissionBonusEnabled;
  late String _selectedAudience;
  late String _selectedLocation;
  late String _selectedSpot;
  late String _destinationName;
  late String _missionTitle;
  late String _missionDestinationName;
  late int _missionXp;
  int? _selectedMissionServerId;
  String? _selectedDestinationId;
  late final List<String> _photos;
  late List<String> _suggestedHashtags;
  final Set<String> _selectedHashtags = {};
  FeedBadgeAttachment? _selectedBadge;
  int _activePhotoIndex = 0;
  int _rotationTurns = 0;
  bool _userEditedLocation = false;
  ProviderSubscription<ResolvedFeedLocation>? _locationSubscription;

  @override
  void initState() {
    super.initState();
    _captionController = MentionTextEditingController(
      text: widget.initialCaption ?? '',
    );
    _selectedAudience = 'Publik';
    final badgeLocation = widget.initialBadge?.location.trim() ?? '';
    final hasExplicitLocation =
        (widget.initialLocation != null &&
            widget.initialLocation!.trim().isNotEmpty) ||
        (widget.initialDestinationName != null &&
            widget.initialDestinationName!.trim().isNotEmpty) ||
        badgeLocation.isNotEmpty;

    final resolved = hasExplicitLocation
        ? ResolvedFeedLocation.empty
        : ref.read(feedResolvedLocationProvider);

    _selectedLocation =
        widget.initialLocation ??
        (badgeLocation.isNotEmpty ? badgeLocation : resolved.location);
    _selectedSpot = widget.initialSpot ?? resolved.spot;
    _selectedBadge = widget.initialBadge;
    _destinationName =
        widget.initialDestinationName ??
        (_selectedLocation.isNotEmpty
            ? _extractDestinationName(_selectedLocation)
            : resolved.destinationName);

    _hasSelectedMission =
        widget.initialMissionName != null || widget.missionServerId != null;
    _missionTitle = widget.initialMissionName ?? '';
    _missionDestinationName = widget.initialDestinationName ?? '';
    _missionXp = widget.initialXp ?? 0;
    _selectedMissionServerId = widget.missionServerId;
    _isMissionBonusEnabled = _hasSelectedMission;

    _photos = [
      if (widget.initialImagePath != null &&
          widget.initialImagePath!.isNotEmpty)
        widget.initialImagePath!,
    ];

    _updateHashtags();

    if (!hasExplicitLocation) {
      _locationSubscription = ref.listenManual<ResolvedFeedLocation>(
        feedResolvedLocationProvider,
        (previous, next) {
          if (!mounted || _userEditedLocation) return;
          if (_selectedLocation == next.location &&
              _selectedSpot == next.spot &&
              _destinationName == next.destinationName) {
            return;
          }
          setState(() {
            _selectedLocation = next.location;
            _selectedSpot = next.spot;
            _destinationName = next.destinationName;
            _updateHashtags();
          });
        },
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(serverMissionHistoryProvider.notifier).refresh();
      }
    });
  }

  String _cleanDestName(String raw) {
    if (raw.contains('&')) return raw.split('&').first.trim();
    if (raw.contains('/')) return raw.split('/').first.trim();
    return raw.trim();
  }

  void _applyCompletedMission(history_models.CompletedMission mission) {
    final missionIdInt = int.tryParse(
      mission.missionId.replaceFirst('srv-', ''),
    );
    final cleanName = _cleanDestName(mission.destinationName);
    final displayTitle = mission.title.startsWith('Misi Selesai:')
        ? mission.title
        : 'Misi Selesai: $cleanName';
    setState(() {
      _hasSelectedMission = true;
      _missionTitle = displayTitle;
      _missionDestinationName = cleanName;
      _missionXp = mission.xpEarned;
      _selectedMissionServerId = missionIdInt;
      _isMissionBonusEnabled = true;
      if (_selectedLocation.isEmpty) {
        _destinationName = cleanName;
        _selectedLocation = mission.regionLabel.isNotEmpty
            ? '$cleanName, ${mission.regionLabel}'
            : cleanName;
        _selectedSpot = mission.waypoints.isNotEmpty
            ? 'Spot: ${mission.waypoints.first.name}'
            : '';
      }
      _updateHashtags();
    });
  }

  void _clearSelectedMission() {
    setState(() {
      _hasSelectedMission = false;
      _isMissionBonusEnabled = false;
      _missionTitle = '';
      _missionDestinationName = '';
      _missionXp = 0;
      _selectedMissionServerId = null;
      _updateHashtags();
    });
  }

  String _extractDestinationName(String location) {
    if (location.contains(',')) {
      return location.split(',').first.trim();
    }
    return location.trim();
  }

  void _updateHashtags() {
    final tags = <String>['#ViajaQuest'];
    void addCleanTag(String raw) {
      final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '');
      if (cleaned.isEmpty) return;
      final tag = '#$cleaned';
      if (!tags.contains(tag)) {
        tags.add(tag);
      }
    }

    if (_destinationName.trim().isNotEmpty) {
      addCleanTag(_destinationName);
    }
    if (_hasSelectedMission && _isMissionBonusEnabled) {
      if (_missionDestinationName.trim().isNotEmpty) {
        addCleanTag(_missionDestinationName);
      } else if (_missionTitle.trim().isNotEmpty) {
        addCleanTag(
          _missionTitle.replaceFirst(RegExp(r'^Misi Selesai:\s*'), '').trim(),
        );
      }
    }
    _suggestedHashtags = tags;
  }

  void _showMissionSelectionSheet() {
    if (ref.read(serverMissionHistoryProvider) == null) {
      ref.read(serverMissionHistoryProvider.notifier).refresh();
    }

    showViajaAdaptivePicker<void>(
      context: context,
      maxDialogWidth: 480,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Pilih Misi Selesai',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih misi petualangan yang telah kamu selesaikan untuk verifikasi rute & bonus XP',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final server = ref.watch(serverMissionHistoryProvider);
                      final missions = [...?server];

                      if (missions.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 36,
                              horizontal: 20,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: context.isDarkMode
                                        ? AppColors.rewardAmber.withValues(
                                            alpha: 0.16,
                                          )
                                        : AppColors.rewardAmberPastel,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.emoji_events_outlined,
                                    size: 40,
                                    color: context.isDarkMode
                                        ? AppColors.rewardAmber
                                        : AppColors.rewardAmberDark,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Belum Ada Misi Selesai',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: context.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Selesaikan misi petualangan di menu eksplorasi untuk menyertakan verifikasi rute dan mendapatkan reward XP pada postinganmu.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: missions.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: context.borderColor,
                        ),
                        itemBuilder: (context, index) {
                          final item = missions[index];
                          final cleanName = _cleanDestName(
                            item.destinationName,
                          );
                          final displayTitle =
                              item.title.startsWith('Misi Selesai:')
                              ? item.title
                              : 'Misi Selesai: $cleanName';
                          final isSelected =
                              displayTitle == _missionTitle ||
                              item.title == _missionTitle;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.brandBlue
                                    : (context.isDarkMode
                                        ? AppColors.rewardAmber.withValues(
                                            alpha: 0.16,
                                          )
                                        : AppColors.rewardAmberPastel),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.emoji_events_rounded,
                                color: isSelected
                                    ? AppColors.cardWhite
                                    : AppColors.rewardAmber,
                                size: 19,
                              ),
                            ),
                            title: Text(
                              displayTitle,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? context.brandColor
                                    : context.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${item.destinationName} • +${item.xpEarned} XP',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: context.textMuted,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: context.brandColor,
                                    size: 20,
                                  )
                                : null,
                            onTap: () {
                              _applyCompletedMission(item);
                              AppNav.pop(sheetContext);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _locationSubscription?.close();
    _captionController.dispose();
    super.dispose();
  }

  void _toggleHashtag(String tag) {
    final currentText = _captionController.text;
    final wasSelected = _selectedHashtags.contains(tag);
    if (wasSelected) {
      _selectedHashtags.remove(tag);
      final updated = currentText
          .replaceAll(RegExp('(?:^|\\s)${RegExp.escape(tag)}(?=\\s|\$)'), ' ')
          .replaceAll(RegExp(r'\s{2,}'), ' ')
          .trimLeft();
      _captionController.text = updated;
    } else {
      _selectedHashtags.add(tag);
      if (!currentText.contains(tag)) {
        if (currentText.isEmpty) {
          _captionController.text = '$tag ';
        } else if (currentText.endsWith(' ')) {
          _captionController.text = '$currentText$tag ';
        } else {
          _captionController.text = '$currentText $tag ';
        }
      }
    }
    _captionController.selection = TextSelection.fromPosition(
      TextPosition(offset: _captionController.text.length),
    );
    setState(() {});
  }

  void _changeAudience() {
    final options = ['Publik', 'Teman Saja', 'Hanya Saya'];
    showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pilih Privasi Postingan',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...options.map(
                (opt) => ListTile(
                  leading: Icon(
                    opt == 'Publik'
                        ? Icons.public_rounded
                        : opt == 'Teman Saja'
                        ? Icons.people_rounded
                        : Icons.lock_rounded,
                    color: opt == _selectedAudience
                        ? context.brandColor
                        : context.textMuted,
                  ),
                  title: Text(
                    opt,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: opt == _selectedAudience
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: opt == _selectedAudience
                          ? context.brandColor
                          : context.textPrimary,
                    ),
                  ),
                  trailing: opt == _selectedAudience
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: context.brandColor,
                        )
                      : null,
                  onTap: () {
                    setState(() => _selectedAudience = opt);
                    AppNav.pop(sheetContext);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onDestinationSelected(Map<String, dynamic> item) {
    final name = (item['name'] ?? '').toString();
    final city = (item['city'] ?? '').toString();
    final province = (item['province'] ?? '').toString();
    final region = [city, province].where((s) => s.isNotEmpty).join(', ');
    final loc = region.isNotEmpty ? '$name, $region' : name;

    String spot = '';
    if (item['main_route'] != null &&
        item['main_route'].toString().trim().isNotEmpty) {
      spot = 'Spot: ${item['main_route']}';
    } else if (item['visual_spots'] is List &&
        (item['visual_spots'] as List).isNotEmpty) {
      final firstSpot = (item['visual_spots'] as List).first;
      if (firstSpot is Map<String, dynamic> && firstSpot['title'] != null) {
        spot = 'Spot: ${firstSpot['title']}';
      }
    }

    setState(() {
      _userEditedLocation = true;
      _selectedDestinationId = item['id']?.toString();
      _destinationName = name;
      _selectedLocation = loc;
      _selectedSpot = spot;
      _updateHashtags();
    });
  }

  void _onCustomLocationSelected(String customLocation) {
    final trimmed = customLocation.trim();
    setState(() {
      _userEditedLocation = true;
      _selectedDestinationId = null;
      _selectedLocation = trimmed;
      _selectedSpot = '';
      _destinationName = _extractDestinationName(trimmed);
      _updateHashtags();
    });
  }

  void _onGeoPlaceSelected(GeoPlace place) {
    setState(() {
      _userEditedLocation = true;
      _selectedDestinationId = null;
      _selectedLocation = place.fullName;
      _selectedSpot = '';
      _destinationName = place.name;
      _updateHashtags();
    });
  }

  void _changeLocation() {
    showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _LocationSearchSheet(
        currentLocation: _selectedLocation,
        currentSpot: _selectedSpot,
        onSelect: (dest) {
          _onDestinationSelected(dest);
          AppNav.pop(sheetContext);
        },
        onSelectPlace: (place) {
          _onGeoPlaceSelected(place);
          AppNav.pop(sheetContext);
        },
        onSelectCustom: (customLocation) {
          _onCustomLocationSelected(customLocation);
          AppNav.pop(sheetContext);
        },
      ),
    );
  }

  void _showAddPhotoSheet() {
    if (_photos.length >= 4) {
      _showInfoDialog(
        'Batas Maksimal Foto',
        'Kamu sudah menambahkan 4/4 foto. Hapus salah satu foto terlebih dahulu untuk menambahkan foto petualangan lain.',
        Icons.photo_library_rounded,
        AppColors.brandBlue,
      );
      return;
    }

    showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tambah Foto Petualangan',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih foto dari penyimpanan perangkat atau ambil baru (Maksimal 4 foto)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _buildPickerActionButton(
                      icon: Icons.photo_camera_rounded,
                      label: 'Kamera',
                      textColor: context.brandColor,
                      bgColor: context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel.withValues(
                              alpha: 0.35,
                            ),
                      borderColor: AppColors.brandBlue.withValues(alpha: 0.4),
                      onTap: () async {
                        AppNav.pop(sheetContext);
                        final path = await FeedMediaPickerHelper.pickFromCamera(
                          context: context,
                        );
                        if (path != null && mounted) {
                          setState(() {
                            _photos.add(path);
                            _activePhotoIndex = _photos.length - 1;
                            _rotationTurns = 0;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPickerActionButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Galeri HP',
                      textColor: AppColors.successGreen,
                      bgColor: context.isDarkMode
                          ? AppColors.successGreen.withValues(alpha: 0.16)
                          : AppColors.successGreenPastel.withValues(
                              alpha: 0.35,
                            ),
                      borderColor: AppColors.successGreen.withValues(
                        alpha: 0.4,
                      ),
                      onTap: () async {
                        AppNav.pop(sheetContext);
                        final path =
                            await FeedMediaPickerHelper.pickFromGallery(
                              context: context,
                            );
                        if (path != null && mounted) {
                          setState(() {
                            _photos.add(path);
                            _activePhotoIndex = _photos.length - 1;
                            _rotationTurns = 0;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPickerActionButton(
                      icon: Icons.folder_open_rounded,
                      label: 'Media / File',
                      textColor: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberDark,
                      bgColor: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel.withValues(
                              alpha: 0.45,
                            ),
                      borderColor: AppColors.rewardAmber.withValues(alpha: 0.4),
                      onTap: () async {
                        AppNav.pop(sheetContext);
                        final path = await FeedMediaPickerHelper.pickMedia(
                          context: context,
                        );
                        if (path != null && mounted) {
                          setState(() {
                            _photos.add(path);
                            _activePhotoIndex = _photos.length - 1;
                            _rotationTurns = 0;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPickerActionButton({
    required IconData icon,
    required String label,
    required Color textColor,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: textColor),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _rotateActivePhoto() {
    setState(() {
      _rotationTurns = (_rotationTurns + 1) % 4;
    });
  }

  void _deleteActivePhoto() {
    setState(() {
      _photos.removeAt(_activePhotoIndex);
      if (_photos.isEmpty) {
        _activePhotoIndex = 0;
      } else if (_activePhotoIndex >= _photos.length) {
        _activePhotoIndex = _photos.length - 1;
      }
      _rotationTurns = 0;
    });
  }

  void _removeSelectedBadge() {
    setState(() => _selectedBadge = null);
  }

  void _showBadgePickerSheet() {
    final badges = ref.read(feedEarnedBadgesProvider);
    showViajaAdaptivePicker<void>(
      context: context,
      maxDialogWidth: 480,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Pilih Lencana',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih lencana yang sudah kamu raih untuk dibagikan ke Feeds',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                if (badges.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.military_tech_outlined,
                            size: 44,
                            color: context.textMuted,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Belum ada lencana yang diraih',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Selesaikan misi petualangan untuk membuka lencana',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: badges.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: context.borderColor,
                      ),
                      itemBuilder: (context, index) {
                        final badge = badges[index];
                        final isSelected = badge.id == _selectedBadge?.id;

                        return ListTile(
                          key: ValueKey('feed-badge-option-${badge.id}'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          leading: FeedBadgeEmblem(badge: badge, size: 40),
                          title: Text(
                            badge.displayName,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? context.brandColor
                                  : context.textPrimary,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                FeedBadgeRarityStyle.chip(
                                  badge.rarity,
                                  badge.rarityLabel,
                                  fontSize: 9,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Progres ${badge.progressLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: context.brandColor,
                                  size: 20,
                                )
                              : null,
                          onTap: () {
                            setState(() => _selectedBadge = badge);
                            AppNav.pop(sheetContext);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(
    String title,
    String message,
    IconData icon,
    Color iconColor,
  ) {
    showViajaDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: dialogContext.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            dialogContext,
            maxWidth: 420,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: dialogContext.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: dialogContext.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandBlue,
                      foregroundColor: AppColors.cardWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => AppNav.pop(dialogContext),
                    child: Text(
                      'Mengerti',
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
      ),
    );
  }

  bool _isPublishing = false;
  bool _isPublished = false;

  /// Isian bawaan (dari misi, lencana, atau lokasi otomatis) tidak dihitung.
  bool _hasChanges() {
    final initialImage = widget.initialImagePath ?? '';
    return !_isPublished &&
        (_captionController.text.trim() !=
                (widget.initialCaption ?? '').trim() ||
            !listEquals(_photos, [if (initialImage.isNotEmpty) initialImage]) ||
            _selectedAudience != 'Publik' ||
            _userEditedLocation ||
            _selectedBadge?.id != widget.initialBadge?.id ||
            _selectedMissionServerId != widget.missionServerId);
  }

  static const String _postLimitNote =
      'Postingan terbit. Batas XP posting hari ini (3x) sudah tercapai.';

  Future<void> _publishPost() async {
    if (_isPublishing) return;
    final badge = _selectedBadge;
    if (_photos.isEmpty && badge == null) {
      _showInfoDialog(
        'Foto Utama Wajib',
        'Tambahkan minimal 1 foto atau lencana agar postingan petualanganmu dapat dipublikasikan.',
        Icons.info_outline_rounded,
        AppColors.brandBlue,
      );
      return;
    }
    final defaultCaption = badge != null
        ? 'Baru saja meraih lencana ${badge.displayName} bersama Viaja!'
        : 'Menikmati keindahan alam dan menyelesaikan waypoint petualangan bersama Viaja!';
    final publishedLocation =
        _selectedLocation.isNotEmpty && _selectedSpot.isNotEmpty
        ? '$_selectedLocation • $_selectedSpot'
        : _selectedLocation;
    final captionText = _captionController.text.trim();
    final activeHashtags = _selectedHashtags
        .where((tag) => captionText.contains(tag) || tag.isNotEmpty)
        .toList();
    setState(() => _isPublishing = true);
    final result = await ref
        .read(feedsViewModelProvider.notifier)
        .publishPost(
          caption: captionText.isEmpty ? defaultCaption : captionText,
          location: publishedLocation,
          imagePath: _photos.isNotEmpty ? _photos[_activePhotoIndex] : '',
          images: _photos.isNotEmpty ? List<String>.from(_photos) : const [],
          hashtags: activeHashtags,
          badge: badge,
          completedMission: _hasSelectedMission && _isMissionBonusEnabled
              ? CompletedMission(name: _missionTitle, xp: _missionXp)
              : null,
          missionId: _hasSelectedMission && _isMissionBonusEnabled
              ? (_selectedMissionServerId ?? widget.missionServerId)
              : null,
          destinationId: _selectedDestinationId,
        );
    if (!mounted) return;
    setState(() => _isPublishing = false);
    if (!result.isSuccess) {
      _showInfoDialog(
        'Gagal Mempublikasikan',
        result.error ?? 'Coba lagi.',
        Icons.error_outline_rounded,
        AppColors.badgeRed,
      );
      return;
    }

    _isPublished = true;
    FeedDialogs.showSuccess(
      context: context,
      title: 'Postingan Terbit!',
      message:
          'Postingan petualanganmu berhasil dipublikasikan ke feeds. '
          '${result.xpMessage(limitNote: _postLimitNote)}',
      buttonText: 'Lanjutkan',
      onContinue: () {
        AppNav.pop(context, true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DiscardChangesGuard(
      hasChanges: _hasChanges,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: context.cardBg,
          statusBarIconBrightness: context.isDarkMode
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: context.isDarkMode
              ? Brightness.dark
              : Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: context.pageBg,
          body: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: ResponsiveCenter(
                    maxWidth: 720,
                    child: Column(
                      children: [
                        _buildUserCard(),
                        const SizedBox(height: 14),
                        _buildMediaCard(),
                        const SizedBox(height: 14),
                        _buildMetadataCard(),
                        const SizedBox(height: 20),
                        _buildPublishButton(),
                      ],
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

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final resolvedLocation = ref.watch(feedResolvedLocationProvider);
    final gpsLabel = !resolvedLocation.hasGpsFix
        ? 'GPS Mati'
        : resolvedLocation.accuracyMeters != null
        ? 'GPS ±${resolvedLocation.accuracyMeters!.round()}m'
        : 'GPS Aktif';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.cardBg,
        border: Border(bottom: BorderSide(color: context.dividerColor)),
      ),
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 14),
      child: ResponsiveCenter(
        maxWidth: 720,
        child: Row(
          children: [
            FeedBackButton(
              onPressed: () => Navigator.of(context).maybePop(),
              backgroundColor: context.pageBg,
              iconColor: context.textPrimary,
              isCircle: true,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Buat Postingan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _showInfoDialog(
                'Status Titik GPS',
                resolvedLocation.hasGpsFix
                    ? (_selectedLocation.isNotEmpty
                          ? 'Sinyal GPS aktif. Lokasi terdeteksi di $_selectedLocation.'
                          : 'Sinyal GPS aktif.')
                    : 'GPS tidak aktif atau izin lokasi belum diberikan. Kamu tetap dapat memilih atau mengetik lokasi secara manual.',
                Icons.gps_fixed_rounded,
                resolvedLocation.hasGpsFix
                    ? context.brandColor
                    : context.textMuted,
              ),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: resolvedLocation.hasGpsFix
                      ? (context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel)
                      : context.pageBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: resolvedLocation.hasGpsFix
                            ? context.brandColor
                            : context.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      gpsLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: resolvedLocation.hasGpsFix
                            ? (context.isDarkMode
                                ? context.brandColor
                                : AppColors.brandBlueDark)
                            : context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard() {
    final profile = ref.watch(profileViewModelProvider).userProfile;
    final rankLabel =
        (profile.rankTitle != null && profile.rankTitle!.trim().isNotEmpty)
        ? profile.rankTitle!.trim()
        : (profile.levelTitle.trim().isNotEmpty
              ? profile.levelTitle.trim()
              : (profile.rankBadge.trim().isNotEmpty
                    ? profile.rankBadge.trim()
                    : 'Level ${profile.level}'));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => _showInfoDialog(
                  'Profil Penjelajah',
                  'Kamu sedang membuat postingan sebagai ${profile.name} (Level ${profile.level}). Postingan ini akan tampil di linimasa penjelajah.',
                  Icons.person_rounded,
                  context.brandColor,
                ),
                borderRadius: BorderRadius.circular(24),
                child: FeedAvatar(imagePath: profile.avatarPath, size: 40),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.isDarkMode
                                ? AppColors.brandBlue.withValues(alpha: 0.16)
                                : AppColors.brandBluePastel,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Lv.${profile.level}',
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.brandBlueDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: InkWell(
                            onTap: () => _showInfoDialog(
                              'Peringkat $rankLabel',
                              'Tingkat Penjelajah Aktif: $rankLabel (Level ${profile.level}).',
                              Icons.military_tech_rounded,
                              AppColors.rewardAmber,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.isDarkMode
                                    ? AppColors.rewardAmber.withValues(
                                        alpha: 0.16,
                                      )
                                    : AppColors.rewardAmberPastel,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                rankLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.isDarkMode
                                      ? AppColors.rewardAmber
                                      : AppColors.rewardAmberDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    InkWell(
                      onTap: _changeAudience,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.pageBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.public_rounded,
                              size: 12,
                              color: context.brandColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _selectedAudience,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: context.isDarkMode
                                    ? context.brandColor
                                    : AppColors.brandBlueDark,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 14,
                              color: context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.brandBlueDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _captionController,
            maxLines: 4,
            minLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Ceritakan momen perjalananmu...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: context.textMuted,
              ),
              contentPadding: const EdgeInsets.all(14),
              filled: true,
              fillColor: context.pageBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: context.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: context.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: context.brandColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
          MentionSuggestionStrip(controller: _captionController),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _suggestedHashtags.map((tag) {
                final isSelected = _selectedHashtags.contains(tag);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => _toggleHashtag(tag),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (context.isDarkMode
                                ? AppColors.brandBlue.withValues(alpha: 0.16)
                                : AppColors.brandBluePastel)
                            : context.pageBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isSelected
                              ? context.brandColor
                              : context.borderColor,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? (context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.brandBlueDark)
                              : context.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderQuickButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: AppColors.navyDarkText.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaCard() {
    final hasPhotos = _photos.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasPhotos) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Foto Petualangan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: _showAddPhotoSheet,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '+Foto',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _showAddPhotoSheet,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 22,
                  horizontal: 14,
                ),
                decoration: BoxDecoration(
                  color: context.pageBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.45)
                        : const Color(0xFF93C5FD),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.brandBlue.withValues(alpha: 0.16)
                            : AppColors.brandBluePastel,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 28,
                        color: context.brandColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tambahkan Gambar',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Pilih media dari galeri, file, atau buka kamera',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: context.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildPlaceholderQuickButton(
                          icon: Icons.photo_camera_rounded,
                          label: 'Buka Kamera',
                          color: AppColors.brandBlue,
                          onTap: () async {
                            final path =
                                await FeedMediaPickerHelper.pickFromCamera(
                                  context: context,
                                );

                            if (path != null && mounted) {
                              setState(() {
                                _photos.add(path);
                                _activePhotoIndex = _photos.length - 1;
                                _rotationTurns = 0;
                              });
                            }
                          },
                        ),
                        _buildPlaceholderQuickButton(
                          icon: Icons.photo_library_rounded,
                          label: 'Pilih Galeri',
                          color: AppColors.successGreen,
                          onTap: () async {
                            final path =
                                await FeedMediaPickerHelper.pickFromGallery(
                                  context: context,
                                );

                            if (path != null && mounted) {
                              setState(() {
                                _photos.add(path);
                                _activePhotoIndex = _photos.length - 1;
                                _rotationTurns = 0;
                              });
                            }
                          },
                        ),
                        _buildPlaceholderQuickButton(
                          icon: Icons.folder_open_rounded,
                          label: 'Pilih Media / File',
                          color: AppColors.rewardAmberDark,
                          onTap: () async {
                            final path = await FeedMediaPickerHelper.pickMedia(
                              context: context,
                            );

                            if (path != null && mounted) {
                              setState(() {
                                _photos.add(path);
                                _activePhotoIndex = _photos.length - 1;
                                _rotationTurns = 0;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: RotatedBox(
                    quarterTurns: _rotationTurns,
                    child: FeedMediaPickerHelper.buildImageWidget(
                      _photos[_activePhotoIndex],
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.photoOverlayDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          size: 13,
                          color: AppColors.cardWhite,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${_activePhotoIndex + 1}/${_photos.length} Foto',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: _rotateActivePhoto,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.photoOverlayDark,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.rotate_right_rounded,
                            color: AppColors.cardWhite,
                            size: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: _deleteActivePhoto,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.photoOverlayDark,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.cardWhite,
                            size: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_hasSelectedMission && _isMissionBonusEnabled)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: InkWell(
                      onTap: () => _showInfoDialog(
                        _missionTitle,
                        '$_missionTitle. Mengunggah foto misi selesai memberikan bonus reward +$_missionXp XP.',
                        Icons.emoji_events_rounded,
                        AppColors.rewardAmber,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.navyDarkText.withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.emoji_events_rounded,
                              size: 16,
                              color: AppColors.rewardAmber,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _missionDestinationName.isNotEmpty
                                    ? 'Quest: Eksplorasi $_missionDestinationName'
                                    : _missionTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.isDarkMode
                                    ? AppColors.rewardAmber.withValues(
                                        alpha: 0.16,
                                      )
                                    : AppColors.rewardAmberPastel,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '+$_missionXp XP',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: context.isDarkMode
                                      ? AppColors.rewardAmber
                                      : AppColors.rewardAmberDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                ..._photos.asMap().entries.map((entry) {
                  final index = entry.key;
                  final photoPath = entry.value;
                  final isCurrent = index == _activePhotoIndex;

                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _activePhotoIndex = index;
                          _rotationTurns = 0;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrent
                                ? context.brandColor
                                : context.borderColor,
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: FeedMediaPickerHelper.buildImageWidget(
                            photoPath,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (_photos.length < 4)
                  InkWell(
                    onTap: _showAddPhotoSheet,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.brandBlue.withValues(alpha: 0.16)
                            : AppColors.brandBluePastel.withValues(
                                alpha: 0.35,
                              ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.brandBlue.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: context.brandColor,
                          ),
                          Text(
                            '+Foto',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: context.brandColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (_selectedBadge != null) ...[
            FeedBadgeAttachmentCard(
              badge: _selectedBadge!,
              onRemove: _removeSelectedBadge,
            ),
            const SizedBox(height: 10),
          ],
          _buildShareBadgeOption(),
        ],
      ),
    );
  }

  Widget _buildShareBadgeOption() {
    final hasBadge = _selectedBadge != null;
    return InkWell(
      key: const ValueKey('share-badge-option'),
      onTap: _showBadgePickerSheet,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: context.isDarkMode
              ? AppColors.missionPurple.withValues(alpha: 0.16)
              : AppColors.missionPurplePastel.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.missionPurple.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.military_tech_rounded,
              size: 18,
              color: AppColors.missionPurple,
            ),
            const SizedBox(width: 8),
            Text(
              hasBadge ? 'Ganti Lencana' : 'Bagikan Lencana',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.missionPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataCard() {
    final xpQuota = ref.watch(feedPostXpQuotaProvider).asData?.value;
    final showBonusXp =
        widget.awardPostXp && xpQuota != null && xpQuota.hasBonusAvailable;
    final bonusXpAmount = xpQuota?.effectiveXpAmount ?? 150;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  'Metadata Petualangan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                if (showBonusXp)
                  InkWell(
                    onTap: () => _showInfoDialog(
                      'Bonus XP Aktif',
                      'Postingan ini memenuhi syarat bonus +$bonusXpAmount XP (sisa jatah hari ini: ${xpQuota.remainingToday}x).',
                      Icons.star_rounded,
                      AppColors.rewardAmber,
                    ),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: context.isDarkMode
                                ? AppColors.rewardAmber
                                : AppColors.rewardAmberDark,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Bonus XP Aktif • +$bonusXpAmount XP',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode
                                    ? AppColors.rewardAmber
                                    : AppColors.rewardAmberDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_hasSelectedMission) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: _showMissionSelectionSheet,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.pageBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.rewardAmberPastel,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        size: 19,
                        color: AppColors.rewardAmber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _missionTitle,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: context.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_right_rounded,
                                size: 16,
                                color: context.textMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lencana verifikasi rute & bonus +$_missionXp XP',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isMissionBonusEnabled,
                      activeTrackColor: AppColors.brandBlue,
                      onChanged: (val) {
                        if (!val) {
                          _clearSelectedMission();
                        } else {
                          setState(() {
                            _isMissionBonusEnabled = true;
                            _updateHashtags();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          InkWell(
            onTap: _changeLocation,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.pageBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 19,
                      color: context.brandColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedLocation.isNotEmpty
                              ? _selectedLocation
                              : 'Pilih atau ketik lokasi',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _selectedLocation.isNotEmpty
                                ? context.textPrimary
                                : context.textMuted,
                          ),
                        ),
                        if (_selectedSpot.isNotEmpty ||
                            _selectedLocation.isEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            _selectedSpot.isNotEmpty ? _selectedSpot : 'Ketuk untuk memilih destinasi atau mengetik lokasi',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: context.brandColor),
                    ),
                    child: Text(
                      _selectedLocation.isNotEmpty ? 'Ubah' : 'Pilih',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.brandColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublishButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          disabledBackgroundColor: AppColors.brandBlue.withValues(alpha: 0.72),
          foregroundColor: AppColors.cardWhite,
          disabledForegroundColor: AppColors.cardWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: _isPublishing ? null : _publishPost,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isPublishing)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.cardWhite,
                  ),
                ),
              )
            else
              const Icon(
                Icons.send_rounded,
                size: 18,
                color: AppColors.cardWhite,
              ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _isPublishing ? 'Mempublikasikan...' : 'Publikasikan Postingan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationSearchSheet extends ConsumerStatefulWidget {
  final String currentLocation;
  final String currentSpot;
  final void Function(Map<String, dynamic> destination) onSelect;
  final void Function(GeoPlace place) onSelectPlace;
  final void Function(String customLocation) onSelectCustom;

  const _LocationSearchSheet({
    required this.currentLocation,
    required this.currentSpot,
    required this.onSelect,
    required this.onSelectPlace,
    required this.onSelectCustom,
  });

  @override
  ConsumerState<_LocationSearchSheet> createState() =>
      _LocationSearchSheetState();
}

class _LocationSearchSheetState extends ConsumerState<_LocationSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  final List<Map<String, dynamic>> _destinations = [];
  List<GeoPlace> _geoPlaces = const [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isLoadingGeo = false;
  bool _geoFailed = false;
  bool _hasError = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _geoRequestId = 0;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchDestinations(page: 1);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 80 &&
        !_isLoading &&
        !_isLoadingMore &&
        _currentPage < _lastPage) {
      _fetchDestinations(page: _currentPage + 1, isLoadMore: true);
    }
  }

  void _onSearchChanged(String query) {
    final trimmed = query.trim();
    _debounce?.cancel();
    _geoRequestId++;

    if (trimmed.length < GeoSearchService.minQueryLength) {
      setState(() {
        _geoPlaces = const [];
        _isLoadingGeo = false;
        _geoFailed = false;
      });
    } else {
      setState(() {
        _isLoadingGeo = true;
        _geoFailed = false;
      });
    }

    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _activeQuery = trimmed;
      _fetchDestinations(page: 1);
      if (trimmed.length >= GeoSearchService.minQueryLength) {
        _fetchGeoPlaces(trimmed);
      }
    });
  }

  Future<void> _fetchGeoPlaces(String query) async {
    final id = ++_geoRequestId;
    try {
      final near = ref.read(userLocationProvider).effectiveFix.latLng;
      final result = await ref
          .read(geoSearchServiceProvider)
          .search(query, near: near);
      if (!mounted || id != _geoRequestId) return;
      setState(() {
        _geoPlaces = result.places;
        _geoFailed = result.failed;
        _isLoadingGeo = false;
      });
    } catch (_) {
      if (!mounted || id != _geoRequestId) return;
      setState(() {
        _geoPlaces = const [];
        _geoFailed = true;
        _isLoadingGeo = false;
      });
    }
  }

  void _pickGeoPlace(GeoPlace place) {
    ref.read(geoSearchHistoryProvider.notifier).add(place);
    widget.onSelectPlace(place);
  }

  Future<void> _fetchDestinations({
    required int page,
    bool isLoadMore = false,
  }) async {
    if (isLoadMore) {
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final client = ref.read(apiClientProvider);
      final queryParams = <String, dynamic>{'page': page, 'per_page': 10};
      if (_activeQuery.isNotEmpty) {
        queryParams['search'] = _activeQuery;
      }

      final response = await client.get(
        ApiConstants.destinations,
        queryParameters: queryParams,
      );

      if (!mounted) return;

      if (response is Map<String, dynamic>) {
        final list = response['data'] is List
            ? (response['data'] as List)
            : const [];
        final items = list.whereType<Map<String, dynamic>>().toList();
        final meta = response['meta'] is Map<String, dynamic>
            ? response['meta'] as Map<String, dynamic>
            : const <String, dynamic>{};
        final last = (response['last_page'] ?? meta['last_page']) is num
            ? ((response['last_page'] ?? meta['last_page']) as num).toInt()
            : 1;

        setState(() {
          if (isLoadMore) {
            _destinations.addAll(items);
            _isLoadingMore = false;
          } else {
            _destinations.clear();
            _destinations.addAll(items);
            _isLoading = false;
          }
          _currentPage = page;
          _lastPage = last;
          _hasError = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
          if (!isLoadMore) {
            _hasError = true;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Pilih Lokasi & Spot Petualangan',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Cari daerah, kota, atau destinasi mana saja',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('create-post-location-search'),
            controller: _searchController,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textPrimary,
            ),
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Cari kota, daerah, atau destinasi...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: context.textMuted,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: context.brandColor,
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear_rounded,
                        color: context.textMuted,
                        size: 18,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              filled: true,
              fillColor: context.subtleBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: context.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: context.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: context.brandColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
          if (_searchController.text.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: context.borderColor),
              ),
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: context.isDarkMode
                    ? AppColors.brandBlue.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                child: Icon(
                  Icons.edit_location_alt_rounded,
                  size: 18,
                  color: context.brandColor,
                ),
              ),
              title: Text(
                'Gunakan "${_searchController.text.trim()}"',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.brandColor,
                ),
              ),
              onTap: () => widget.onSelectCustom(_searchController.text.trim()),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: context.textMuted,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildGeoPlaceTile(GeoPlace place, {required bool isHistory}) {
    final isSelected = widget.currentLocation == place.fullName;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandBlue
              : (context.isDarkMode
                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isHistory ? Icons.history_rounded : Icons.travel_explore_rounded,
          color: isSelected ? AppColors.cardWhite : context.brandColor,
          size: 18,
        ),
      ),
      title: Text(
        place.name,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? context.brandColor : context.textPrimary,
        ),
      ),
      subtitle: place.subtitle.isNotEmpty
          ? Text(
              place.subtitle,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: context.textMuted,
              ),
            )
          : null,
      trailing: isSelected
          ? Icon(
              Icons.check_circle_rounded,
              color: context.brandColor,
              size: 20,
            )
          : null,
      onTap: () => _pickGeoPlace(place),
    );
  }

  Widget _buildDestinationTile(Map<String, dynamic> item) {
    final name = (item['name'] ?? '').toString();
    final city = (item['city'] ?? '').toString();
    final province = (item['province'] ?? '').toString();
    final region = [city, province].where((s) => s.isNotEmpty).join(', ');
    final loc = region.isNotEmpty ? '$name, $region' : name;

    String spot = 'Spot: Eksplorasi Utama';
    if (item['main_route'] != null &&
        item['main_route'].toString().trim().isNotEmpty) {
      spot = 'Spot: ${item['main_route']}';
    } else if (item['visual_spots'] is List &&
        (item['visual_spots'] as List).isNotEmpty) {
      final firstSpot = (item['visual_spots'] as List).first;
      if (firstSpot is Map<String, dynamic> && firstSpot['title'] != null) {
        spot = 'Spot: ${firstSpot['title']}';
      }
    }

    final isSelected = widget.currentLocation.contains(name);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandBlue
              : (context.isDarkMode
                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.location_on_rounded,
          color: isSelected ? AppColors.cardWhite : context.brandColor,
          size: 18,
        ),
      ),
      title: Text(
        loc,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? context.brandColor : context.textPrimary,
        ),
      ),
      subtitle: Text(
        spot,
        style: GoogleFonts.poppins(
          fontSize: 11,
          color: context.textMuted,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check_circle_rounded,
              color: context.brandColor,
              size: 20,
            )
          : null,
      onTap: () => widget.onSelect(item),
    );
  }

  Widget _buildBody() {
    final query = _searchController.text.trim();
    final history = ref.watch(geoSearchHistoryProvider);
    final hasGeoQuery = query.length >= GeoSearchService.minQueryLength;
    final showAttribution =
        _geoPlaces.isNotEmpty || (query.isEmpty && history.isNotEmpty);

    if (_isLoading &&
        _destinations.isEmpty &&
        !_isLoadingGeo &&
        _geoPlaces.isEmpty &&
        history.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(strokeWidth: 2.5),
            const SizedBox(height: 12),
            Text(
              'Memuat lokasi...',
              style: TextStyle(fontSize: 12, color: context.textMuted),
            ),
          ],
        ),
      );
    }

    final children = <Widget>[];

    if (query.isEmpty && history.isNotEmpty) {
      children.add(
        _buildSectionLabel(
          'PENCARIAN TERAKHIR',
          trailing: GestureDetector(
            onTap: () => ref.read(geoSearchHistoryProvider.notifier).clear(),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.brandColor,
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < history.length && i < 5; i++) {
        children.add(_buildGeoPlaceTile(history[i], isHistory: true));
        if (i < history.length - 1 && i < 4) {
          children.add(Divider(height: 1, color: context.borderColor));
        }
      }
      children.add(const SizedBox(height: 8));
    }

    if (hasGeoQuery) {
      children.add(_buildSectionLabel('HASIL PENCARIAN LOKASI'));
      if (_isLoadingGeo) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.brandColor,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Mencari daerah & tempat...',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (_geoFailed) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  size: 18,
                  color: context.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pencarian lokasi gagal. Periksa koneksi internet.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: context.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (_geoPlaces.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Text(
              'Lokasi tidak ditemukan di peta. Coba kata kunci lain atau pilih teks kustom di atas.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
          ),
        );
      } else {
        for (var i = 0; i < _geoPlaces.length; i++) {
          children.add(_buildGeoPlaceTile(_geoPlaces[i], isHistory: false));
          if (i < _geoPlaces.length - 1) {
            children.add(
              Divider(height: 1, color: context.borderColor),
            );
          }
        }
      }
      children.add(const SizedBox(height: 8));
    } else if (query.isNotEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            'Ketik minimal ${GeoSearchService.minQueryLength} huruf untuk mencari daerah atau tempat mana saja.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
        ),
      );
    }

    if (_destinations.isNotEmpty) {
      children.add(_buildSectionLabel('DESTINASI VIAJA'));
      for (var i = 0; i < _destinations.length; i++) {
        children.add(_buildDestinationTile(_destinations[i]));
        if (i < _destinations.length - 1) {
          children.add(Divider(height: 1, color: context.borderColor));
        }
      }
      if (_isLoadingMore) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        );
      }
    } else if (_hasError && !hasGeoQuery && history.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AppColors.badgeRed,
            ),
            const SizedBox(height: 8),
            Text(
              'Gagal Memuat Destinasi',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _fetchDestinations(page: 1),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (children.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: context.textMuted,
            ),
            const SizedBox(height: 8),
            Text(
              'Lokasi Tidak Ditemukan',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ketik nama kota, kecamatan, atau destinasi lain',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    if (showAttribution) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, right: 4, bottom: 4),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              '© OpenStreetMap contributors',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: context.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    return ListView(controller: _scrollController, children: children);
  }
}
