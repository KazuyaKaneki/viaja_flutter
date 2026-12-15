import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_photo.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Same limits the server checks, so the form can say what is wrong
/// before sending.
const int eventMaxSpreadKm = 100;
const int eventMaxDurationDays = 30;
const int eventMaxPosts = 10;

/// Largest distance from the posts' centre to any post, in km.
double eventSpreadKm(List<LatLng> points) {
  if (points.length < 2) return 0;
  final centre = LatLng(
    points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length,
    points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length,
  );
  const distance = Distance();
  return points
      .map((p) => distance.as(LengthUnit.Meter, centre, p) / 1000)
      .reduce((a, b) => a > b ? a : b);
}

class _PostRow {
  final DestinationOption destination;
  final TextEditingController clue;
  final TextEditingController code;
  final TextEditingController points;

  _PostRow(
    this.destination, {
    String clue = '',
    String code = '',
    int points = 50,
  }) : clue = TextEditingController(text: clue),
       code = TextEditingController(text: code),
       points = TextEditingController(text: '$points');

  void dispose() {
    clue.dispose();
    code.dispose();
    points.dispose();
  }

  ContributorEventPost toPost() => ContributorEventPost(
    destinationId: destination.id,
    destinationName: destination.name,
    region: destination.region,
    latitude: destination.latitude,
    longitude: destination.longitude,
    keyClue: clue.text.trim(),
    code: code.text.trim(),
    points: int.tryParse(points.text.trim()) ?? 50,
  );
}

/// Proposes a code-hunt event across nearby destinations, or changes a
/// proposal that is not published yet.
class ContributorEventFormView extends ConsumerStatefulWidget {
  final ContributorEvent? event;

  const ContributorEventFormView({super.key, this.event});

  @override
  ConsumerState<ContributorEventFormView> createState() =>
      _ContributorEventFormViewState();
}

