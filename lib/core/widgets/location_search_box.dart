import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_history.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

/// Reusable place search: a text field with a result list under it.
///
/// Typing waits [debounce] and needs [GeoSearchService.minQueryLength]
/// letters before the server is asked. Results are the registered
/// destinations that match ([localSearch], from data the app already has)
/// followed by places from OpenStreetMap. With an empty field the last
/// searches show instead.
class LocationSearchBox extends ConsumerStatefulWidget {
  final ValueChanged<GeoPlace> onPlaceSelected;

  /// Registered destinations matching the typed text; null skips them.
  final List<LocalSearchHit> Function(String query)? localSearch;
  final ValueChanged<LocalSearchHit>? onLocalSelected;

  /// Biases the server search toward this point (the map centre or user).
  final LatLng? near;
  final String hint;
  final bool autofocus;
  final Duration debounce;

  /// Cap on the result list so it never covers a whole map.
  final double maxResultsHeight;

  const LocationSearchBox({
    super.key,
    required this.onPlaceSelected,
    this.localSearch,
    this.onLocalSelected,
    this.near,
    this.hint = 'Cari lokasi atau tempat',
    this.autofocus = false,
    this.debounce = const Duration(milliseconds: 400),
    this.maxResultsHeight = 320,
  });

  @override
  ConsumerState<LocationSearchBox> createState() => _LocationSearchBoxState();
}

enum _Phase { idle, tooShort, loading, done }

class _LocationSearchBoxState extends ConsumerState<LocationSearchBox> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _requestId = 0;
  _Phase _phase = _Phase.idle;
  List<GeoPlace> _places = const [];
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  void _onChanged(String _) {
    _timer?.cancel();
    _requestId++;
    final query = _query;
    if (query.isEmpty) {
      setState(() {
        _phase = _Phase.idle;
        _places = const [];
        _failed = false;
      });
      return;
    }
    if (query.length < GeoSearchService.minQueryLength) {
      setState(() {
        _phase = _Phase.tooShort;
        _places = const [];
        _failed = false;
      });
      return;
    }
    setState(() => _phase = _Phase.loading);
    _timer = Timer(widget.debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final id = ++_requestId;
    final result = await ref
        .read(geoSearchServiceProvider)
        .search(query, near: widget.near);
    if (!mounted || id != _requestId) return;
    setState(() {
      _phase = _Phase.done;
      _places = result.places;
      _failed = result.failed;
    });
  }

  void _clear() {
    _timer?.cancel();
    _requestId++;
    _controller.clear();
    setState(() {
      _phase = _Phase.idle;
      _places = const [];
      _failed = false;
    });
  }

  void _pickPlace(GeoPlace place) {
    _focus.unfocus();
    _timer?.cancel();
    _requestId++;
    ref.read(geoSearchHistoryProvider.notifier).add(place);
    // Keep the chosen name in the field and fold the list away.
    setState(() {
      _controller.text = place.name;
      _phase = _Phase.idle;
      _places = const [];
      _failed = false;
    });
    widget.onPlaceSelected(place);
  }

  void _pickLocal(LocalSearchHit hit) {
    _focus.unfocus();
    widget.onLocalSelected?.call(hit);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildField(),
        if (_showPanel)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _buildPanel(),
          ),
      ],
    );
  }

  bool get _showPanel =>
      _phase != _Phase.idle ||
      (_focus.hasFocus &&
          _controller.text.isEmpty &&
          ref.watch(geoSearchHistoryProvider).isNotEmpty);

  Widget _buildField() {
    const radius = BorderRadius.all(Radius.circular(12));
    return Material(
      color: context.cardBg,
      elevation: 3,
      borderRadius: radius,
      child: SizedBox(
        height: 44,
        child: TextField(
          key: const ValueKey('location-search-field'),
          controller: _controller,
          focusNode: _focus,
          autofocus: widget.autofocus,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          cursorColor: context.brandColor,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: context.textPrimary,
          ),
          decoration: InputDecoration(
            filled: false,
            isDense: true,
            hintText: widget.hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textMuted,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 20,
              color: context.textMuted,
            ),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('location-search-clear'),
                    tooltip: 'Hapus pencarian',
                    onPressed: _clear,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: context.textMuted,
                    ),
                  ),
            border: const OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel() {
    return Material(
      color: context.cardBg,
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxResultsHeight),
        child: SingleChildScrollView(
          key: const ValueKey('location-search-panel'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _panelChildren(),
          ),
        ),
      ),
    );
  }

  List<Widget> _panelChildren() {
    switch (_phase) {
      case _Phase.idle:
        return _historyRows();
      case _Phase.tooShort:
        return [_note('Ketik minimal 3 huruf')];
      case _Phase.loading:
      case _Phase.done:
        final query = _query;
        final local = widget.localSearch?.call(query) ?? const [];
        final entries = mergeLocationResults(local, _places);
        final rows = <Widget>[
          for (final entry in entries)
            switch (entry) {
              LocalDestinationEntry(:final hit) => _row(
                key: ValueKey('location-search-local-${hit.id}'),
                icon: Icons.flag_rounded,
                title: hit.title,
                subtitle: hit.subtitle.isEmpty
                    ? 'Destinasi Viaja'
                    : 'Destinasi Viaja · ${hit.subtitle}',
                onTap: () => _pickLocal(hit),
              ),
              PlaceEntry(:final place) => _row(
                key: ValueKey(
                  'location-search-place-${place.latLng.latitude}-${place.latLng.longitude}',
                ),
                icon: Icons.place_outlined,
                title: place.name,
                subtitle: place.subtitle,
                onTap: () => _pickPlace(place),
              ),
            },
        ];
        if (_phase == _Phase.loading) {
          rows.add(
            const Padding(
              key: ValueKey('location-search-loading'),
              padding: EdgeInsets.all(14),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        } else if (_failed) {
          rows.add(
            _note(
              'Pencarian tempat sedang tidak bisa dilakukan. Coba lagi nanti.',
              key: const ValueKey('location-search-error'),
            ),
          );
        } else if (entries.isEmpty) {
          rows.add(
            _note(
              'Tempat tidak ditemukan',
              key: const ValueKey('location-search-empty'),
            ),
          );
        }
        if (_phase == _Phase.done && !_failed && _places.isNotEmpty) {
          rows.add(_attribution());
        }
        return rows;
    }
  }

  List<Widget> _historyRows() {
    final history = ref.watch(geoSearchHistoryProvider);
    if (history.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Pencarian terakhir',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.textMuted,
                ),
              ),
            ),
            TextButton(
              key: const ValueKey('location-search-history-clear'),
              onPressed: () =>
                  ref.read(geoSearchHistoryProvider.notifier).clear(),
              child: Text(
                'Hapus',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.brandColor,
                ),
              ),
            ),
          ],
        ),
      ),
      for (final place in history)
        _row(
          key: ValueKey(
            'location-search-history-${place.latLng.latitude}-${place.latLng.longitude}',
          ),
          icon: Icons.history_rounded,
          title: place.name,
          subtitle: place.subtitle,
          onTap: () => _pickPlace(place),
        ),
      _attribution(),
    ];
  }

  Widget _row({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: context.brandColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: context.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _note(String text, {Key? key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.all(14),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: context.textMuted,
        ),
      ),
    );
  }

  Widget _attribution() {
    return Padding(
      key: const ValueKey('location-search-attribution'),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Text(
        '© OpenStreetMap contributors',
        textAlign: TextAlign.right,
        style: GoogleFonts.poppins(
          fontSize: 9,
          color: context.textMuted,
        ),
      ),
    );
  }
}
