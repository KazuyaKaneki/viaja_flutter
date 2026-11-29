import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_history.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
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
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart'
    as history_models;
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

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

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                      color: AppColors.slateDivider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilih Misi Selesai',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyDarkText,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.slateTextMuted,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih misi petualangan yang telah kamu selesaikan untuk verifikasi rute & bonus XP',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final server = ref.watch(serverMissionHistoryProvider);
                      final missions = [
                        ...?server,
                        if (server == null && SampleData.enabled)
                          ...ref
                              .watch(missionHistoryRepositoryProvider)
                              .getCompletedMissions(),
                      ];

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
                                  decoration: const BoxDecoration(
                                    color: AppColors.rewardAmberPastel,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.emoji_events_outlined,
                                    size: 40,
                                    color: AppColors.rewardAmberDark,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Belum Ada Misi Selesai',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyDarkText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Selesaikan misi petualangan di menu eksplorasi untuk menyertakan verifikasi rute dan mendapatkan reward XP pada postinganmu.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.slateTextMuted,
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
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          color: AppColors.slateBorder,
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
                                    : AppColors.rewardAmberPastel,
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
                                    ? AppColors.brandBlue
                                    : AppColors.navyDarkText,
                              ),
                            ),
                            subtitle: Text(
                              '${item.destinationName} • +${item.xpEarned} XP',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextMuted,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.brandBlue,
                                    size: 20,
                                  )
                                : null,
                            onTap: () {
                              _applyCompletedMission(item);
                              Navigator.of(sheetContext).pop();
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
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
                  color: AppColors.navyDarkText,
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
                        ? AppColors.brandBlue
                        : AppColors.slateTextMuted,
                  ),
                  title: Text(
                    opt,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: opt == _selectedAudience
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: opt == _selectedAudience
                          ? AppColors.brandBlue
                          : AppColors.navyDarkText,
                    ),
                  ),
                  trailing: opt == _selectedAudience
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.brandBlue,
                        )
                      : null,
                  onTap: () {
                    setState(() => _selectedAudience = opt);
                    Navigator.of(sheetContext).pop();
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
      _selectedLocation = trimmed;
      _selectedSpot = '';
      _destinationName = _extractDestinationName(trimmed);
      _updateHashtags();
    });
  }

  void _onGeoPlaceSelected(GeoPlace place) {
    setState(() {
      _userEditedLocation = true;
      _selectedLocation = place.fullName;
      _selectedSpot = '';
      _destinationName = place.name;
      _updateHashtags();
    });
  }

  void _changeLocation() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _LocationSearchSheet(
        currentLocation: _selectedLocation,
        currentSpot: _selectedSpot,
        onSelect: (dest) {
          _onDestinationSelected(dest);
          Navigator.of(sheetContext).pop();
        },
        onSelectPlace: (place) {
          _onGeoPlaceSelected(place);
          Navigator.of(sheetContext).pop();
        },
        onSelectCustom: (customLocation) {
          _onCustomLocationSelected(customLocation);
          Navigator.of(sheetContext).pop();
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

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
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
                    color: AppColors.slateDivider,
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
                  color: AppColors.navyDarkText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih foto dari penyimpanan perangkat atau ambil baru (Maksimal 4 foto)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _buildPickerActionButton(
                      icon: Icons.photo_camera_rounded,
                      label: 'Kamera',
                      textColor: AppColors.brandBlue,
                      bgColor: AppColors.brandBluePastel.withValues(
                        alpha: 0.35,
                      ),
                      borderColor: AppColors.brandBlue.withValues(alpha: 0.4),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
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
                      bgColor: AppColors.successGreenPastel.withValues(
                        alpha: 0.35,
                      ),
                      borderColor: AppColors.successGreen.withValues(
                        alpha: 0.4,
                      ),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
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
                      textColor: AppColors.rewardAmberDark,
                      bgColor: AppColors.rewardAmberPastel.withValues(
                        alpha: 0.45,
                      ),
                      borderColor: AppColors.rewardAmber.withValues(alpha: 0.4),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                      color: AppColors.slateDivider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilih Lencana',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyDarkText,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.slateTextMuted,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih lencana yang sudah kamu raih untuk dibagikan ke Feeds',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 14),
                if (badges.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.military_tech_outlined,
                            size: 44,
                            color: AppColors.slateTextLight,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Belum ada lencana yang diraih',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDarkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Selesaikan misi petualangan untuk membuka lencana',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextMuted,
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
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        color: AppColors.slateBorder,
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
                                  ? AppColors.brandBlue
                                  : AppColors.navyDarkText,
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
                                      color: AppColors.slateTextMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.brandBlue,
                                  size: 20,
                                )
                              : null,
                          onTap: () {
                            setState(() => _selectedBadge = badge);
                            Navigator.of(sheetContext).pop();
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
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                  color: AppColors.navyDarkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.slateTextMuted,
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
                  onPressed: () => Navigator.of(dialogContext).pop(),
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
    );
  }

  bool _isPublishing = false;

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

    FeedDialogs.showSuccess(
      context: context,
      title: 'Postingan Terbit!',
      message:
          'Postingan petualanganmu berhasil dipublikasikan ke feeds. '
          '${result.xpMessage(limitNote: _postLimitNote)}',
      buttonText: 'Lanjutkan',
      onContinue: () {
        Navigator.of(context).pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.brandBlue,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  children: [
                    _buildUserCard(),
                    const SizedBox(height: 16),
                    _buildMediaCard(),
                    const SizedBox(height: 16),
                    _buildMetadataCard(),
                    const SizedBox(height: 24),
                    _buildPublishButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.brandBlue,
      padding: EdgeInsets.fromLTRB(24, topPadding + 10, 24, 16),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              'Buat Postingan',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: FeedBackButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard() {
    final profile = ref.watch(profileViewModelProvider).userProfile;
    final resolvedLocation = ref.watch(feedResolvedLocationProvider);
    final rankLabel =
        (profile.rankTitle != null && profile.rankTitle!.trim().isNotEmpty)
        ? profile.rankTitle!.trim()
        : (profile.levelTitle.trim().isNotEmpty
              ? profile.levelTitle.trim()
              : (profile.rankBadge.trim().isNotEmpty
                    ? profile.rankBadge.trim()
                    : 'Level ${profile.level}'));
    final gpsLabel = !resolvedLocation.hasGpsFix
        ? 'GPS Mati'
        : resolvedLocation.accuracyMeters != null
        ? 'GPS ±${resolvedLocation.accuracyMeters!.round()}m'
        : 'GPS Aktif';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDarkText.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                  AppColors.brandBlue,
                ),
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FeedAvatar(imagePath: profile.avatarPath, size: 44),
                    Positioned(
                      bottom: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandBlue,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Lv.${profile.level}',
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDarkText,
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
                                ? AppColors.brandBlue
                                : AppColors.slateTextMuted,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: resolvedLocation.hasGpsFix
                                  ? AppColors.brandBluePastel.withValues(
                                      alpha: 0.45,
                                    )
                                  : AppColors.pageBackgroundAlt,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: resolvedLocation.hasGpsFix
                                    ? AppColors.brandBlue.withValues(
                                        alpha: 0.25,
                                      )
                                    : AppColors.slateBorder,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: resolvedLocation.hasGpsFix
                                        ? AppColors.brandBlue
                                        : AppColors.slateTextMuted,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  gpsLabel,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: resolvedLocation.hasGpsFix
                                        ? AppColors.brandBlue
                                        : AppColors.slateTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        InkWell(
                          onTap: _changeAudience,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandBluePastel.withValues(
                                alpha: 0.4,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.brandBlue.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.public_rounded,
                                  size: 11,
                                  color: AppColors.brandBlue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _selectedAudience,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandBlue,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 13,
                                  color: AppColors.brandBlue,
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _showInfoDialog(
                            'Peringkat $rankLabel',
                            'Tingkat Penjelajah Aktif: $rankLabel (Level ${profile.level}).',
                            Icons.military_tech_rounded,
                            AppColors.rewardAmber,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.rewardAmberPastel,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              rankLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.rewardAmberDark,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],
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
              color: AppColors.navyDarkText,
            ),
            decoration: InputDecoration(
              hintText: 'isi Caption',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.slateTextMuted,
              ),
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: AppColors.cardWhite,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.brandBlue,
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
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandBlue
                            : AppColors.brandBluePastel.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandBlue
                              : AppColors.brandBlue.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.cardWhite
                              : AppColors.brandBlue,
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
          color: AppColors.cardWhite,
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
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDarkText.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                    'FOTO PETUALANGAN',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                InkWell(
                  onTap: _showAddPhotoSheet,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 14,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '+Foto',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _showAddPhotoSheet,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pageBackgroundAlt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.brandBlue.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon Tambah Gambar
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 32,
                        color: AppColors.brandBlue,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Judul
                    Text(
                      'Tambahkan Gambar',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyDarkText,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Deskripsi
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Pilih media dari galeri, file, atau buka kamera',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tombol pilihan media responsif
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 10,
                      children: [
                        // Buka Kamera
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

                        // Pilih Galeri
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

                        // Pilih Media / File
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
                          color: AppColors.cardWhite,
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
                                  color: AppColors.navyDarkText,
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
                                color: AppColors.rewardAmberPastel,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '+$_missionXp XP',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.rewardAmberDark,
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
                                ? AppColors.brandBlue
                                : AppColors.slateBorder,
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
                        color: AppColors.brandBluePastel.withValues(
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
                          const Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: AppColors.brandBlue,
                          ),
                          Text(
                            '+Foto',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandBlue,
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
          color: AppColors.missionPurplePastel.withValues(alpha: 0.35),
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
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDarkText.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                  'METADATA PETUALANGAN',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (showBonusXp) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: InkWell(
                    onTap: () => _showInfoDialog(
                      'Bonus XP Aktif',
                      'Postingan ini memenuhi syarat bonus +$bonusXpAmount XP (sisa jatah hari ini: ${xpQuota.remainingToday}x).',
                      Icons.star_rounded,
                      AppColors.rewardAmber,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.rewardAmber,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Bonus XP • +$bonusXpAmount XP',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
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
                  color: AppColors.pageBackgroundAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.slateBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.rewardAmberPastel,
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
                                    color: AppColors.navyDarkText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_right_rounded,
                                size: 16,
                                color: AppColors.slateTextMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lencana verifikasi rute & bonus +$_missionXp XP',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextMuted,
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
                color: AppColors.pageBackgroundAlt,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.slateBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.brandBluePastel.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 19,
                      color: AppColors.brandBlue,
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
                                ? AppColors.navyDarkText
                                : AppColors.slateTextMuted,
                          ),
                        ),
                        if (_selectedSpot.isNotEmpty ||
                            _selectedLocation.isEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            _selectedSpot.isNotEmpty
                                ? _selectedSpot
                                : 'Ketuk untuk memilih destinasi atau mengetik lokasi',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextMuted,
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
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.brandBlue),
                    ),
                    child: Text(
                      _selectedLocation.isNotEmpty ? 'Ubah' : 'Pilih',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBlue,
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
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          disabledBackgroundColor: AppColors.brandBlue.withValues(alpha: 0.72),
          foregroundColor: AppColors.cardWhite,
          disabledForegroundColor: AppColors.cardWhite,
          elevation: _isPublishing ? 0 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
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
                _isPublishing
                    ? 'Mempublikasikan...'
                    : 'Publikasikan Postingan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 15,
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
      final queryParams = <String, dynamic>{'page': page, 'per_page': 15};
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
        final last = response['last_page'] is num
            ? (response['last_page'] as num).toInt()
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
              color: AppColors.slateDivider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Pilih Lokasi & Spot Petualangan',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.navyDarkText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Cari daerah, kota, atau destinasi mana saja',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('create-post-location-search'),
            controller: _searchController,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.navyDarkText,
            ),
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Cari kota, daerah, atau destinasi...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.slateTextMuted,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.brandBlue,
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear_rounded,
                        color: AppColors.slateTextMuted,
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
              fillColor: AppColors.pageBackgroundAlt,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.slateBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.brandBlue,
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
                side: const BorderSide(color: AppColors.slateBorder),
              ),
              leading: const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.brandBluePastel,
                child: Icon(
                  Icons.edit_location_alt_rounded,
                  size: 18,
                  color: AppColors.brandBlue,
                ),
              ),
              title: Text(
                'Gunakan "${_searchController.text.trim()}"',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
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
              color: AppColors.slateTextMuted,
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
          color: isSelected ? AppColors.brandBlue : AppColors.brandBluePastel,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isHistory ? Icons.history_rounded : Icons.travel_explore_rounded,
          color: isSelected ? AppColors.cardWhite : AppColors.brandBlue,
          size: 18,
        ),
      ),
      title: Text(
        place.name,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? AppColors.brandBlue : AppColors.navyDarkText,
        ),
      ),
      subtitle: place.subtitle.isNotEmpty
          ? Text(
              place.subtitle,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.slateTextMuted,
              ),
            )
          : null,
      trailing: isSelected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppColors.brandBlue,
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
          color: isSelected ? AppColors.brandBlue : AppColors.brandBluePastel,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.location_on_rounded,
          color: isSelected ? AppColors.cardWhite : AppColors.brandBlue,
          size: 18,
        ),
      ),
      title: Text(
        loc,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? AppColors.brandBlue : AppColors.navyDarkText,
        ),
      ),
      subtitle: Text(
        spot,
        style: GoogleFonts.poppins(
          fontSize: 11,
          color: AppColors.slateTextMuted,
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppColors.brandBlue,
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
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(strokeWidth: 2.5),
            SizedBox(height: 12),
            Text(
              'Memuat lokasi...',
              style: TextStyle(fontSize: 12, color: AppColors.slateTextMuted),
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
                color: AppColors.brandBlue,
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < history.length && i < 5; i++) {
        children.add(_buildGeoPlaceTile(history[i], isHistory: true));
        if (i < history.length - 1 && i < 4) {
          children.add(const Divider(height: 1, color: AppColors.slateBorder));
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
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.brandBlue,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Mencari daerah & tempat...',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextMuted,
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
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 18,
                  color: AppColors.slateTextMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pencarian lokasi gagal. Periksa koneksi internet.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.slateTextMuted,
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
                color: AppColors.slateTextMuted,
              ),
            ),
          ),
        );
      } else {
        for (var i = 0; i < _geoPlaces.length; i++) {
          children.add(_buildGeoPlaceTile(_geoPlaces[i], isHistory: false));
          if (i < _geoPlaces.length - 1) {
            children.add(
              const Divider(height: 1, color: AppColors.slateBorder),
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
              color: AppColors.slateTextMuted,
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
          children.add(const Divider(height: 1, color: AppColors.slateBorder));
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
                color: AppColors.navyDarkText,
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
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.slateTextMuted,
            ),
            const SizedBox(height: 8),
            Text(
              'Lokasi Tidak Ditemukan',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navyDarkText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ketik nama kota, kecamatan, atau destinasi lain',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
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
                color: AppColors.slateTextLight,
              ),
            ),
          ),
        ),
      );
    }

    return ListView(
      controller: _scrollController,
      children: children,
    );
  }
}
