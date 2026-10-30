import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

/// Shared building blocks of the contributor workspace screens.

class ContributorScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottomBar;
  final Widget? floatingActionButton;

  const ContributorScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottomBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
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
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomBar,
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
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.brandBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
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
                color: AppColors.slateTextMuted,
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
              color: AppColors.slateTextDark,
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
              color: AppColors.slateTextDark,
            ),
            decoration: contributorInputDecoration(hint),
          ),
        ],
      ),
    );
  }
}

InputDecoration contributorInputDecoration(String? hint) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: AppColors.pageBackground,
    hintStyle: GoogleFonts.poppins(
      fontSize: 12,
      color: AppColors.slateTextLight,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: border(AppColors.slateBorder),
    enabledBorder: border(AppColors.slateBorder),
    focusedBorder: border(AppColors.brandBlue),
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
    final background = positive
        ? AppColors.successGreenPastel
        : (negative ? AppColors.errorRedPastel : AppColors.rewardAmberPastel);
    final text = positive
        ? AppColors.successGreenDark
        : (negative ? AppColors.errorRedText : AppColors.rewardAmberText);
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
        color: isRejection
            ? AppColors.errorRedPastel
            : AppColors.brandBluePastel,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isRejection ? Icons.feedback_outlined : Icons.info_outline_rounded,
            size: 16,
            color: isRejection ? AppColors.errorRedText : AppColors.brandBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Catatan admin: $note',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isRejection
                    ? AppColors.errorRedText
                    : AppColors.brandBlueDark,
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.slateTextLight),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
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
        decoration: const BoxDecoration(
          color: AppColors.cardWhite,
          border: Border(top: BorderSide(color: AppColors.slateBorder)),
        ),
        child: child,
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
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          key: const ValueKey('contributor-confirm-button'),
          onPressed: () => Navigator.of(ctx).pop(true),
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

/// Map where the contributor taps to place a point (a check-in spot or a
/// mission step). Shows the other points of the same form as context.
class ContributorLocationPicker extends ConsumerStatefulWidget {
  final LatLng? selected;
  final LatLng initialCenter;
  final List<LatLng> otherPoints;
  final int? radiusMeters;
  final ValueChanged<LatLng> onPicked;
  final double height;

  const ContributorLocationPicker({
    super.key,
    required this.selected,
    required this.initialCenter,
    this.otherPoints = const [],
    this.radiusMeters,
    required this.onPicked,
    this.height = 220,
  });

  @override
  ConsumerState<ContributorLocationPicker> createState() =>
      _ContributorLocationPickerState();
}

class _ContributorLocationPickerState
    extends ConsumerState<ContributorLocationPicker> {
  final _mapController = MapController();

  @override
  void didUpdateWidget(ContributorLocationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // initialCenter only applies on the first build; follow a new centre
    // (e.g. the destination was just chosen) while no point is placed.
    if (widget.selected == null &&
        widget.initialCenter != oldWidget.initialCenter) {
      _mapController.move(widget.initialCenter, _mapController.camera.zoom);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tileLayer = ref.watch(tileLayerBuilderProvider);
    final selected = widget.selected;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: selected ?? widget.initialCenter,
                initialZoom: 16,
                minZoom: 5,
                maxZoom: 18,
                onTap: (_, point) => widget.onPicked(point),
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
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  selected == null
                      ? 'Ketuk peta untuk menaruh titik'
                      : 'Titik: ${selected.latitude.toStringAsFixed(5)}, '
                            '${selected.longitude.toStringAsFixed(5)}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