class _ContributorEventFormViewState
    extends ConsumerState<ContributorEventFormView> {
  final _formKey = GlobalKey<FormState>();
  final _titleKey = GlobalKey();
  final _scheduleKey = GlobalKey();
  final _postsKey = GlobalKey();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _prizeName = TextEditingController();
  final _prizeDescription = TextEditingController();
  final List<_PostRow> _posts = [];
  DateTime? _start;
  DateTime? _end;
  String? _prizeImageUrl;
  bool _submitted = false;
  bool _isUploading = false;
  bool _isSaving = false;
  late final String _initialSnapshot;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    _loadEvent();
    _initialSnapshot = _snapshot();
  }

  /// Semua isian form jadi satu teks, untuk tahu apakah ada yang diubah.
  String _snapshot() => [
    _title.text,
    _description.text,
    _prizeName.text,
    _prizeDescription.text,
    _prizeImageUrl,
    _start,
    _end,
    for (final p in _posts)
      [p.destination.id, p.clue.text, p.code.text, p.points.text],
  ].join('|');

  void _loadEvent() {
    final event = widget.event;
    if (event == null) return;
    _title.text = event.title;
    _description.text = event.description ?? '';
    _prizeName.text = event.grandPrizeName ?? '';
    _prizeDescription.text = event.grandPrizeDescription ?? '';
    _prizeImageUrl = event.grandPrizeImageUrl;
    _start = event.startTime;
    _end = event.endTime;
    for (final post in event.posts) {
      _posts.add(
        _PostRow(
          DestinationOption(
            id: post.destinationId,
            name: post.destinationName,
            region: post.region,
            latitude: post.latitude,
            longitude: post.longitude,
          ),
          clue: post.keyClue,
          code: post.code,
          points: post.points,
        ),
      );
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _prizeName.dispose();
    _prizeDescription.dispose();
    for (final post in _posts) {
      post.dispose();
    }
    super.dispose();
  }

  List<LatLng> get _postPoints => [
    for (final post in _posts)
      if (post.destination.hasCoordinates)
        LatLng(post.destination.latitude!, post.destination.longitude!),
  ];

  String? _scheduleProblem() {
    final start = _start;
    final end = _end;
    if (start == null || end == null) return 'Isi waktu mulai dan selesai.';
    if (!start.isAfter(DateTime.now())) {
      return 'Waktu mulai harus di masa depan.';
    }
    if (!end.isAfter(start)) return 'Waktu selesai harus setelah waktu mulai.';
    if (end.difference(start) > const Duration(days: eventMaxDurationDays)) {
      return 'Event paling lama $eventMaxDurationDays hari.';
    }
    return null;
  }

  String? _postsProblem() {
    if (_posts.isEmpty) return 'Tambahkan minimal 1 pos.';
    if (eventSpreadKm(_postPoints) > eventMaxSpreadKm) {
      return 'Pos terlalu berjauhan. Semua pos harus dalam '
          '$eventMaxSpreadKm km dari titik tengah.';
    }
    return null;
  }

  Future<void> _pickTime({required bool isStart}) async {
    final now = DateTime.now();
    final current = isStart ? _start : _end;
    final initial =
        current ??
        (isStart
            ? DateTime(now.year, now.month, now.day + 1, 8)
            : (_start ?? now).add(const Duration(days: 1)));
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _addPost() async {
    final options = ref
        .read(contributorViewModelProvider)
        .destinationOptions
        .where((o) => o.hasCoordinates)
        .where((o) => !_posts.any((p) => p.destination.id == o.id))
        .toList();
    final picked = await showViajaBottomSheet<DestinationOption>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _DestinationPickerSheet(options: options, nearPoints: _postPoints),
    );
    if (picked == null || !mounted) return;
    setState(() => _posts.add(_PostRow(picked)));
  }

  Future<void> _pickPrizeImage() async {
    final files = await pickContributorPhotos(
      context: context,
      limit: 1,
      title: 'Unggah Foto Hadiah',
    );
    if (files.isEmpty || !mounted) return;
    final file = files.first;
    final problem = validateContributorPhoto(
      path: file.path,
      bytes: await contributorPhotoBytes(file.path),
    );
    if (problem != null) {
      if (mounted) showContributorSnack(context, problem);
      return;
    }
    setState(() => _isUploading = true);
    final (url, error) = await ref
        .read(contributorViewModelProvider.notifier)
        .uploadImage(file.path);
    if (!mounted) return;
    setState(() {
      _isUploading = false;
      if (url != null) _prizeImageUrl = url;
    });
    if (error != null) showContributorSnack(context, error);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final formValid = _formKey.currentState?.validate() ?? false;
    final scheduleProblem = _scheduleProblem();
    final postsProblem = _postsProblem();
    if (!formValid || scheduleProblem != null || postsProblem != null) {
      final GlobalKey? firstErrorKey = _title.text.trim().isEmpty
          ? _titleKey
          : scheduleProblem != null
          ? _scheduleKey
          : postsProblem != null
          ? _postsKey
          : null;
      if (firstErrorKey != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final target = firstErrorKey.currentContext;
          if (target != null) {
            Scrollable.ensureVisible(
              target,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              alignment: 0.15,
            );
          }
        });
      }
      return;
    }
    setState(() => _isSaving = true);
    final draft = ContributorEventDraft(
      title: _title.text,
      description: _description.text,
      startTime: _start!,
      endTime: _end!,
      grandPrizeName: _prizeName.text,
      grandPrizeDescription: _prizeDescription.text,
      grandPrizeImageUrl: _prizeImageUrl,
      posts: [for (final post in _posts) post.toPost()],
    );
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .saveEvent(draft, eventId: widget.event?.id);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    showContributorSnack(
      context,
      'Event dikirim. Admin meninjau jadwal dan pos sebelum terbit.',
    );
    AppNav.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the workspace loaded so the post picker has destinations.
    ref.watch(contributorViewModelProvider.select((s) => s.destinationOptions));
    return DiscardChangesGuard(
      hasChanges: () => _snapshot() != _initialSnapshot,
      child: ContributorScaffold(
      title: _isEdit ? 'Ubah Usulan Event' : 'Ajukan Event',
      bottomBar: ContributorBottomBar(
        child: ContributorPrimaryButton(
          key: const ValueKey('event-submit-button'),
          label: 'Kirim untuk Ditinjau',
          icon: Icons.send_rounded,
          isBusy: _isSaving,
          onPressed: _submit,
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        child: ResponsiveCenter(
          maxWidth: 760,
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveLayout.horizontalPadding(context),
              vertical: 16,
            ),
            children: [
            if (widget.event?.reviewNotes != null) ...[
              ContributorReviewNote(note: widget.event!.reviewNotes!),
              const SizedBox(height: 12),
            ],
            _infoSection(),
            const SizedBox(height: 14),
            _scheduleSection(),
            const SizedBox(height: 14),
            _postsSection(),
            const SizedBox(height: 14),
            _prizeSection(),
            const SizedBox(height: 24),
          ],
        ),
        ),
      ),
      ),
    );
  }

  Widget _infoSection() {
    return ContributorSectionCard(
      title: 'Informasi Event',
      icon: Icons.flag_rounded,
      children: [
        KeyedSubtree(
          key: _titleKey,
          child: ContributorTextField(
            fieldKey: const ValueKey('event-title-field'),
            controller: _title,
            label: 'Nama event',
            hint: 'Contoh: Berburu Kode Kota Lama',
            validator: requiredField('Nama event'),
          ),
        ),
        ContributorTextField(
          controller: _description,
          label: 'Deskripsi',
          hint: 'Ceritakan rute dan suasana event',
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _scheduleSection() {
    final start = _start;
    final end = _end;
    final problem = (_submitted || (start != null && end != null))
        ? _scheduleProblem()
        : null;
    String? durationText;
    if (start != null && end != null && end.isAfter(start)) {
      final duration = end.difference(start);
      durationText = duration.inDays > 0
          ? '${duration.inDays} hari ${duration.inHours % 24} jam'
          : '${duration.inHours} jam ${duration.inMinutes % 60} menit';
    }
    return KeyedSubtree(
      key: _scheduleKey,
      child: ContributorSectionCard(
        title: 'Jadwal',
        icon: Icons.event_rounded,
        subtitle:
            'Hanya satu event yang berjalan di satu waktu. Admin menolak jadwal '
            'yang bertabrakan. Maks $eventMaxDurationDays hari.',
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('event-start-button'),
                  onPressed: () => _pickTime(isStart: true),
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: Text(
                    start == null ? 'Mulai' : contributorDateText(start),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('event-end-button'),
                  onPressed: () => _pickTime(isStart: false),
                  icon: const Icon(Icons.stop_rounded, size: 16),
                  label: Text(
                    end == null ? 'Selesai' : contributorDateText(end),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          if (durationText != null || problem != null) ...[
            const SizedBox(height: 8),
            Text(
              problem ??
                  'Durasi $durationText. Peserta punya waktu ini untuk '
                      'mendatangi semua pos.',
              key: problem != null ? const ValueKey('event-schedule-error') : null,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: problem != null
                    ? AppColors.badgeRed
                    : AppColors.slateTextMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _postsSection() {
    final spread = eventSpreadKm(_postPoints);
    final tooFar = spread > eventMaxSpreadKm;
    final postsProblem = (_submitted || tooFar) ? _postsProblem() : null;
    return KeyedSubtree(
      key: _postsKey,
      child: ContributorSectionCard(
        title: 'Pos Kode (${_posts.length}/$eventMaxPosts)',
        icon: Icons.key_rounded,
        subtitle:
            'Setiap pos ada di destinasi yang sudah terdaftar. Pasang plakat '
            'kode di lokasi; peserta menebusnya dengan GPS dalam radius check-in.',
        children: [
          if (_posts.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Sebaran pos ${spread.toStringAsFixed(1)} km dari titik tengah '
                '(maks $eventMaxSpreadKm km).',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tooFar ? AppColors.badgeRed : AppColors.successGreenDark,
                ),
              ),
            ),
          for (var i = 0; i < _posts.length; i++) _postCard(i),
          if (_posts.length < eventMaxPosts)
            OutlinedButton.icon(
              key: const ValueKey('event-add-post'),
              onPressed: _addPost,
              icon: const Icon(Icons.add_location_alt_outlined, size: 16),
              label: const Text('Tambah pos dari destinasi'),
            ),
          if (postsProblem != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                postsProblem,
                key: const ValueKey('event-posts-error'),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.badgeRed,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _postCard(int index) {
    final post = _posts[index];
    return Container(
      key: ValueKey('event-post-${post.destination.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.brandBlue,
                child: Text(
                  '${index + 1}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.cardWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.destination.name,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (post.destination.region.isNotEmpty)
                      Text(
                        post.destination.region,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus pos',
                onPressed: () =>
                    setState(() => _posts.removeAt(index).dispose()),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.badgeRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: post.clue,
            maxLines: 2,
            decoration: contributorInputDecoration(
              'Petunjuk letak plakat, mis. Di tiang lampu sisi utara gerbang',
            ),
            validator: (value) => (value ?? '').trim().length < 10
                ? 'Petunjuk minimal 10 karakter'
                : null,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: post.code,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: contributorInputDecoration(
                    'Kode (kosong = acak)',
                  ),
                  validator: (value) {
                    final code = (value ?? '').trim();
                    if (code.isEmpty) return null;
                    final valid =
                        code.length >= 5 &&
                        RegExp('[A-Za-z]').hasMatch(code) &&
                        RegExp(r'\d').hasMatch(code);
                    return valid ? null : '5-12 huruf & angka';
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: post.points,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: contributorInputDecoration('Poin')
                      .copyWith(suffixText: 'poin'),
                  validator: (value) {
                    final points = int.tryParse((value ?? '').trim());
                    return points == null || points > 1000 ? '0-1000' : null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _prizeSection() {
    final image = _prizeImageUrl;
    return ContributorSectionCard(
      title: 'Hadiah Utama (opsional)',
      icon: Icons.card_giftcard_rounded,
      subtitle:
          'Pemenang: poin terbanyak, lalu kode terbanyak, lalu yang lebih dulu '
          'menebus kode terakhir. '
          'Akun admin dan kontributor tidak ikut peringkat.',
      children: [
        ContributorTextField(
          controller: _prizeName,
          label: 'Nama hadiah',
          hint: 'Contoh: Voucher menginap 1 malam',
        ),
        ContributorTextField(
          controller: _prizeDescription,
          label: 'Cara klaim hadiah',
          hint: 'Contoh: Diambil di kantor pengelola dengan KTP',
          maxLines: 2,
        ),
        Material(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _isUploading ? null : _pickPrizeImage,
            child: Container(
              height: 110,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slateBorder),
              ),
            child: _isUploading
                ? const Center(child: CircularProgressIndicator())
                : image == null
                ? Center(
                    child: Text(
                      'Unggah foto hadiah',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  )
                : Image(
                    image: destinationImageProvider(image),
                    fit: BoxFit.cover,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Searchable list of registered destinations, nearest to the posts
/// already chosen first.
class _DestinationPickerSheet extends StatefulWidget {
  final List<DestinationOption> options;
  final List<LatLng> nearPoints;

  const _DestinationPickerSheet({
    required this.options,
    required this.nearPoints,
  });

  @override
  State<_DestinationPickerSheet> createState() =>
      _DestinationPickerSheetState();
}

class _DestinationPickerSheetState extends State<_DestinationPickerSheet> {
  String _query = '';

  double? _distanceKm(DestinationOption option) {
    if (widget.nearPoints.isEmpty) return null;
    const distance = Distance();
    final point = LatLng(option.latitude!, option.longitude!);
    return widget.nearPoints
        .map((p) => distance.as(LengthUnit.Meter, p, point) / 1000)
        .reduce((a, b) => a < b ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final options =
        widget.options
            .where(
              (o) =>
                  query.isEmpty ||
                  o.name.toLowerCase().contains(query) ||
                  o.region.toLowerCase().contains(query),
            )
            .map((o) => (o, _distanceKm(o)))
            .toList()
          ..sort((a, b) => (a.$2 ?? 0).compareTo(b.$2 ?? 0));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                key: const ValueKey('event-post-search'),
                autofocus: false,
                decoration: contributorInputDecoration('Cari destinasi'),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: options.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada destinasi yang cocok.',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                    )
                  : ListView.builder(
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final (option, km) = options[index];
                        final tooFar = km != null && km > eventMaxSpreadKm;
                        return ListTile(
                          key: ValueKey('event-post-option-${option.id}'),
                          enabled: !tooFar,
                          title: Text(
                            option.name,
                            style: GoogleFonts.poppins(fontSize: 13),
                          ),
                          subtitle: Text(
                            [
                              if (option.region.isNotEmpty) option.region,
                              if (km != null)
                                '${km.toStringAsFixed(1)} km dari pos terdekat',
                            ].join(' · '),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: tooFar
                                  ? AppColors.badgeRed
                                  : AppColors.slateTextMuted,
                            ),
                          ),
                          onTap: tooFar
                              ? null
                              : () => AppNav.pop(context, option),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
