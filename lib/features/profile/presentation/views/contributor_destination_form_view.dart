import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/category_popup_selector.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_photo.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

/// How a day of the week is open.
enum _DayMode { unset, unknown, closed, open, allDay }

class _DayHours {
  _DayMode mode;
  TimeOfDay start;
  TimeOfDay end;

  _DayHours({
    this.mode = _DayMode.unknown,
    this.start = const TimeOfDay(hour: 8, minute: 0),
    this.end = const TimeOfDay(hour: 17, minute: 0),
  });

  _DayHours copy() => _DayHours(mode: mode, start: start, end: end);
}

class _GalleryPhoto {
  final String title;
  final String url;

  const _GalleryPhoto(this.title, this.url);
}

/// Photos besides the cover that a contributor may add.
const int _maxGalleryPhotos = 4;

class _PriceRow {
  String type;
  String days;
  final TextEditingController label;
  final TextEditingController amount;

  _PriceRow({
    this.type = 'entry',
    this.days = 'all',
    String label = '',
    String amount = '',
  }) : label = TextEditingController(text: label),
       amount = TextEditingController(text: amount);

  void dispose() {
    label.dispose();
    amount.dispose();
  }
}

class _TransportRow {
  String mode;
  final TextEditingController route;
  final TextEditingController stop;
  final TextEditingController walk;

  _TransportRow({
    this.mode = 'bus',
    String route = '',
    String stop = '',
    String walk = '',
  }) : route = TextEditingController(text: route),
       stop = TextEditingController(text: stop),
       walk = TextEditingController(text: walk);

  void dispose() {
    route.dispose();
    stop.dispose();
    walk.dispose();
  }
}

const _weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _weekdayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const _priceTypes = {
  'entry': 'Tiket masuk',
  'permit': 'Izin / simaksi',
  'parking_motor': 'Parkir motor',
  'parking_car': 'Parkir mobil',
  'guide': 'Pemandu',
  'other': 'Lainnya',
};
const _priceDays = {
  'all': 'Setiap hari',
  'weekday': 'Hari kerja',
  'weekend': 'Akhir pekan',
};
const _vehicles = ['walk', 'bicycle', 'motorbike', 'car', 'boat'];
const _transportModes = {
  'bus': 'Bus',
  'train': 'Kereta',
  'ferry': 'Kapal',
  'angkot': 'Angkot',
  'ojek': 'Ojek',
};
const _timezones = {
  'Asia/Jakarta': 'WIB',
  'Asia/Makassar': 'WITA',
  'Asia/Jayapura': 'WIT',
};
const _difficulties = ['Mudah', 'Sedang', 'Menantang', 'Ekstrem'];

/// Proposes a new destination, or changes to one the contributor has.
/// Everything a traveller needs is entered as structured data so the app
/// can tell open hours, filter prices and show how to get there.
class ContributorDestinationFormView extends ConsumerStatefulWidget {
  final ContributorDestinationEntry? entry;

  const ContributorDestinationFormView({super.key, this.entry});

  @override
  ConsumerState<ContributorDestinationFormView> createState() =>
      _ContributorDestinationFormViewState();
}

