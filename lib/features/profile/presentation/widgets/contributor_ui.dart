import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_map_picker_page.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Shared building blocks of the contributor workspace screens.

class ContributorScaffold extends ConsumerWidget {
  final String title;
  final Widget body;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final bool requireAdmin;

  const ContributorScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottomBar,
    this.floatingActionButton,
    this.requireAdmin = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final profile = ref.watch(profileViewModelProvider).userProfile;
    final isBlocked = requireAdmin
        ? !canAccessAdminMenu(
            session: session,
            profileIsAdmin: profile.isAdmin,
            profileId: profile.id,
          )
        : session != null &&
            session.isLoggedIn &&
            !canAccessContributorMenu(
              session: session,
              profileIsContributor: profile.isContributor,
              profileId: profile.id,
            );
    final effectiveBody = isBlocked
        ? ContributorMessageView(
            icon: Icons.lock_outline_rounded,
            title: 'Akses Ditolak',
            message: requireAdmin
                ? adminForbiddenMessage
                : contributorForbiddenMessage,
          )
        : body;
    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 14),
            // maybePop, supaya form bisa bertanya sebelum isian dibuang.
            child: ProfileBackButton(
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: effectiveBody,
      floatingActionButton: isBlocked ? null : floatingActionButton,
      bottomNavigationBar: isBlocked ? null : bottomBar,
    );
  }
}

class ContributorSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? subtitle;
  final List<Widget> children;

  const ContributorSectionCard({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: context.brandColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: context.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class ContributorTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;

  const ContributorTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.fieldKey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            key: fieldKey,
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            validator: validator,
            onChanged: onChanged,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textPrimary,
            ),
            decoration: contributorInputDecoration(hint, context: context),
          ),
        ],
      ),
    );
  }
}

InputDecoration contributorInputDecoration(String? hint, {BuildContext? context}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  if (context == null) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      hintStyle: GoogleFonts.poppins(fontSize: 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      errorBorder: border(AppColors.badgeRed),
      focusedErrorBorder: border(AppColors.badgeRed),
    );
  }
  return InputDecoration(
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: context.subtleBg,
    hintStyle: GoogleFonts.poppins(
      fontSize: 12,
      color: context.textMuted,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: border(context.borderColor),
    enabledBorder: border(context.borderColor),
    focusedBorder: border(context.brandColor),
    errorBorder: border(AppColors.badgeRed),
    focusedErrorBorder: border(AppColors.badgeRed),
  );
}

/// Required-field validator with an Indonesian message.
String? Function(String?) requiredField(String what) {
  return (value) =>
      (value == null || value.trim().isEmpty) ? '$what wajib diisi' : null;
}

class ContributorStatusChip extends StatelessWidget {
  final String label;
  final bool positive;
  final bool negative;

  const ContributorStatusChip({
    super.key,
    required this.label,
    this.positive = false,
    this.negative = false,
  });

  factory ContributorStatusChip.forContribution(ContributionStatus status) {
    return ContributorStatusChip(
      label: status.label,
      positive: status == ContributionStatus.published,
      negative: status == ContributionStatus.rejected,
    );
  }

  factory ContributorStatusChip.forDestination(DestinationEntryStatus status) {
    return ContributorStatusChip(
      label: status.label,
      positive: status == DestinationEntryStatus.active,
      negative: status == DestinationEntryStatus.rejected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = context.isDarkMode
        ? (positive
              ? AppColors.successGreen.withValues(alpha: 0.16)
              : (negative
                    ? AppColors.badgeRed.withValues(alpha: 0.16)
                    : AppColors.rewardAmber.withValues(alpha: 0.16)))
        : (positive
              ? AppColors.successGreenPastel
              : (negative ? AppColors.errorRedPastel : AppColors.rewardAmberPastel));
    final text = context.isDarkMode
        ? (positive
              ? AppColors.successGreen
              : (negative ? AppColors.badgeRed : AppColors.rewardAmber))
        : (positive
              ? AppColors.successGreenDark
              : (negative ? AppColors.errorRedText : AppColors.rewardAmberText));
    return ViajaChip(
      label: label,
      backgroundColor: background,
      textColor: text,
      fontSize: 10,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    );
  }
}

/// Admin feedback on a rejected proposal, so the contributor knows what
/// to fix.
class ContributorReviewNote extends StatelessWidget {
  final String note;
  final bool isRejection;

