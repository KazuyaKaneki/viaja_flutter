import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';
import 'package:viaja_app/core/widgets/searchable_selector.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

/// Same limit the server checks: every step stays in the destination area.
const double missionStepMaxDistanceKm = 5;
const int missionMaxSteps = 10;

class _StepRow {
  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController location;
  final TextEditingController targetTitle;
  final TextEditingController targetHint;
  final TextEditingController xp;
  final String _plaqueCode;
  final bool _isPhotoCheck;
  LatLng? point;
  int radius;
  final GlobalKey cardKey = GlobalKey();
  final GlobalKey mapKey = GlobalKey();

  _StepRow({ContributorMissionStep? step})
    : title = TextEditingController(text: step?.title ?? ''),
      description = TextEditingController(text: step?.description ?? ''),
      location = TextEditingController(text: step?.locationDescription ?? ''),
      targetTitle = TextEditingController(text: step?.targetTitle ?? ''),
      targetHint = TextEditingController(text: step?.targetHint ?? ''),
      xp = TextEditingController(text: '${step?.xpReward ?? 100}'),
      _plaqueCode = step?.plaqueCode ?? '',
      _isPhotoCheck = step?.isPhotoCheck ?? false,
      point = step == null ? null : LatLng(step.latitude, step.longitude),
      radius = step?.radiusMeters ?? 50;

  void dispose() {
    for (final controller in [
      title,
      description,
      location,
      targetTitle,
      targetHint,
      xp,
    ]) {
      controller.dispose();
    }
  }

  ContributorMissionStep toStep() => ContributorMissionStep(
    title: title.text,
    description: description.text,
    locationDescription: location.text,
    latitude: point!.latitude,
    longitude: point!.longitude,
    radiusMeters: radius,
    targetTitle: targetTitle.text,
    targetHint: targetHint.text,
    plaqueCode: _plaqueCode,
    xpReward: int.tryParse(xp.text.trim()) ?? 100,
    isPhotoCheck: _isPhotoCheck,
  );
}

/// Proposes a mission of GPS arrival steps around one destination, or changes
/// a proposal that is not published yet.
class ContributorAddMissionView extends ConsumerStatefulWidget {
  final ContributorMission? mission;
  final int? initialDestinationId;

  const ContributorAddMissionView({
    super.key,
    this.mission,
    this.initialDestinationId,
  });

  @override
  ConsumerState<ContributorAddMissionView> createState() =>
      _ContributorAddMissionViewState();
}