class _ContributorDestinationFormViewState
    extends ConsumerState<ContributorDestinationFormView> {
  final _formKey = GlobalKey<FormState>();
  final _coverKey = GlobalKey();
  final _nameKey = GlobalKey();
  final _categoryKey = GlobalKey();
  final _centerKey = GlobalKey();
  final _hoursKey = GlobalKey();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _province = TextEditingController();
  final _description = TextEditingController();
  final _checkInLabel = TextEditingController();
  final _hoursNote = TextEditingController();
  final _accessNote = TextEditingController();
  final _emergency = TextEditingController();
  final _bestTime = TextEditingController();
  final _visitDuration = TextEditingController();
  final _routeTime = TextEditingController();
  final _elevation = TextEditingController();
  final _newRule = TextEditingController();

  final Set<int> _categoryIds = {};
  String? _coverUrl;
  final List<_GalleryPhoto> _gallery = [];
  bool _coverMissing = false;
  bool _centerMissing = false;
  String? _hoursErrorText;
  LatLng? _center;
  LatLng? _checkIn;
  int _checkInRadius = 100;
  String _timezone = 'Asia/Jakarta';
  bool _sameEveryDay = true;
  _DayHours _everyDay = _DayHours();
  final List<_DayHours> _days = List.generate(7, (_) => _DayHours());
  final List<_PriceRow> _prices = [];
  final Set<String> _vehicleSet = {};
  final Set<String> _facilities = {};
  final List<_TransportRow> _transport = [];
  final List<String> _rules = [];
  String? _difficulty;
  bool _isUploading = false;
  bool _isSaving = false;
  bool _submitted = false;
  late final String _initialSnapshot;

  static double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('${value ?? ''}'.trim());
  }

  static int? _parseInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}'.trim());
  }

  static const double _maxCheckInDistanceMeters = 5000;

  bool get _isEdit => widget.entry?.destinationId != null;

  bool get _isEditingPending =>
      widget.entry?.isEditingPendingSubmission ?? false;

  bool get _isRejectedResubmit =>
      widget.entry?.status == DestinationEntryStatus.rejected;

  @override
  void initState() {
    super.initState();
    _loadEntry();
    _initialSnapshot = _snapshot();
  }

  /// Semua isian form jadi satu teks, untuk tahu apakah ada yang diubah.
  String _snapshot() {
    String day(_DayHours d) => '${d.mode.name}/${d.start}/${d.end}';
    return [
      for (final c in [
        _name,
        _address,
        _city,
        _province,
        _description,
        _checkInLabel,
        _hoursNote,
        _accessNote,
        _emergency,
        _bestTime,
        _visitDuration,
        _routeTime,
        _elevation,
        _newRule,
      ])
        c.text,
      _categoryIds.toList()..sort(),
      _coverUrl,
      _gallery.map((g) => g.url).toList(),
      _center,
      _checkIn,
      _checkInRadius,
      _timezone,
      _sameEveryDay,
      day(_everyDay),
      _days.map(day).toList(),
      for (final p in _prices)
        [p.type, p.days, p.label.text, p.amount.text],
      _vehicleSet.toList()..sort(),
      _facilities.toList()..sort(),
      for (final t in _transport)
        [t.mode, t.route.text, t.stop.text, t.walk.text],
      _rules,
      _difficulty,
    ].join('|');
  }

  void _loadEntry() {
    final fields = widget.entry?.fields ?? const <String, dynamic>{};
    _name.text = fields['name']?.toString() ?? '';
    _address.text = fields['address']?.toString() ?? '';
    _city.text = fields['city']?.toString() ?? '';
    _province.text = fields['province']?.toString() ?? '';
    _description.text = fields['description']?.toString() ?? '';
    final categoryIds = fields['category_ids'];
    if (categoryIds is List) {
      _categoryIds.addAll(
        categoryIds.map((id) => int.tryParse('$id')).whereType<int>(),
      );
    }
    final categories = fields['categories'];
    if (categories is List) {
      _categoryIds.addAll(
        categories
            .whereType<Map>()
            .map((category) => int.tryParse('${category['id']}'))
            .whereType<int>(),
      );
    }
    final primaryCategoryId = int.tryParse('${fields['category_id'] ?? ''}');
    if (primaryCategoryId != null) _categoryIds.add(primaryCategoryId);
    _coverUrl = fields['cover_image_url']?.toString();
    final spots = fields['visual_spots'];
    if (spots is List) {
      for (final spot in spots) {
        if (spot is! Map) continue;
        final url = spot['image_url']?.toString() ?? '';
        if (url.isEmpty) continue;
        _gallery.add(
          _GalleryPhoto(spot['title']?.toString() ?? '', url),
        );
      }
    }
    final lat = _parseDouble(fields['latitude']);
    final lng = _parseDouble(fields['longitude']);
    if (lat != null && lng != null) _center = LatLng(lat, lng);
    final cLat = _parseDouble(fields['checkin_latitude']);
    final cLng = _parseDouble(fields['checkin_longitude']);
    if (cLat != null && cLng != null) _checkIn = LatLng(cLat, cLng);
    _checkInRadius = _parseInt(fields['checkin_radius_m']) ?? 100;
    _checkInLabel.text = fields['checkin_label']?.toString() ?? '';

    final info = DestinationInfo.fromJson(fields);
    _timezone = _timezones.containsKey(info.timezone)
        ? info.timezone
        : 'Asia/Jakarta';
    _hoursNote.text = info.hoursNote ?? '';
    _loadSchedule(info.schedule);
    for (final price in info.prices ?? const <PriceItem>[]) {
      _prices.add(
        _PriceRow(
          type: _priceTypes.containsKey(price.type) ? price.type : 'other',
          days: _priceDays.containsKey(price.days) ? price.days : 'all',
          label: price.label,
          amount: '${price.amount}',
        ),
      );
    }
    final access = info.access;
    if (access != null) {
      _vehicleSet.addAll(access.vehicles.where(_vehicles.contains));
      for (final option in access.publicTransport) {
        _transport.add(
          _TransportRow(
            mode: _transportModes.containsKey(option.mode)
                ? option.mode
                : 'bus',
            route: option.route ?? '',
            stop: option.stop ?? '',
            walk: option.walkMinutes?.toString() ?? '',
          ),
        );
      }
      _accessNote.text = access.note ?? '';
    }
    if (!_isEdit &&
        !_isEditingPending &&
        !_isRejectedResubmit &&
        info.schedule == null) {
      _everyDay = _DayHours(mode: _DayMode.unset);
      for (var i = 0; i < 7; i++) {
        _days[i] = _DayHours(mode: _DayMode.unset);
      }
    }
    _rules.addAll(info.safetyRules);
    final facilities = fields['facilities'];
    if (facilities is List) {
      _facilities.addAll(
        facilities.map((e) => e.toString().trim()).where((e) => e.isNotEmpty),
      );
    }
    _emergency.text = info.emergencyContact ?? '';
    _bestTime.text = info.bestTime ?? '';
    _visitDuration.text = info.visitDurationMinutes?.toString() ?? '';
    _routeTime.text = info.routeTime ?? '';
    _elevation.text = info.elevationMeters?.toString() ?? '';
    _difficulty = _difficulties.contains(info.difficulty)
        ? info.difficulty
        : null;
  }

  void _loadSchedule(WeeklySchedule? schedule) {
    if (schedule == null) return;
    _DayHours fromRanges(List<TimeRange>? ranges) {
      if (ranges == null) return _DayHours();
      if (ranges.isEmpty) return _DayHours(mode: _DayMode.closed);
      final first = ranges.first;
      if (first.isAllDay) return _DayHours(mode: _DayMode.allDay);
      return _DayHours(
        mode: _DayMode.open,
        start: TimeOfDay(
          hour: first.startMinutes ~/ 60,
          minute: first.startMinutes % 60,
        ),
        end: TimeOfDay(
          hour: (first.endMinutes ~/ 60).clamp(0, 23),
          minute: first.endMinutes >= 1440 ? 59 : first.endMinutes % 60,
        ),
      );
    }

    _sameEveryDay = schedule.isSameEveryDay;
    if (_sameEveryDay) {
      _everyDay = fromRanges(schedule.rangesOn(1));
    } else {
      _sameEveryDay = false;
      for (var day = 1; day <= 7; day++) {
        _days[day - 1] = fromRanges(schedule.rangesOn(day));
      }
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _address,
      _city,
      _province,
      _description,
      _checkInLabel,
      _hoursNote,
      _accessNote,
      _emergency,
      _bestTime,
      _visitDuration,
      _routeTime,
      _elevation,
      _newRule,
    ]) {
      controller.dispose();
    }
    for (final row in _prices) {
      row.dispose();
    }
    for (final row in _transport) {
      row.dispose();
    }
    super.dispose();
  }

  String _clock(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  List<List<String>>? _rangesFor(_DayHours day) {
    switch (day.mode) {
      case _DayMode.unset:
      case _DayMode.unknown:
        return null;
      case _DayMode.closed:
        return const [];
      case _DayMode.allDay:
        return const [
          ['00:00', '24:00'],
        ];
      case _DayMode.open:
        return [
          [_clock(day.start), _clock(day.end)],
        ];
    }
  }

  /// Opening hours in the server's shape; null when nothing is known.
  Map<String, dynamic>? _openingHours() {
    final result = <String, dynamic>{};
    for (var index = 0; index < 7; index++) {
      final ranges = _rangesFor(_sameEveryDay ? _everyDay : _days[index]);
      if (ranges != null) result[_weekdayKeys[index]] = ranges;
    }
    return result.isEmpty ? null : result;
  }

  String? _hoursError() {
    final days = _sameEveryDay ? [_everyDay] : _days;
    if (days.any((day) => day.mode == _DayMode.unset)) {
      return 'Isi jam buka: pilih Buka, 24 jam, Tutup, atau Belum tahu.';
    }
    for (final day in days) {
      if (day.mode != _DayMode.open) continue;
      final start = day.start.hour * 60 + day.start.minute;
      final end = day.end.hour * 60 + day.end.minute;
      if (start >= end) return 'Jam tutup harus setelah jam buka.';
    }
    return null;
  }

  Map<String, dynamic> _fields() {
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final prices = [
      for (final row in _prices)
        if (row.label.text.trim().isNotEmpty &&
            int.tryParse(row.amount.text.trim()) != null)
          {
            'type': row.type,
            'label': row.label.text.trim(),
            'amount': int.parse(row.amount.text.trim()),
            'days': row.days,
          },
    ];
    final transport = [
      for (final row in _transport)
        {
          'mode': row.mode,
          'route': text(row.route),
          'stop': text(row.stop),
          'walk_minutes': int.tryParse(row.walk.text.trim()),
        },
    ];
    final hasAccess =
        _vehicleSet.isNotEmpty ||
        transport.isNotEmpty ||
        text(_accessNote) != null;
    return {
      // Keep category_id for older server consumers; category_ids is the
      // authoritative multi-category contract used by the web editor too.
      'category_id': _categoryIds.firstOrNull,
      'category_ids': _categoryIds.toList(),
      'name': _name.text.trim(),
      'address': text(_address),
      'city': text(_city),
      'province': text(_province),
      'description': text(_description),
      'facilities': _facilities.isEmpty ? null : _facilities.toList(),
      'cover_image_url': _coverUrl,
      'visual_spots': [
        for (var i = 0; i < _gallery.length; i++)
          {
            'title': _gallery[i].title.isEmpty
                ? 'Foto galeri ${i + 1}'
                : _gallery[i].title,
            'image_url': _gallery[i].url,
          },
      ],
      'latitude': _center!.latitude,
      'longitude': _center!.longitude,
      'checkin_latitude': _checkIn?.latitude,
      'checkin_longitude': _checkIn?.longitude,
      'checkin_radius_m': _checkInRadius,
      'checkin_label': text(_checkInLabel),
      'timezone': _timezone,
      'opening_hours': _openingHours(),
      'hours_note': text(_hoursNote),
      'ticket_prices': prices.isEmpty ? null : prices,
      'access': hasAccess
          ? {
              'vehicles': _vehicleSet.toList(),
              'public_transport': transport,
              'note': text(_accessNote),
            }
          : null,
      'safety_rules': _rules.isEmpty ? null : _rules,
      'emergency_contact': text(_emergency),
      'best_time': text(_bestTime),
      'visit_duration_minutes': int.tryParse(_visitDuration.text.trim()),
      'difficulty': _difficulty,
      'estimated_time': text(_routeTime),
      'elevation': int.tryParse(_elevation.text.trim()),
    };
  }

  /// Checks type and size, then uploads. Returns the stored URL, or null
  /// after showing why the photo was refused.
  Future<String?> _uploadPhoto(String path) async {
    final problem = validateContributorPhoto(
      path: path,
      bytes: await contributorPhotoBytes(path),
    );
    if (problem != null) {
      if (mounted) showContributorSnack(context, problem);
      return null;
    }
    final (url, error) = await ref
        .read(contributorViewModelProvider.notifier)
        .uploadImage(path);
    if (error != null && mounted) showContributorSnack(context, error);
    return url;
  }

  Future<void> _pickCover() async {
    final files = await pickContributorPhotos(
      context: context,
      title: 'Unggah Foto Sampul',
    );
    if (files.isEmpty || !mounted) return;
    setState(() => _isUploading = true);
    final url = await _uploadPhoto(files.first.path);
    if (!mounted) return;
    setState(() {
      _isUploading = false;
      if (url != null) {
        _coverUrl = url;
        _coverMissing = false;
      }
    });
  }

  Future<void> _addGalleryPhotos() async {
    final room = _maxGalleryPhotos - _gallery.length;
    if (room <= 0) return;
    final files = await pickContributorPhotos(
      context: context,
      limit: room,
      title: 'Tambah Foto Galeri',
    );
    if (files.isEmpty || !mounted) return;
    setState(() => _isUploading = true);
    for (final file in files.take(room)) {
      final url = await _uploadPhoto(file.path);
      if (!mounted) return;
      if (url != null) setState(() => _gallery.add(_GalleryPhoto('', url)));
    }
    if (mounted) setState(() => _isUploading = false);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final formValid = _formKey.currentState?.validate() ?? false;
    final coverMissing = _coverUrl == null || _coverUrl!.isEmpty;
    final centerMissing = _center == null;
    final hoursErr = _hoursError();

    if (!formValid ||
        coverMissing ||
        _categoryIds.isEmpty ||
        centerMissing ||
        hoursErr != null) {
      setState(() {
        _coverMissing = coverMissing;
        _centerMissing = centerMissing;
        _hoursErrorText = hoursErr;
      });
      final GlobalKey? firstErrorKey = coverMissing
          ? _coverKey
          : _name.text.trim().isEmpty
          ? _nameKey
          : _categoryIds.isEmpty
          ? _categoryKey
          : centerMissing
          ? _centerKey
          : hoursErr != null
          ? _hoursKey
          : null;
      if (firstErrorKey != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final target = firstErrorKey.currentContext;
          if (target != null) {
            Scrollable.ensureVisible(
              target,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              alignment: 0.1,
            );
          }
        });
      }
      return;
    }
    final center = _center;
    final checkIn = _checkIn;
    if (center != null && checkIn != null) {
      final distanceMeters = const Distance().as(
        LengthUnit.Meter,
        center,
        checkIn,
      );
      if (distanceMeters > _maxCheckInDistanceMeters) {
        showContributorSnack(
          context,
          'Titik check-in maksimal berjarak 5 km dari titik destinasi.',
        );
        return;
      }
    }
    setState(() {
      _coverMissing = false;
      _centerMissing = false;
      _hoursErrorText = null;
      _isSaving = true;
    });
    final notifier = ref.read(contributorViewModelProvider.notifier);
    final error = _isEditingPending
        ? await notifier.updateSubmission(
            widget.entry!.submissionId!,
            _fields(),
          )
        : await notifier.proposeDestination(
            _fields(),
            destinationId: widget.entry?.destinationId,
          );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    final isAdmin = canAccessAdminMenu(
      session: ref.read(sessionProvider).value,
      profileIsAdmin: ref.read(profileViewModelProvider).userProfile.isAdmin,
      profileId: ref.read(profileViewModelProvider).userProfile.id,
    );
    showContributorSnack(
      context,
      _isEditingPending
          ? 'Pengajuan diperbarui. Admin akan meninjau versi terbaru.'
          : (isAdmin
                ? (_isEdit
                      ? 'Perubahan destinasi disimpan dan diperbarui di peta.'
                      : 'Destinasi diterbitkan dan langsung tampil di peta.')
                : (_isEdit
                      ? 'Perubahan dikirim. Admin meninjaunya sebelum tampil.'
                      : 'Destinasi diajukan. Admin meninjaunya sebelum tampil.')),
    );
    AppNav.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(
      contributorViewModelProvider.select((s) => s.categories),
    );
    final isAdmin = canAccessAdminMenu(
      session: ref.watch(sessionProvider).value,
      profileIsAdmin: ref.watch(
        profileViewModelProvider.select((s) => s.userProfile.isAdmin),
      ),
      profileId: ref.watch(
        profileViewModelProvider.select((s) => s.userProfile.id),
      ),
    );
    final availableFacilities = ref.watch(
      contributorViewModelProvider.select((s) => s.facilities),
    );
    return DiscardChangesGuard(
      hasChanges: () => _snapshot() != _initialSnapshot,
      child: ContributorScaffold(
      title: _isEditingPending
          ? 'Edit Pengajuan'
          : (_isEdit
                ? (isAdmin ? 'Edit Destinasi' : 'Ajukan Perubahan')
                : (isAdmin ? 'Tambah Destinasi' : 'Ajukan Destinasi')),
      bottomBar: ContributorBottomBar(
        child: ContributorPrimaryButton(
          key: const ValueKey('destination-submit-button'),
          label: _isEditingPending
              ? 'Simpan Perubahan Pengajuan'
              : (isAdmin
                    ? (_isEdit ? 'Simpan Perubahan' : 'Terbitkan Destinasi')
                    : 'Kirim untuk Ditinjau'),
          icon: Icons.send_rounded,
          isBusy: _isSaving,
          onPressed: _submit,
        ),
      ),
      body: Form(
        key: _formKey,
        // Setelah sekali dikirim, pesan merah ikut hilang saat diisi.
        autovalidateMode: _submitted
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveLayout.horizontalPadding(context),
            vertical: 16,
          ),
          child: ResponsiveCenter(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.entry?.reviewNotes != null) ...[
                ContributorReviewNote(note: widget.entry!.reviewNotes!),
                const SizedBox(height: 12),
              ],
              _basicsSection(categories),
              const SizedBox(height: 14),
              _locationSection(),
              const SizedBox(height: 14),
              _hoursSection(),
              const SizedBox(height: 14),
              _pricesSection(),
              const SizedBox(height: 14),
              _accessSection(),
              const SizedBox(height: 14),
              _facilitiesSection(availableFacilities),
              const SizedBox(height: 14),
              _safetySection(),
              const SizedBox(height: 14),
              _routeSection(),
              const SizedBox(height: 24),
            ],
          ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _basicsSection(List<DestinationCategory> categories) {
    final cover = _coverUrl;
    return ContributorSectionCard(
      title: 'Informasi Utama',
      icon: Icons.landscape_rounded,
      children: [
        KeyedSubtree(
          key: _coverKey,
          child: Material(
            color: context.subtleBg,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('destination-cover-picker'),
              borderRadius: BorderRadius.circular(14),
              onTap: _isUploading ? null : _pickCover,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _coverMissing
                        ? AppColors.badgeRed
                        : context.borderColor,
                  ),
                ),
                child: _isUploading
                    ? const Center(child: CircularProgressIndicator())
                    : cover == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 32,
                            color: context.brandColor,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Unggah foto sampul (wajib, maks 5 MB)',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : Image(
                        image: destinationImageProvider(cover),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),
        ),
        if (_coverMissing)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Unggah foto sampul destinasi.',
              key: const ValueKey('destination-cover-error'),
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.badgeRed,
              ),
            ),
          ),
        const SizedBox(height: 12),
        _galleryPicker(),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: _nameKey,
          child: ContributorTextField(
            fieldKey: const ValueKey('destination-name-field'),
            controller: _name,
            label: 'Nama destinasi',
            hint: 'Contoh: Lawang Sewu',
            validator: requiredField('Nama destinasi'),
          ),
        ),
        Text(
          'Kategori',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: _categoryKey,
          child: FormField<List<int>>(
            key: ValueKey('destination-category-field-${categories.length}'),
            initialValue: [
              for (final category in categories)
                if (_categoryIds.contains(category.id)) category.id,
            ],
            validator: (value) =>
                value == null || value.isEmpty
                    ? 'Pilih minimal satu kategori destinasi.'
                    : null,
            builder: (field) => CategoryPopupSelector<int>(
              options: [
                for (final category in categories)
                  CategoryPopupOption(
                    value: category.id,
                    label: category.name,
                    icon: category.icon,
                    hexColor: category.hexColor,
                  ),
              ],
              selectedValues: field.value ?? const [],
              allLabel: 'Pilih kategori',
              multiSelect: true,
              errorText: field.errorText,
              onChanged: (values) {
                field.didChange(values);
                setState(() {
                  _categoryIds
                    ..clear()
                    ..addAll(values);
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        ContributorTextField(
          controller: _address,
          label: 'Alamat',
          hint: 'Jalan, desa, kecamatan',
        ),
        Row(
          children: [
            Expanded(
              child: ContributorTextField(
                controller: _city,
                label: 'Kota/Kabupaten',
                hint: 'Semarang',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ContributorTextField(
                controller: _province,
                label: 'Provinsi',
                hint: 'Jawa Tengah',
              ),
            ),
          ],
        ),
        ContributorTextField(
          controller: _description,
          label: 'Deskripsi',
          hint: 'Apa yang membuat tempat ini layak dikunjungi',
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _galleryPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Galeri foto (maks $_maxGalleryPhotos)',
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final photo in _gallery)
              Stack(
                key: ObjectKey(photo),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image(
                      image: destinationImageProvider(photo.url),
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: InkWell(
                      onTap: () => setState(() => _gallery.remove(photo)),
                      child: const CircleAvatar(
                        radius: 11,
                        backgroundColor: AppColors.badgeRed,
                        child: Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            if (_gallery.length < _maxGalleryPhotos)
              InkWell(
                key: const ValueKey('destination-gallery-add'),
                onTap: _isUploading ? null : _addGalleryPhotos,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: context.subtleBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: _isUploading
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Icon(
                          Icons.add_photo_alternate_outlined,
                          color: context.brandColor,
                        ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _locationSection() {
    return ContributorSectionCard(
      title: 'Lokasi & Titik Check-in',
      icon: Icons.place_rounded,
      subtitle:
          'Titik check-in sebaiknya di gerbang, loket, atau basecamp yang '
          'bisa didatangi penjelajah. Bila kosong, titik destinasi yang dipakai.',
      children: [
        Text(
          'Titik destinasi',
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: _centerKey,
          child: ContributorLocationPicker(
            key: const ValueKey('destination-center-picker'),
            title: 'Titik destinasi',
            selected: _center,
            hasError: _centerMissing,
            onPicked: (point) => setState(() {
              _center = point;
              _centerMissing = false;
            }),
          ),
        ),
        if (_centerMissing)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Taruh titik destinasi di peta.',
              key: const ValueKey('destination-center-error'),
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.badgeRed,
              ),
            ),
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                'Titik check-in',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (_checkIn != null)
              TextButton(
                onPressed: () => setState(() => _checkIn = null),
                child: const Text('Hapus titik'),
              ),
          ],
        ),
        ContributorLocationPicker(
          key: const ValueKey('destination-checkin-picker'),
          title: 'Titik check-in',
          selected: _checkIn,
          initialCenter: _center,
          otherPoints: [?_center],
          radiusMeters: _checkInRadius,
          onPicked: (point) => setState(() => _checkIn = point),
        ),
        const SizedBox(height: 10),
        Text(
          'Radius check-in: $_checkInRadius m',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        Slider(
          value: _checkInRadius.toDouble(),
          min: 20,
          max: 300,
          divisions: 28,
          label: '$_checkInRadius m',
          onChanged: (value) => setState(() => _checkInRadius = value.round()),
        ),
        ContributorTextField(
          controller: _checkInLabel,
          label: 'Nama titik check-in',
          hint: 'Contoh: Loket utama',
        ),
      ],
    );
  }

  Widget _dayEditor(String label, _DayHours day, ValueChanged<_DayHours> set) {
    Future<void> pick(bool isStart) async {
      final picked = await showTimePicker(
        context: context,
        initialTime: isStart ? day.start : day.end,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );
      if (picked == null) return;
      final next = day.copy();
      if (isStart) {
        next.start = picked;
      } else {
        next.end = picked;
      }
      set(next);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (mode, text) in const [
                (_DayMode.open, 'Buka'),
                (_DayMode.allDay, '24 jam'),
                (_DayMode.closed, 'Tutup'),
                (_DayMode.unknown, 'Belum tahu'),
              ])
                ChoiceChip(
                  label: Text(text),
                  selected: day.mode == mode,
                  labelStyle: GoogleFonts.poppins(fontSize: 11),
                  onSelected: (_) => set(day.copy()..mode = mode),
                ),
            ],
          ),
          if (day.mode == _DayMode.open) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pick(true),
                    icon: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text('Buka ${_clock(day.start)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pick(false),
                    icon: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text('Tutup ${_clock(day.end)}'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _hoursSection() {
    return KeyedSubtree(
      key: _hoursKey,
      child: ContributorSectionCard(
        title: 'Jam Buka',
        icon: Icons.schedule_rounded,
        subtitle:
            'Dipakai app untuk status Buka/Tutup dan peringatan tiba saat tutup.',
        children: [
          Text('Zona waktu', style: GoogleFonts.poppins(fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final entry in _timezones.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: _timezone == entry.key,
                  onSelected: (_) => setState(() => _timezone = entry.key),
                ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Jam sama setiap hari',
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
              ),
              Switch(
                key: const ValueKey('destination-same-hours-switch'),
                value: _sameEveryDay,
                onChanged: (value) => setState(() {
                  _sameEveryDay = value;
                  if (!value) {
                    for (var i = 0; i < 7; i++) {
                      _days[i] = _everyDay.copy();
                    }
                  }
                  if (_hoursErrorText != null) _hoursErrorText = _hoursError();
                }),
              ),
            ],
          ),
          if (_sameEveryDay)
            _dayEditor(
              'Setiap hari',
              _everyDay,
              (day) => setState(() {
                _everyDay = day;
                if (_hoursErrorText != null) _hoursErrorText = _hoursError();
              }),
            )
          else
            for (var i = 0; i < 7; i++)
              _dayEditor(
                _weekdayNames[i],
                _days[i],
                (day) => setState(() {
                  _days[i] = day;
                  if (_hoursErrorText != null) _hoursErrorText = _hoursError();
                }),
              ),
          if (_hoursErrorText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _hoursErrorText!,
                key: const ValueKey('destination-hours-error'),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.badgeRed,
                ),
              ),
            ),
          ContributorTextField(
            controller: _hoursNote,
            label: 'Catatan jam (opsional)',
            hint: 'Contoh: Pendakian ditutup saat cuaca buruk',
          ),
        ],
      ),
    );
  }

  Widget _pricesSection() {
    return ContributorSectionCard(
      title: 'Biaya',
      icon: Icons.payments_outlined,
      subtitle: 'Isi tiket masuk 0 bila gratis. Kosongkan bila belum tahu, jangan menebak.',
      children: [
        for (var i = 0; i < _prices.length; i++) _priceRow(i),
        OutlinedButton.icon(
          key: const ValueKey('destination-add-price'),
          onPressed: () => setState(() => _prices.add(_PriceRow())),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Tambah biaya'),
        ),
      ],
    );
  }

  Widget _priceRow(int index) {
    final row = _prices[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: row.type,
                  isExpanded: true,
                  decoration: contributorInputDecoration('Jenis'),
                  items: [
                    for (final entry in _priceTypes.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    row.type = value ?? 'entry';
                    if (row.label.text.isEmpty) {
                      row.label.text = _priceTypes[row.type]!;
                    }
                  }),
                ),
              ),
              IconButton(
                tooltip: 'Hapus biaya',
                onPressed: () => setState(() {
                  _prices.removeAt(index).dispose();
                }),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.badgeRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: row.label,
            decoration: contributorInputDecoration('Keterangan, mis. Dewasa'),
            validator: requiredField('Keterangan biaya'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: row.amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: contributorInputDecoration('Jumlah')
                      .copyWith(prefixText: 'Rp '),
                  validator: requiredField('Jumlah'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: row.days,
                  isExpanded: true,
                  decoration: contributorInputDecoration('Berlaku'),
                  items: [
                    for (final entry in _priceDays.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => row.days = value ?? 'all'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _accessSection() {
    return ContributorSectionCard(
      title: 'Cara ke Sana',
      icon: Icons.directions_bus_rounded,
      subtitle: 'Bantu traveler hemat: kendaraan yang bisa masuk dan angkutan umum terdekat.',
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final vehicle in _vehicles)
              FilterChip(
                label: Text(AccessInfo.vehicleLabel(vehicle)),
                selected: _vehicleSet.contains(vehicle),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _vehicleSet.add(vehicle);
                  } else {
                    _vehicleSet.remove(vehicle);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _transport.length; i++) _transportRow(i),
        OutlinedButton.icon(
          onPressed: () => setState(() => _transport.add(_TransportRow())),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Tambah angkutan umum'),
        ),
        const SizedBox(height: 10),
        ContributorTextField(
          controller: _accessNote,
          label: 'Catatan akses (opsional)',
          hint: 'Contoh: Parkir di sisi timur, masuk lewat Jl. Pemuda',
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _facilitiesSection(List<String> availableFacilities) {
    final options = <String>{...availableFacilities, ..._facilities}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return ContributorSectionCard(
      title: 'Fasilitas',
      icon: Icons.deck_rounded,
      subtitle: 'Pilih fasilitas yang tersedia di destinasi ini.',
      children: [
        if (options.isEmpty)
          Text(
            'Daftar fasilitas belum tersedia.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: context.textSecondary,
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final facility in options)
                FilterChip(
                  label: Text(facility),
                  selected: _facilities.contains(facility),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _facilities.add(facility);
                    } else {
                      _facilities.remove(facility);
                    }
                  }),
                ),
            ],
          ),
      ],
    );
  }

  Widget _transportRow(int index) {
    final row = _transport[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: row.mode,
                  isExpanded: true,
                  decoration: contributorInputDecoration('Moda'),
                  items: [
                    for (final entry in _transportModes.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => row.mode = value ?? 'bus'),
                ),
              ),
              IconButton(
                tooltip: 'Hapus angkutan',
                onPressed: () => setState(() {
                  _transport.removeAt(index).dispose();
                }),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.badgeRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: row.route,
            decoration: contributorInputDecoration('Rute, mis. BRT Koridor 1'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: row.stop,
                  decoration: contributorInputDecoration('Turun di halte'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: row.walk,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: contributorInputDecoration('Jalan (mnt)'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _safetySection() {
    return ContributorSectionCard(
      title: 'Keselamatan & Aturan',
      icon: Icons.shield_outlined,
      children: [
        for (var i = 0; i < _rules.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: context.isDarkMode
                  ? AppColors.rewardAmber
                  : AppColors.rewardAmberText,
            ),
            title: Text(_rules[i], style: GoogleFonts.poppins(fontSize: 12)),
            trailing: IconButton(
              tooltip: 'Hapus aturan',
              onPressed: () => setState(() => _rules.removeAt(i)),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ),
        if (_rules.length < 10)
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const ValueKey('destination-rule-field'),
                  controller: _newRule,
                  decoration: contributorInputDecoration(
                    'Contoh: Dilarang membawa makanan ke dalam gedung',
                  ),
                  onFieldSubmitted: (_) => _addRule(),
                ),
              ),
              IconButton(
                tooltip: 'Tambah aturan',
                onPressed: _addRule,
                icon: Icon(
                  Icons.add_circle_rounded,
                  color: context.brandColor,
                ),
              ),
            ],
          ),
        const SizedBox(height: 12),
        ContributorTextField(
          controller: _emergency,
          label: 'Kontak darurat (opsional)',
          hint: 'Nomor pos jaga atau basecamp',
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }

  void _addRule() {
    final rule = _newRule.text.trim();
    if (rule.isEmpty || _rules.length >= 10) return;
    setState(() {
      _rules.add(rule);
      _newRule.clear();
    });
  }

  Widget _routeSection() {
    return ContributorSectionCard(
      title: 'Rencana Kunjungan',
      icon: Icons.hiking_rounded,
      children: [
        ContributorTextField(
          controller: _bestTime,
          label: 'Waktu terbaik (opsional)',
          hint: 'Contoh: 05.30–08.00 untuk sunrise',
        ),
        ContributorTextField(
          controller: _visitDuration,
          label: 'Lama di lokasi, menit (opsional)',
          hint: 'Contoh: 90',
          keyboardType: TextInputType.number,
        ),
        Text(
          'Tingkat kesulitan (opsional)',
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final difficulty in _difficulties)
              ChoiceChip(
                label: Text(difficulty),
                selected: _difficulty == difficulty,
                onSelected: (selected) =>
                    setState(() => _difficulty = selected ? difficulty : null),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ContributorTextField(
                controller: _routeTime,
                label: 'Waktu tempuh rute',
                hint: '3-4 Jam',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ContributorTextField(
                controller: _elevation,
                label: 'Elevasi (mdpl)',
                hint: '1803',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