  const ContributorReviewNote({
    super.key,
    required this.note,
    this.isRejection = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? (isRejection
                  ? AppColors.badgeRed.withValues(alpha: 0.16)
                  : context.brandColor.withValues(alpha: 0.16))
            : (isRejection
                  ? AppColors.errorRedPastel
                  : AppColors.brandBluePastel),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isRejection ? Icons.feedback_outlined : Icons.info_outline_rounded,
            size: 16,
            color: isRejection
                ? (context.isDarkMode ? AppColors.badgeRed : AppColors.errorRedText)
                : context.brandColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Catatan admin: $note',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isRejection
                    ? (context.isDarkMode ? AppColors.badgeRed : AppColors.errorRedText)
                    : (context.isDarkMode ? context.brandColor : AppColors.brandBlueDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContributorMessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ContributorMessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isError =
        icon == Icons.cloud_off_rounded || icon == Icons.error_outline_rounded;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ViajaLottie(
              asset: isError
                  ? ViajaLottieAssets.connectionError
                  : ViajaLottieAssets.emptySearch,
              width: 112,
              height: 112,
              repeat: !isError,
              fallback: Icon(icon, size: 44, color: context.textMuted),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textSecondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class ContributorPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;
  final IconData? icon;

  const ContributorPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isBusy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.cardWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isBusy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.cardWhite,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Bottom bar holding the main action of a form, above the system bar.
class ContributorBottomBar extends StatelessWidget {
  final Widget child;

  const ContributorBottomBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: context.cardBg,
          border: Border(top: BorderSide(color: context.borderColor)),
        ),
        child: ResponsiveCenter(maxWidth: 760, child: child),
      ),
    );
  }
}

Future<bool> confirmContributorAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showViajaDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
      actions: [
        TextButton(
          onPressed: () => AppNav.pop(ctx, false),
          child: const Text('Batal'),
        ),
        TextButton(
          key: const ValueKey('contributor-confirm-button'),
          onPressed: () => AppNav.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: const TextStyle(color: AppColors.badgeRed),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showContributorSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navyDarkText,
        content: Text(message, style: GoogleFonts.poppins(fontSize: 12)),
      ),
    );
}

/// Fallback map centre when nothing else is known (around Semarang).
const LatLng contributorMapFallbackCenter = LatLng(-7.0, 110.4);

/// Read-only map preview of one point (a destination, a check-in spot or a
/// mission step). Tapping it opens a full-screen map where the point is
/// placed, so panning never fights the page scroll. Shows the other points
/// of the same form as context.
///
/// The preview starts at the chosen point, else [initialCenter] (context of
/// the form, e.g. the destination), else the user's GPS position, else
/// [contributorMapFallbackCenter].
class ContributorLocationPicker extends ConsumerStatefulWidget {
  final LatLng? selected;
  final LatLng? initialCenter;
  final List<LatLng> otherPoints;
  final int? radiusMeters;
  final ValueChanged<LatLng> onPicked;
  final double height;
  final String title;
  final bool hasError;

  /// Room for a place-search field in the full-screen picker.
  final Widget? searchBar;

  const ContributorLocationPicker({
    super.key,
    required this.selected,
    this.initialCenter,
    this.otherPoints = const [],
    this.radiusMeters,
    required this.onPicked,
    this.height = 220,
    this.title = 'Pilih titik',
    this.hasError = false,
    this.searchBar,
  });

  @override
  ConsumerState<ContributorLocationPicker> createState() =>
      _ContributorLocationPickerState();
}

class _ContributorLocationPickerState
    extends ConsumerState<ContributorLocationPicker> {
  /// First GPS position seen; later fixes do not move the preview.
  LatLng? _gps;

  @override
  void initState() {
    super.initState();
    _gps = _gpsOf(ref.read(userLocationProvider));
    ref.listenManual<LatLng?>(userLocationProvider.select(_gpsOf), (_, next) {
      if (_gps == null && next != null && mounted) {
        setState(() => _gps = next);
      }
    });
  }

  static LatLng? _gpsOf(UserLocationState state) =>
      (state.demoFix ?? state.fix)?.latLng;

  LatLng get _target =>
      widget.selected ??
      widget.initialCenter ??
      _gps ??
      contributorMapFallbackCenter;

  Future<void> _openPicker() async {
    final picked = await AppNav.pushPage<LatLng>(
      context,
      AppRoutes.contributorMapPicker,
      extra: ContributorMapPickerArgs(
        title: widget.title,
        selected: widget.selected,
        startCenter: _target,
        otherPoints: widget.otherPoints,
        radiusMeters: widget.radiusMeters,
        searchBar: widget.searchBar,
      ),
      builder: (_) => ContributorMapPickerPage(
        title: widget.title,
        selected: widget.selected,
        startCenter: _target,
        otherPoints: widget.otherPoints,
        radiusMeters: widget.radiusMeters,
        searchBar: widget.searchBar,
      ),
    );
    if (picked != null) widget.onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final tileLayer = ref.watch(tileLayerBuilderProvider);
    final selected = widget.selected;
    final target = _target;
    return Container(
      foregroundDecoration: widget.hasError
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.badgeRed, width: 1.5),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: widget.height,
          child: Stack(
          children: [
            // Keyed by the centre so the preview follows a new point or a
            // late GPS fix; it takes no gestures, so the page keeps scrolling.
            IgnorePointer(
              child: FlutterMap(
                key: ValueKey(
                  'preview-${target.latitude}-${target.longitude}',
                ),
                options: MapOptions(
                  initialCenter: target,
                  initialZoom: 16,
                  minZoom: 5,
                  maxZoom: 18,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  tileLayer(context),
                  if (selected != null && widget.radiusMeters != null)
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: selected,
                          radius: widget.radiusMeters!.toDouble(),
                          useRadiusInMeter: true,
                          color: AppColors.brandBlue.withValues(alpha: 0.15),
                          borderColor: AppColors.brandBlue,
                          borderStrokeWidth: 1.5,
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      for (final point in widget.otherPoints)
                        Marker(
                          point: point,
                          width: 16,
                          height: 16,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.slateTextLight,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.cardWhite,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      if (selected != null)
                        Marker(
                          key: const ValueKey('contributor-picker-marker'),
                          point: selected,
                          width: 36,
                          height: 36,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_on_rounded,
                            size: 36,
                            color: AppColors.badgeRed,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const ValueKey('contributor-picker-open'),
                  onTap: _openPicker,
                ),
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.cardBg.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selected == null
                              ? 'Ketuk untuk memilih titik di peta'
                              : 'Titik: ${selected.latitude.toStringAsFixed(5)}, '
                                    '${selected.longitude.toStringAsFixed(5)}',
                          key: const ValueKey('contributor-picker-status'),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.fullscreen_rounded,
                        size: 18,
                        color: context.brandColor,
                      ),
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
}