class _ContributorAddMissionViewState
    extends ConsumerState<ContributorAddMissionView> {
  final _formKey = GlobalKey<FormState>();
  final _destinationKey = GlobalKey();
  final _titleKey = GlobalKey();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _duration = TextEditingController(text: '30');
  final List<_StepRow> _steps = [];
  int? _destinationId;
  MissionDifficulty _difficulty = MissionDifficulty.easy;
  bool _submitted = false;
  bool _isSaving = false;

  late final String _initialSnapshot;

  bool get _isEdit => widget.mission != null;

  @override
  void initState() {
    super.initState();
    _loadMission();
    _initialSnapshot = _snapshot();
  }

  /// Semua isian form jadi satu teks, untuk tahu apakah ada yang diubah.
  String _snapshot() => [
    _destinationId,
    _title.text,
    _description.text,
    _duration.text,
    _difficulty,
    for (final s in _steps)
      [
        s.title.text,
        s.description.text,
        s.location.text,
        s.targetTitle.text,
        s.targetHint.text,
        s.xp.text,
        s.point,
        s.radius,
      ],
  ].join('|');

  void _loadMission() {
    final mission = widget.mission;
    _destinationId = mission?.destinationId ?? widget.initialDestinationId;
    if (mission == null) {
      _steps.add(_StepRow());
      return;
    }
    _title.text = mission.title;
    _description.text = mission.description;
    _duration.text = '${mission.durationMinutes}';
    _difficulty = mission.difficulty;
    for (final step in mission.steps) {
      _steps.add(_StepRow(step: step));
    }
    if (_steps.isEmpty) _steps.add(_StepRow());
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _duration.dispose();
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  DestinationOption? _destination(List<DestinationOption> options) {
    for (final option in options) {
      if (option.id == _destinationId) return option;
    }
    final mission = widget.mission;
    if (mission != null &&
        mission.destinationId == _destinationId &&
        mission.destinationLatitude != null &&
        mission.destinationLongitude != null) {
      return DestinationOption(
        id: mission.destinationId,
        name: mission.destinationName,
        region: '',
        latitude: mission.destinationLatitude,
        longitude: mission.destinationLongitude,
      );
    }
    return null;
  }

  double? _stepDistanceKm(DestinationOption? destination, LatLng? point) {
    if (destination == null || !destination.hasCoordinates || point == null) {
      return null;
    }
    return const Distance().as(
          LengthUnit.Meter,
          LatLng(destination.latitude!, destination.longitude!),
          point,
        ) /
        1000;
  }

  String? _stepPointError(
    DestinationOption? destination,
    _StepRow step,
    int index,
  ) {
    if (step.point == null) {
      return _submitted ? 'Taruh titik langkah ${index + 1} di peta.' : null;
    }
    final km = _stepDistanceKm(destination, step.point);
    if (km != null && km > missionStepMaxDistanceKm) {
      return 'Langkah ${index + 1} berjarak ${km.toStringAsFixed(1)} km dari '
          '${destination!.name} (maks ${missionStepMaxDistanceKm.toStringAsFixed(0)} km).';
    }
    return null;
  }

  String? _problem(DestinationOption? destination) {
    if (destination == null) return 'Pilih destinasi misi.';
    for (var i = 0; i < _steps.length; i++) {
      final km = _stepDistanceKm(destination, _steps[i].point);
      if (km == null) return 'Taruh titik langkah ${i + 1} di peta.';
      if (km > missionStepMaxDistanceKm) {
        return 'Langkah ${i + 1} berjarak ${km.toStringAsFixed(1)} km dari '
            '${destination.name} (maks ${missionStepMaxDistanceKm.toStringAsFixed(0)} km).';
      }
    }
    return null;
  }

  GlobalKey? _firstErrorKey(DestinationOption? destination) {
    if (_destinationId == null || destination == null) return _destinationKey;
    if (_title.text.trim().isEmpty) return _titleKey;
    for (final step in _steps) {
      if (step.title.text.trim().isEmpty) {
        return step.cardKey;
      }
      final km = _stepDistanceKm(destination, step.point);
      if (step.point == null || (km != null && km > missionStepMaxDistanceKm)) {
        return step.mapKey;
      }
    }
    return null;
  }

  Future<void> _submit(DestinationOption? destination) async {
    setState(() => _submitted = true);
    final formValid = _formKey.currentState?.validate() ?? false;
    final problem = _problem(destination);
    if (!formValid || problem != null) {
      final firstErrorKey = _firstErrorKey(destination);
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
    final draft = ContributorMissionDraft(
      destinationId: destination!.id,
      title: _title.text,
      description: _description.text,
      difficulty: _difficulty,
      durationMinutes: int.tryParse(_duration.text.trim()) ?? 30,
      steps: [for (final step in _steps) step.toStep()],
    );
    final error = await ref
        .read(contributorViewModelProvider.notifier)
        .saveMission(draft, missionId: widget.mission?.id);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (error != null) {
      showContributorSnack(context, error);
      return;
    }
    showContributorSnack(
      context,
      'Misi dikirim. Admin meninjaunya sebelum tampil.',
    );
    AppNav.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final options = ref
        .watch(contributorViewModelProvider.select((s) => s.destinationOptions))
        .where((o) => o.hasCoordinates)
        .toList();
    final destination = _destination(options);
    final totalXp = _steps.fold<int>(
      0,
      (sum, step) => sum + (int.tryParse(step.xp.text.trim()) ?? 100),
    );
    return DiscardChangesGuard(
      hasChanges: () => _snapshot() != _initialSnapshot,
      child: ContributorScaffold(
      title: _isEdit ? 'Ubah Usulan Misi' : 'Ajukan Misi',
      bottomBar: ContributorBottomBar(
        child: ContributorPrimaryButton(
          key: const ValueKey('mission-submit-button'),
          label: 'Kirim untuk Ditinjau',
          icon: Icons.send_rounded,
          isBusy: _isSaving,
          onPressed: () => _submit(destination),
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
            if (widget.mission?.reviewNotes != null) ...[
              ContributorReviewNote(note: widget.mission!.reviewNotes!),
              const SizedBox(height: 12),
            ],
            _infoSection(options, destination),
            const SizedBox(height: 14),
            ContributorSectionCard(
              title:
                  'Langkah (${_steps.length}/$missionMaxSteps) · $totalXp XP',
              icon: Icons.route_rounded,
              subtitle:
                  'Masuk area radius GPS dan konfirmasi tiba di setiap titik, '
                  'sesuai urutan. Taruh titik di tempat yang aman dan bisa '
                  'dicapai, paling jauh '
                  '${missionStepMaxDistanceKm.toStringAsFixed(0)} km dari '
                  'destinasi.',
              children: [
                for (var i = 0; i < _steps.length; i++)
                  _stepCard(i, destination),
                if (_steps.length < missionMaxSteps)
                  OutlinedButton.icon(
                    key: const ValueKey('mission-add-step'),
                    onPressed: () => setState(() => _steps.add(_StepRow())),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Tambah langkah'),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
        ),
      ),
      ),
    );
  }

  Widget _infoSection(
    List<DestinationOption> options,
    DestinationOption? destination,
  ) {
    final hasSelected = options.any((o) => o.id == _destinationId);
    return ContributorSectionCard(
      title: 'Informasi Misi',
      icon: Icons.emoji_events_rounded,
      children: [
        Text(
          'Destinasi',
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: _destinationKey,
          child: SearchableSelectorField<int>(
            fieldKey: ValueKey(
              'mission-destination-field-${options.length}-${hasSelected ? _destinationId : 'none'}',
            ),
            value: hasSelected ? _destinationId : null,
            selectedOption: destination == null
                ? null
                : SearchableSelectorOption<int>(
                    value: destination.id,
                    label: destination.name,
                    subtitle: destination.region.isEmpty
                        ? null
                        : destination.region,
                    icon: Icons.place_outlined,
                  ),
            title: 'Pilih Destinasi Misi',
            sheetSubtitle: 'Cari destinasi berdasarkan nama atau wilayah',
            placeholder: destination?.name ?? 'Pilih destinasi',
            searchHint: 'Cari nama destinasi atau wilayah…',
            emptyMessage: 'Destinasi tidak ditemukan',
            headerIcon: Icons.place_rounded,
            decoration: contributorInputDecoration(
              'Pilih destinasi',
              context: context,
            ),
            validator: (value) => value == null ? 'Pilih destinasi misi.' : null,
            loadPage: (query, page) async {
              final res = await ref
                  .read(contributorRepositoryProvider)
                  .fetchDestinationOptionsPage(
                    search: query,
                    page: page,
                    perPage: 10,
                  );
              return SearchableSelectorPage<int>(
                items: [
                  for (final option in res.items)
                    SearchableSelectorOption<int>(
                      value: option.id,
                      label: option.name,
                      subtitle: option.region.isEmpty ? null : option.region,
                      icon: Icons.place_outlined,
                    ),
                ],
                hasMore: res.hasMore,
              );
            },
            options: [
              for (final option in options)
                SearchableSelectorOption<int>(
                  value: option.id,
                  label: option.name,
                  subtitle: option.region.isEmpty ? null : option.region,
                  icon: Icons.place_outlined,
                ),
            ],
            onChanged: (value) => setState(() => _destinationId = value),
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: _titleKey,
          child: ContributorTextField(
            fieldKey: const ValueKey('mission-title-field'),
            controller: _title,
            label: 'Nama misi',
            hint: 'Contoh: Jejak Arsitektur Lawang Sewu',
            validator: requiredField('Nama misi'),
          ),
        ),
        ContributorTextField(
          controller: _description,
          label: 'Deskripsi',
          hint: 'Apa yang dipelajari atau dilihat penjelajah',
          maxLines: 3,
        ),
        Text(
          'Tingkat kesulitan',
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          children: [
            for (final difficulty in MissionDifficulty.values)
              ChoiceChip(
                label: Text(difficulty.label),
                selected: _difficulty == difficulty,
                onSelected: (_) => setState(() => _difficulty = difficulty),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ContributorTextField(
          controller: _duration,
          label: 'Perkiraan durasi (menit)',
          hint: '30',
          keyboardType: TextInputType.number,
          validator: (value) {
            final minutes = int.tryParse((value ?? '').trim());
            return minutes == null || minutes < 5 ? 'Minimal 5 menit' : null;
          },
        ),
      ],
    );
  }

  Widget _stepCard(int index, DestinationOption? destination) {
    final step = _steps[index];
    final km = _stepDistanceKm(destination, step.point);
    final pointError = _stepPointError(destination, step, index);
    final centre =
        (index > 0 ? _steps[index - 1].point : null) ??
        (destination != null && destination.hasCoordinates
            ? LatLng(destination.latitude!, destination.longitude!)
            : null);
    return KeyedSubtree(
      key: step.cardKey,
      child: Container(
        key: ValueKey('mission-step-$index'),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.subtleBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Langkah ${index + 1}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_steps.length > 1)
                IconButton(
                  tooltip: 'Hapus langkah',
                  onPressed: () =>
                      setState(() => _steps.removeAt(index).dispose()),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.badgeRed,
                  ),
                ),
            ],
          ),
          TextFormField(
            controller: step.title,
            decoration: contributorInputDecoration(
              'Judul, mis. Gerbang Utama Waduk',
              context: context,
            ),
            validator: requiredField('Judul langkah'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: step.description,
            maxLines: 2,
            decoration: contributorInputDecoration(
              'Apa yang dilakukan di titik ini (opsional)',
              context: context,
            ),
          ),
          const SizedBox(height: 8),
          KeyedSubtree(
            key: step.mapKey,
            child: ContributorLocationPicker(
              key: ValueKey('mission-step-picker-$index'),
              title: 'Titik langkah ${index + 1}',
              selected: step.point,
              initialCenter: centre,
              otherPoints: [
                for (var i = 0; i < _steps.length; i++)
                  if (i != index && _steps[i].point != null) _steps[i].point!,
              ],
              radiusMeters: step.radius,
              height: 200,
              hasError: pointError != null,
              onPicked: (point) => setState(() => step.point = point),
            ),
          ),
          const SizedBox(height: 6),
          if (pointError != null)
            Text(
              pointError,
              key: ValueKey('mission-step-point-error-$index'),
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.badgeRed,
              ),
            )
          else
            Text(
              km == null
                  ? 'Ketuk peta di atas untuk menaruh titik.'
                  : '${km.toStringAsFixed(2)} km dari ${destination!.name}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: context.textSecondary,
              ),
            ),
          Text(
            'Radius area konfirmasi: ${step.radius} m',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          Slider(
            value: step.radius.toDouble(),
            min: 20,
            max: 200,
            divisions: 18,
            label: '${step.radius} m',
            onChanged: (value) => setState(() => step.radius = value.round()),
          ),
          TextFormField(
            controller: step.location,
            decoration: contributorInputDecoration(
              'Patokan lokasi, mis. Sebelah loket tiket',
              context: context,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: step.targetHint,
            decoration: contributorInputDecoration(
              'Petunjuk untuk penjelajah (opsional)',
              context: context,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.14)
                        : AppColors.brandBluePastel.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.my_location_rounded,
                        size: 16,
                        color: context.brandColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Verifikasi tiba GPS',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.isDarkMode
                                ? context.brandColor
                                : AppColors.brandBlueDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: step.xp,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: contributorInputDecoration(
                    'XP',
                    context: context,
                  ).copyWith(suffixText: 'XP'),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    final xp = int.tryParse((value ?? '').trim());
                    return xp == null || xp > 1000 ? '0-1000' : null;
                  },
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }
}
