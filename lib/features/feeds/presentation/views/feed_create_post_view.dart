import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_badge_providers.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_badge_attachment_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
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
  late bool _isMissionBonusEnabled;
  late String _selectedAudience;
  late String _selectedLocation;
  late String _selectedSpot;
  late String _destinationName;
  late String _missionTitle;
  late int _missionXp;
  late final List<String> _photos;
  late List<String> _suggestedHashtags;
  FeedBadgeAttachment? _selectedBadge;
  int _activePhotoIndex = 0;
  int _rotationTurns = 0;

  static const List<Map<String, dynamic>> _availableMissions = [
    {
      'destination': 'Danau Toba',
      'location': 'Danau Toba, Sumatera Utara',
      'spot': 'Spot: Bukit Holbung Samosir',
      'mission': 'Misi Selesai: Danau Toba',
      'quest': 'Quest: Eksplorasi Danau Toba',
      'xp': 150,
      'tag': '#DanauToba',
    },
    {
      'destination': 'Candi Borobudur',
      'location': 'Candi Borobudur, Magelang',
      'spot': 'Spot: Pintu Gerbang Utama & Stupa',
      'mission': 'Misi Selesai: Candi Borobudur',
      'quest': 'Quest: Eksplorasi Candi Borobudur',
      'xp': 150,
      'tag': '#Borobudur',
    },
    {
      'destination': 'Pantai Pink',
      'location': 'Pantai Pink, Lombok Timur',
      'spot': 'Spot: Tebing Tanjung Ringgit',
      'mission': 'Misi Selesai: Pantai Pink',
      'quest': 'Quest: Eksplorasi Pantai Pink',
      'xp': 120,
      'tag': '#PantaiPink',
    },
    {
      'destination': 'Kawah Ijen',
      'location': 'Kawah Ijen, Banyuwangi',
      'spot': 'Spot: Blue Fire & Kawah Asam',
      'mission': 'Misi Selesai: Kawah Ijen',
      'quest': 'Quest: Eksplorasi Kawah Ijen',
      'xp': 150,
      'tag': '#KawahIjen',
    },
    {
      'destination': 'Curug Lawe',
      'location': 'Curug Lawe, Semarang',
      'spot': 'Spot: Jembatan Romantis Air Terjun',
      'mission': 'Misi Selesai: Curug Lawe',
      'quest': 'Quest: Eksplorasi Curug Lawe',
      'xp': 100,
      'tag': '#CurugLawe',
    },
    {
      'destination': 'Candi Gedong Songo',
      'location': 'Candi Gedong Songo, Bandungan',
      'spot': 'Spot: Candi III Lereng Gunung Ungaran',
      'mission': 'Misi Selesai: Candi Gedong Songo',
      'quest': 'Quest: Eksplorasi Gedong Songo',
      'xp': 120,
      'tag': '#GedongSongo',
    },
    {
      'destination': 'Lawang Sewu',
      'location': 'Lawang Sewu, Semarang',
      'spot': 'Spot: Lorong Utama Pintu Seribu',
      'mission': 'Misi Selesai: Lawang Sewu',
      'quest': 'Quest: Eksplorasi Lawang Sewu',
      'xp': 100,
      'tag': '#LawangSewu',
    },
    {
      'destination': 'Kota Lama',
      'location': 'Kota Lama, Semarang',
      'spot': 'Spot: Gereja Blenduk & Titik Nol KM',
      'mission': 'Misi Selesai: Kota Lama',
      'quest': 'Quest: Eksplorasi Kota Lama',
      'xp': 100,
      'tag': '#KotaLama',
    },
    {
      'destination': 'Gunung Rinjani',
      'location': 'Gunung Rinjani, Lombok',
      'spot': 'Spot: Plawangan Sembalun & Segara Anak',
      'mission': 'Misi Selesai: Gunung Rinjani',
      'quest': 'Quest: Eksplorasi Gunung Rinjani',
      'xp': 200,
      'tag': '#GunungRinjani',
    },
    {
      'destination': 'Labuan Bajo',
      'location': 'Labuan Bajo, NTT',
      'spot': 'Spot: Puncak Pulau Padar',
      'mission': 'Misi Selesai: Labuan Bajo',
      'quest': 'Quest: Eksplorasi Labuan Bajo',
      'xp': 180,
      'tag': '#LabuanBajo',
    },
    {
      'destination': 'Raja Ampat',
      'location': 'Raja Ampat, Papua Barat',
      'spot': 'Spot: Pianemo Lookout',
      'mission': 'Misi Selesai: Raja Ampat',
      'quest': 'Quest: Eksplorasi Raja Ampat',
      'xp': 250,
      'tag': '#RajaAmpat',
    },
    {
      'destination': 'Gunung Bromo',
      'location': 'Gunung Bromo, Jawa Timur',
      'spot': 'Spot: Penanjakan 1 Sunrise View',
      'mission': 'Misi Selesai: Gunung Bromo',
      'quest': 'Quest: Eksplorasi Gunung Bromo',
      'xp': 150,
      'tag': '#GunungBromo',
    },
  ];

  final List<Map<String, String>> _availablePhotos = const [
    {
      'path': 'assets/images/destination_pantai_pink.png',
      'name': 'Pantai Pink, Lombok Timur',
    },
    {
      'path': 'assets/images/destination_borobudur.png',
      'name': 'Candi Borobudur, Magelang',
    },
    {
      'path': 'assets/images/destination_kawah_ijen.png',
      'name': 'Kawah Ijen, Banyuwangi',
    },
    {
      'path': 'assets/images/destination_curug_lawe.png',
      'name': 'Curug Lawe, Semarang',
    },
    {
      'path': 'assets/images/destination_gedong_songo.png',
      'name': 'Candi Gedong Songo, Bandungan',
    },
    {
      'path': 'assets/images/destination_kota_lama.png',
      'name': 'Kota Lama, Semarang',
    },
    {
      'path': 'assets/images/destination_lawang_sewu.png',
      'name': 'Lawang Sewu, Semarang',
    },
  ];

  final List<Map<String, String>> _allSpots = const [
    {
      'loc': 'Danau Toba, Sumatera Utara',
      'spot': 'Spot: Bukit Holbung Samosir',
    },
    {
      'loc': 'Pantai Pink, Lombok Timur',
      'spot': 'Spot: Tebing Tanjung Ringgit',
    },
    {
      'loc': 'Candi Borobudur, Magelang',
      'spot': 'Spot: Pintu Gerbang Utama & Stupa',
    },
    {'loc': 'Kawah Ijen, Banyuwangi', 'spot': 'Spot: Blue Fire & Kawah Asam'},
    {
      'loc': 'Curug Lawe, Semarang',
      'spot': 'Spot: Jembatan Romantis Air Terjun',
    },
    {
      'loc': 'Candi Gedong Songo, Bandungan',
      'spot': 'Spot: Candi III Lereng Gunung Ungaran',
    },
    {'loc': 'Lawang Sewu, Semarang', 'spot': 'Spot: Lorong Utama Pintu Seribu'},
    {
      'loc': 'Kota Lama, Semarang',
      'spot': 'Spot: Gereja Blenduk & Titik Nol KM',
    },
    {
      'loc': 'Gunung Rinjani, Lombok',
      'spot': 'Spot: Plawangan Sembalun & Segara Anak',
    },
    {'loc': 'Labuan Bajo, NTT', 'spot': 'Spot: Puncak Pulau Padar'},
    {'loc': 'Raja Ampat, Papua Barat', 'spot': 'Spot: Pianemo Lookout'},
    {
      'loc': 'Gunung Bromo, Jawa Timur',
      'spot': 'Spot: Penanjakan 1 Sunrise View',
    },
  ];

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController(
      text: widget.initialCaption ?? '',
    );
    _isMissionBonusEnabled = true;
    _selectedAudience = 'Publik';
    _selectedLocation = widget.initialLocation ?? 'Danau Toba, Sumatera Utara';
    _selectedSpot = widget.initialSpot ?? 'Spot: Bukit Holbung Samosir';
    _selectedBadge = widget.initialBadge;

    final badgeLocation = widget.initialBadge?.location ?? '';
    final badgeDestination = badgeLocation.isEmpty
        ? ''
        : _extractDestinationName(badgeLocation);
    final badgeMatched =
        widget.initialDestinationName == null &&
            widget.initialLocation == null &&
            badgeDestination.isNotEmpty
        ? _findMatchingMission(badgeDestination, badgeLocation)
        : null;

    final matched =
        badgeMatched ??
        _findMatchingMission(
          widget.initialDestinationName ??
              _extractDestinationName(_selectedLocation),
          _selectedLocation,
        );

    if (matched != null) {
      _destinationName = matched['destination'] as String;
      _missionTitle =
          widget.initialMissionName ?? (matched['mission'] as String);
      _missionXp = widget.initialXp ?? (matched['xp'] as int);
      if (widget.initialLocation == null) {
        _selectedLocation = matched['location'] as String;
      }
      if (widget.initialSpot == null) {
        _selectedSpot = matched['spot'] as String;
      }
    } else {
      _destinationName =
          widget.initialDestinationName ??
          _extractDestinationName(_selectedLocation);
      _missionTitle =
          widget.initialMissionName ?? 'Misi Selesai: $_destinationName';
      _missionXp = widget.initialXp ?? 150;
    }

    _photos = [
      if (widget.initialImagePath != null &&
          widget.initialImagePath!.isNotEmpty)
        widget.initialImagePath!
      else if (widget.initialBadge == null)
        'assets/images/feeds/feed_danau_toba.png',
    ];

    _updateHashtags();
  }

  Map<String, dynamic>? _findMatchingMission(String destName, String location) {
    final cleanDest = destName.toLowerCase();
    final cleanLoc = location.toLowerCase();

    for (final m in _availableMissions) {
      final mDest = (m['destination'] as String).toLowerCase();
      final mLoc = (m['location'] as String).toLowerCase();

      if (cleanDest.contains(mDest) || mDest.contains(cleanDest)) {
        return m;
      }
      if (cleanLoc.contains(mDest) ||
          cleanLoc.contains(mLoc) ||
          mLoc.contains(cleanLoc)) {
        return m;
      }
    }
    return null;
  }

  String _extractDestinationName(String location) {
    if (location.contains(',')) {
      return location.split(',').first.trim();
    }
    return location.trim();
  }

  void _updateHashtags() {
    final cleanTag = _destinationName.replaceAll(RegExp(r'[\s\-]+'), '');
    _suggestedHashtags = ['#ViajaQuest', '#$cleanTag', '#PetualangNusantara'];
  }

  void _showMissionSelectionSheet() {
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
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _availableMissions.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, color: AppColors.slateBorder),
                    itemBuilder: (context, index) {
                      final item = _availableMissions[index];
                      final isSelected = item['mission'] == _missionTitle;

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
                          item['mission'] as String,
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
                          '${item['location']} • +${item['xp']} XP',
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
                          setState(() {
                            _destinationName = item['destination'] as String;
                            _selectedLocation = item['location'] as String;
                            _selectedSpot = item['spot'] as String;
                            _missionTitle = item['mission'] as String;
                            _missionXp = item['xp'] as int;
                            _isMissionBonusEnabled = true;
                            _updateHashtags();
                          });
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

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _addHashtag(String tag) {
    final currentText = _captionController.text;
    if (currentText.contains(tag)) return;
    if (currentText.isEmpty) {
      _captionController.text = '$tag ';
    } else if (currentText.endsWith(' ')) {
      _captionController.text = '$currentText$tag ';
    } else {
      _captionController.text = '$currentText $tag ';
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

  void _changeLocation() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        String searchQuery = '';
        final searchController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredSpots = _allSpots.where((s) {
              final locMatches = s['loc']!.toLowerCase().contains(
                searchQuery.toLowerCase(),
              );
              final spotMatches = s['spot']!.toLowerCase().contains(
                searchQuery.toLowerCase(),
              );
              return locMatches || spotMatches;
            }).toList();

            return Container(
              height: MediaQuery.of(sheetContext).size.height * 0.75,
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 20,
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
                  const SizedBox(height: 12),
                  TextField(
                    controller: searchController,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.navyDarkText,
                    ),
                    onChanged: (val) {
                      setModalState(() => searchQuery = val);
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari destinasi atau spot...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.slateTextMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.brandBlue,
                        size: 20,
                      ),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear_rounded,
                                color: AppColors.slateTextMuted,
                                size: 18,
                              ),
                              onPressed: () {
                                searchController.clear();
                                setModalState(() => searchQuery = '');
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
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.slateBorder,
                        ),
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
                  const SizedBox(height: 12),
                  Expanded(
                    child: filteredSpots.isEmpty
                        ? Center(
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
                                  'Destinasi Tidak Ditemukan',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyDarkText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Coba cari dengan nama destinasi atau kota lain',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.slateTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: filteredSpots.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                              color: AppColors.slateBorder,
                            ),
                            itemBuilder: (context, index) {
                              final spot = filteredSpots[index];
                              final isSelected =
                                  spot['loc'] == _selectedLocation &&
                                  spot['spot'] == _selectedSpot;

                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.brandBlue
                                        : AppColors.brandBluePastel,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.location_on_rounded,
                                    color: isSelected
                                        ? AppColors.cardWhite
                                        : AppColors.brandBlue,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  spot['loc']!,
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
                                  spot['spot']!,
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
                                  setState(() {
                                    _selectedLocation = spot['loc']!;
                                    _selectedSpot = spot['spot']!;
                                    final matched = _findMatchingMission(
                                      _extractDestinationName(
                                        _selectedLocation,
                                      ),
                                      _selectedLocation,
                                    );
                                    if (matched != null) {
                                      _destinationName =
                                          matched['destination'] as String;
                                      _missionTitle =
                                          matched['mission'] as String;
                                      _missionXp = matched['xp'] as int;
                                    } else {
                                      _destinationName =
                                          _extractDestinationName(
                                            _selectedLocation,
                                          );
                                      _missionTitle =
                                          'Misi Selesai: $_destinationName';
                                      _missionXp = 150;
                                    }
                                    _updateHashtags();
                                  });
                                  Navigator.of(sheetContext).pop();
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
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
                'Pilih foto dari destinasi petualanganmu (Maksimal 4 foto)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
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
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.brandBluePastel.withValues(
                            alpha: 0.35,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.brandBlue.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.photo_camera_rounded,
                              size: 18,
                              color: AppColors.brandBlue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Kamera',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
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
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.successGreenPastel.withValues(
                            alpha: 0.35,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.successGreen.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.photo_library_rounded,
                              size: 18,
                              color: AppColors.successGreen,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Galeri HP',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.successGreen,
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
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _availablePhotos.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = _availablePhotos[index];
                    final alreadyAdded = _photos.contains(item['path']);

                    return InkWell(
                      onTap: alreadyAdded
                          ? null
                          : () {
                              setState(() {
                                _photos.add(item['path']!);
                                _activePhotoIndex = _photos.length - 1;
                                _rotationTurns = 0;
                              });
                              Navigator.of(sheetContext).pop();
                            },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 120,
                        decoration: BoxDecoration(
                          color: AppColors.pageBackgroundAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: alreadyAdded
                                ? AppColors.brandBlue
                                : AppColors.slateBorder,
                            width: alreadyAdded ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(13),
                              ),
                              child: Stack(
                                children: [
                                  Image.asset(
                                    item['path']!,
                                    width: 120,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                  if (alreadyAdded)
                                    Container(
                                      width: 120,
                                      height: 80,
                                      color: AppColors.navyDarkText.withValues(
                                        alpha: 0.45,
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.cardWhite,
                                        size: 24,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: Text(
                                item['name']!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navyDarkText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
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
    if (_photos.length <= 1 && _selectedBadge == null) {
      _showInfoDialog(
        'Foto Utama Wajib',
        'Postingan petualangan harus memuat minimal 1 foto agar rute dan lencana dapat diverifikasi.',
        Icons.info_outline_rounded,
        AppColors.brandBlue,
      );
      return;
    }

    setState(() {
      _photos.removeAt(_activePhotoIndex);
      if (_activePhotoIndex >= _photos.length) {
        _activePhotoIndex = _photos.isEmpty ? 0 : _photos.length - 1;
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
    setState(() => _isPublishing = true);
    final result = await ref
        .read(feedsViewModelProvider.notifier)
        .publishPost(
          caption: _captionController.text.trim().isEmpty
              ? defaultCaption
              : _captionController.text.trim(),
          location: '$_selectedLocation • $_selectedSpot',
          imagePath: _photos.isNotEmpty ? _photos[_activePhotoIndex] : '',
          images: _photos.isNotEmpty ? List<String>.from(_photos) : const [],
          hashtags: _suggestedHashtags,
          badge: badge,
          completedMission: _isMissionBonusEnabled
              ? CompletedMission(name: _missionTitle, xp: _missionXp)
              : null,
          missionId: widget.missionServerId,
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
                        Text(
                          profile.name,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyDarkText,
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _showInfoDialog(
                            'Peringkat WANDERER',
                            'Tingkat Penjelajah Aktif: WANDERER (Level 10-19). Kamu berhak atas bonus XP misi regional dan verifikasi jalur petualang.',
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
                              'WANDERER',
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
                    const SizedBox(height: 4),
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
                            color: AppColors.brandBlue.withValues(alpha: 0.2),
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
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showInfoDialog(
                  'Akurasi Titik GPS',
                  'Sinyal GPS Akurat (±4m). Koordinat terekam langsung di $_destinationName untuk verifikasi stempel petualang.',
                  Icons.gps_fixed_rounded,
                  AppColors.brandBlue,
                ),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.brandBlue.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.brandBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'GPS ±4m',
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
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _suggestedHashtags.map((tag) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => _addHashtag(tag),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.brandBlue.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandBlue,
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
          if (hasPhotos) ...[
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
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: InkWell(
                    onTap: () => _showInfoDialog(
                      'Quest $_destinationName',
                      'Misi Eksplorasi: $_destinationName. Mengunggah foto di $_selectedSpot memberikan bonus verifikasi jalur dan reward +$_missionXp XP.',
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
                              'Quest: Eksplorasi $_destinationName',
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
          ],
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
                      color: AppColors.brandBluePastel.withValues(alpha: 0.35),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'METADATA PETUALANGAN',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextMuted,
                  letterSpacing: 0.5,
                ),
              ),
              InkWell(
                onTap: () => _showInfoDialog(
                  'Bonus XP Aktif',
                  'Postingan ini memenuhi syarat bonus +150 XP karena jalur dan lokasi petualangan sesuai dengan waypoint misi aktif.',
                  Icons.star_rounded,
                  AppColors.rewardAmber,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: AppColors.rewardAmber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Bonus XP Aktif',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                    onChanged: (val) =>
                        setState(() => _isMissionBonusEnabled = val),
                  ),
                ],
              ),
            ),
          ),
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
                          _selectedLocation,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyDarkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _selectedSpot,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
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
                      'Ubah',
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
          foregroundColor: AppColors.cardWhite,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        onPressed: _publishPost,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.send_rounded,
              size: 18,
              color: AppColors.cardWhite,
            ),
            const SizedBox(width: 8),
            Text(
              'Publikasikan Postingan',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
