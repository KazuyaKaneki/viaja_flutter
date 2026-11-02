import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/location_search_box.dart';

/// The two buttons beside a region selector: "my location" (only while a
/// searched place is set; leaves it) and "search another place".
///
/// Keys are `<keyPrefix>-searched-place-clear` and `<keyPrefix>-search-place`.
class RegionPlaceActions extends StatelessWidget {
  final String keyPrefix;
  final bool hasPlace;
  final VoidCallback? onSearchTap;
  final VoidCallback? onClear;

  const RegionPlaceActions({
    super.key,
    required this.keyPrefix,
    required this.hasPlace,
    required this.onSearchTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasPlace)
          _PlaceActionButton(
            key: ValueKey('$keyPrefix-searched-place-clear'),
            icon: Icons.my_location_rounded,
            tooltip: 'Kembali ke wilayah semula',
            onTap: onClear,
          ),
        _PlaceActionButton(
          key: ValueKey('$keyPrefix-search-place'),
          icon: Icons.travel_explore_rounded,
          tooltip: 'Cari tempat lain',
          onTap: onSearchTap,
        ),
      ],
    );
  }
}

class _PlaceActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _PlaceActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      icon: Icon(icon, size: 20, color: AppColors.brandBlue),
    );
  }
}

/// Opens the place search in a bottom sheet and closes it after a pick.
Future<void> showPlaceSearchSheet(
  BuildContext context, {
  required ValueChanged<GeoPlace> onPlaceSelected,
  LatLng? near,
  List<LocalSearchHit> Function(String query)? localSearch,
  ValueChanged<LocalSearchHit>? onLocalSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cardWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: LocationSearchBox(
        autofocus: true,
        near: near,
        maxResultsHeight: 360,
        localSearch: localSearch,
        onPlaceSelected: (place) {
          Navigator.of(sheetContext).pop();
          onPlaceSelected(place);
        },
        onLocalSelected: onLocalSelected == null
            ? null
            : (hit) {
                Navigator.of(sheetContext).pop();
                onLocalSelected(hit);
              },
      ),
    ),
  );
}
