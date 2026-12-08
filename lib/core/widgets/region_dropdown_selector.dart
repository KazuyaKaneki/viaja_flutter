import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_history.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';

export 'package:viaja_app/core/widgets/region_dropdown_item.dart';

enum RegionDropdownTriggerStyle { compact, prominent }

class RegionDropdownController {
  _RegionDropdownSelectorState? _state;

  bool get isOpen => _state?._isOpen ?? false;

  void open() => _state?._open();

  void close() => _state?._close();

  void _attach(_RegionDropdownSelectorState state) => _state = state;

  void _detach(_RegionDropdownSelectorState state) {
    if (identical(_state, state)) _state = null;
  }
}

class RegionDropdownSelector extends StatefulWidget {
  final List<RegionDropdownItem> items;
  final String selectedId;
  final String selectedLabel;
  final ValueChanged<RegionDropdownItem> onSelected;
  final String keyPrefix;
  final Key? triggerKey;
  final String label;
  final String countSuffix;
  final RegionDropdownTriggerStyle triggerStyle;
  final bool showTriggerBorder;
  final Widget? trailing;
  final RegionDropdownController? controller;
  final double maxPanelHeight;
  final String searchHint;
  final String emptyText;

  /// Optional unified place-search integration (OpenStreetMap via `/api/geo/search`).
  /// When provided, the dropdown combines available regions, recent searches,
  /// optional local destination hits, and live place search in a single panel.
  final ValueChanged<GeoPlace>? onPlaceSelected;
  final LatLng? searchNear;
  final List<LocalSearchHit> Function(String query)? localSearch;
  final ValueChanged<LocalSearchHit>? onLocalSelected;
  final bool hasSearchedPlace;
  final VoidCallback? onClearSearchedPlace;
  final String? placeActionKeyPrefix;
  final Duration searchDebounce;

  const RegionDropdownSelector({
    super.key,
    required this.items,
    required this.selectedId,
    required this.selectedLabel,
    required this.onSelected,
    required this.keyPrefix,
    this.triggerKey,
    this.label = 'WILAYAH',
    this.countSuffix = 'destinasi',
    this.triggerStyle = RegionDropdownTriggerStyle.compact,
    this.showTriggerBorder = true,
    this.trailing,
    this.controller,
    this.maxPanelHeight = 380,
    this.searchHint = 'Cari lokasi…',
    this.emptyText = 'Lokasi tidak ditemukan',
    this.onPlaceSelected,
    this.searchNear,
    this.localSearch,
    this.onLocalSelected,
    this.hasSearchedPlace = false,
    this.onClearSearchedPlace,
    this.placeActionKeyPrefix,
    this.searchDebounce = const Duration(milliseconds: 350),
  });

  @override
  State<RegionDropdownSelector> createState() => _RegionDropdownSelectorState();
}

class _RegionDropdownSelectorState extends State<RegionDropdownSelector>
    with SingleTickerProviderStateMixin {
  static const double _gap = 8;
  static const double _shadowInset = 14;
  static const double _screenMargin = 12;
  static const double _minPanelHeight = 160;

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final AnimationController _animation;
  late final CurvedAnimation _curve;
  bool _isOpen = false;
  String _query = '';

  Timer? _searchTimer;
  int _searchRequestId = 0;
  bool _isSearchingPlaces = false;
  bool _placeSearchFailed = false;
  List<GeoPlace> _places = const [];

  bool get _supportsPlaceSearch => widget.onPlaceSelected != null;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _curve = CurvedAnimation(
      parent: _animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(covariant RegionDropdownSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    widget.controller?._detach(this);
    _curve.dispose();
    _animation.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  RenderBox? get _targetBox {
    final renderObject = _targetKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox &&
        renderObject.attached &&
        renderObject.hasSize) {
      return renderObject;
    }
    return null;
  }

  double _spaceBelowTarget(MediaQueryData media) {
    final box = _targetBox;
    if (box == null) return widget.maxPanelHeight;
    final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    return media.size.height -
        media.viewInsets.bottom -
        media.viewPadding.bottom -
        bottom -
        _gap -
        _shadowInset -
        _screenMargin;
  }

  void _toggle() => _isOpen ? _close() : _open();

  void _resetSearchState() {
    _searchTimer?.cancel();
    _searchRequestId++;
    _query = '';
    _isSearchingPlaces = false;
    _placeSearchFailed = false;
    _places = const [];
  }

  Future<void> _open() async {
    if (_isOpen || !mounted) return;
    _searchController.clear();
    setState(() {
      _isOpen = true;
      _resetSearchState();
    });
    _portal.show();
    _animation.forward();
    await _revealTarget();
  }

  Future<void> _revealTarget() async {
    final targetContext = _targetKey.currentContext;
    if (targetContext == null || Scrollable.maybeOf(targetContext) == null) {
      return;
    }
    final media = MediaQuery.of(context);
    if (_spaceBelowTarget(media) >= widget.maxPanelHeight) return;
    await Scrollable.ensureVisible(
      targetContext,
      alignment: 0.08,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
    if (mounted && _isOpen) setState(() {});
  }

  Future<void> _close() async {
    if (!_isOpen) return;
    _searchTimer?.cancel();
    _searchFocus.unfocus();
    setState(() => _isOpen = false);
    await _animation.reverse();
    if (!mounted || _isOpen) return;
    _portal.hide();
    _searchController.clear();
    _resetSearchState();
  }

  void _select(RegionDropdownItem item) {
    widget.onSelected(item);
    _close();
  }

  void _selectPlace(GeoPlace place) {
    if (_supportsPlaceSearch) {
      try {
        ProviderScope.containerOf(
          context,
          listen: false,
        ).read(geoSearchHistoryProvider.notifier).add(place);
      } catch (_) {}
      widget.onPlaceSelected?.call(place);
    }
    _close();
  }

  void _selectLocal(LocalSearchHit hit) {
    widget.onLocalSelected?.call(hit);
    _close();
  }

  void _clearSearchedPlace() {
    widget.onClearSearchedPlace?.call();
    if (_isOpen) _close();
  }

  void _updateQuery(String value) {
    _searchTimer?.cancel();
    _searchRequestId++;
    final trimmed = value.trim();

    if (!_supportsPlaceSearch || trimmed.length < GeoSearchService.minQueryLength) {
      setState(() {
        _query = value;
        _isSearchingPlaces = false;
        _placeSearchFailed = false;
        _places = const [];
      });
      return;
    }

    setState(() {
      _query = value;
      _isSearchingPlaces = true;
      _placeSearchFailed = false;
    });
    _searchTimer = Timer(widget.searchDebounce, () => _searchPlaces(trimmed));
  }

  Future<void> _searchPlaces(String query) async {
    final id = ++_searchRequestId;
    try {
      final service = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(geoSearchServiceProvider);
      final result = await service.search(query, near: widget.searchNear);
      if (!mounted || id != _searchRequestId) return;
      setState(() {
        _isSearchingPlaces = false;
        _places = result.places;
        _placeSearchFailed = result.failed;
      });
    } catch (_) {
      if (!mounted || id != _searchRequestId) return;
      setState(() {
        _isSearchingPlaces = false;
        _places = const [];
        _placeSearchFailed = true;
      });
    }
  }

  void _clearQuery() {
    _searchController.clear();
    setState(_resetSearchState);
  }

  @override
  Widget build(BuildContext context) {
    final resetPrefix = widget.placeActionKeyPrefix ?? widget.keyPrefix;

    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close();
      },
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: _buildOverlay,
          child: KeyedSubtree(
            key: _targetKey,
            child: Semantics(
              button: true,
              expanded: _isOpen,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: widget.triggerKey,
                  borderRadius: BorderRadius.circular(
                    widget.triggerStyle == RegionDropdownTriggerStyle.prominent
                        ? 14.0
                        : 12.0,
                  ),
                  onTap: _toggle,
                  child: _RegionDropdownTrigger(
                    style: widget.triggerStyle,
                    label: widget.label,
                    value: widget.selectedLabel,
                    isOpen: _isOpen,
                    showBorder: widget.showTriggerBorder,
                    hasSearchedPlace: widget.hasSearchedPlace,
                    clearPlaceButtonKey: ValueKey(
                      '$resetPrefix-searched-place-clear',
                    ),
                    onClearSearchedPlace: widget.hasSearchedPlace
                        ? _clearSearchedPlace
                        : null,
                    trailing: widget.trailing,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final media = MediaQuery.of(overlayContext);
    final width = _targetBox?.size.width ?? 0;
    final available = _spaceBelowTarget(media);
    final maxHeight = available
        .clamp(_minPanelHeight, widget.maxPanelHeight)
        .toDouble();
    final filtered = RegionDropdownItem.filter(widget.items, _query);
    final trimmedQuery = _query.trim();
    final localHits =
        (widget.localSearch != null && trimmedQuery.isNotEmpty)
        ? widget.localSearch!(trimmedQuery)
        : const <LocalSearchHit>[];

    Widget buildPanel(List<GeoPlace> history, VoidCallback? onClearHistory) {
      return _RegionDropdownPanel(
        key: ValueKey('${widget.keyPrefix}-dropdown'),
        keyPrefix: widget.keyPrefix,
        items: filtered,
        selectedId: widget.selectedId,
        countSuffix: widget.countSuffix,
        maxHeight: maxHeight,
        searchController: _searchController,
        searchFocus: _searchFocus,
        searchHint: widget.searchHint,
        emptyText: widget.emptyText,
        query: trimmedQuery,
        onQueryChanged: _updateQuery,
        onClearQuery: _clearQuery,
        onSelected: _select,
        supportsPlaceSearch: _supportsPlaceSearch,
        hasSearchedPlace: widget.hasSearchedPlace,
        onClearSearchedPlace: widget.onClearSearchedPlace != null
            ? _clearSearchedPlace
            : null,
        history: history,
        onClearHistory: onClearHistory,
        localHits: localHits,
        onLocalSelected: widget.onLocalSelected != null ? _selectLocal : null,
        places: _places,
        isSearchingPlaces: _isSearchingPlaces,
        placeSearchFailed: _placeSearchFailed,
        onPlaceSelected: _supportsPlaceSearch ? _selectPlace : null,
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            key: ValueKey('${widget.keyPrefix}-dropdown-barrier'),
            behavior: HitTestBehavior.opaque,
            onTap: _close,
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          width: width + _shadowInset * 2,
          child: CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomLeft,
            offset: const Offset(-_shadowInset, _gap),
            child: FadeTransition(
              opacity: _curve,
              child: SizeTransition(
                sizeFactor: _curve,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    _shadowInset,
                    0,
                    _shadowInset,
                    _shadowInset,
                  ),
                  child: _supportsPlaceSearch
                      ? Consumer(
                          builder: (_, ref, _) {
                            final history = ref.watch(geoSearchHistoryProvider);
                            return buildPanel(
                              history,
                              () => ref
                                  .read(geoSearchHistoryProvider.notifier)
                                  .clear(),
                            );
                          },
                        )
                      : buildPanel(const [], null),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RegionDropdownTrigger extends StatelessWidget {
  final RegionDropdownTriggerStyle style;
  final String label;
  final String value;
  final bool isOpen;
  final bool showBorder;
  final bool hasSearchedPlace;
  final Key clearPlaceButtonKey;
  final VoidCallback? onClearSearchedPlace;
  final Widget? trailing;

  const _RegionDropdownTrigger({
    required this.style,
    required this.label,
    required this.value,
    required this.isOpen,
    required this.showBorder,
    required this.hasSearchedPlace,
    required this.clearPlaceButtonKey,
    required this.onClearSearchedPlace,
    required this.trailing,
  });

  bool get _isProminent => style == RegionDropdownTriggerStyle.prominent;

  @override
  Widget build(BuildContext context) {
    final radius = _isProminent ? 14.0 : 12.0;
    final iconBox = _isProminent ? 38.0 : 32.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: _isProminent
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder
            ? Border.all(
                color: isOpen ? AppColors.brandBlue : AppColors.slateBorder,
              )
            : null,
        boxShadow: _isProminent
            ? null
            : const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            width: iconBox,
            height: iconBox,
            decoration: BoxDecoration(
              color: AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(_isProminent ? 10 : 8),
            ),
            child: Icon(
              hasSearchedPlace
                  ? Icons.travel_explore_rounded
                  : Icons.location_on_rounded,
              size: _isProminent ? 20 : 18,
              color: AppColors.brandBlue,
            ),
          ),
          SizedBox(width: _isProminent ? 12 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: _isProminent
                      ? GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextMuted,
                        )
                      : GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slateTextMuted,
                          letterSpacing: 0.5,
                        ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: _isProminent ? 14 : 13,
                    fontWeight: _isProminent
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ],
            ),
          ),
          if (onClearSearchedPlace != null) ...[
            const SizedBox(width: 4),
            IconButton(
              key: clearPlaceButtonKey,
              tooltip: 'Kembali ke wilayah semula',
              onPressed: onClearSearchedPlace,
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              icon: const Icon(
                Icons.my_location_rounded,
                size: 18,
                color: AppColors.brandBlue,
              ),
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(width: 6),
            trailing!,
            const SizedBox(width: 4),
          ],
          AnimatedRotation(
            turns: isOpen ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: isOpen ? AppColors.brandBlue : AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionDropdownPanel extends StatelessWidget {
  final String keyPrefix;
  final List<RegionDropdownItem> items;
  final String selectedId;
  final String countSuffix;
  final double maxHeight;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final String searchHint;
  final String emptyText;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<RegionDropdownItem> onSelected;
  final bool supportsPlaceSearch;
  final bool hasSearchedPlace;
  final VoidCallback? onClearSearchedPlace;
  final List<GeoPlace> history;
  final VoidCallback? onClearHistory;
  final List<LocalSearchHit> localHits;
  final ValueChanged<LocalSearchHit>? onLocalSelected;
  final List<GeoPlace> places;
  final bool isSearchingPlaces;
  final bool placeSearchFailed;
  final ValueChanged<GeoPlace>? onPlaceSelected;

  const _RegionDropdownPanel({
    super.key,
    required this.keyPrefix,
    required this.items,
    required this.selectedId,
    required this.countSuffix,
    required this.maxHeight,
    required this.searchController,
    required this.searchFocus,
    required this.searchHint,
    required this.emptyText,
    required this.query,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onSelected,
    required this.supportsPlaceSearch,
    required this.hasSearchedPlace,
    required this.onClearSearchedPlace,
    required this.history,
    required this.onClearHistory,
    required this.localHits,
    required this.onLocalSelected,
    required this.places,
    required this.isSearchingPlaces,
    required this.placeSearchFailed,
    required this.onPlaceSelected,
  });

  bool get _hasQuery => query.isNotEmpty;

  bool get _showOsmAttribution =>
      supportsPlaceSearch &&
      (places.isNotEmpty || (!_hasQuery && history.isNotEmpty));

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(18));
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: radius,
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: _buildSearchField(),
            ),
            // Its own clipped Material, or the rows' Ink paints over the
            // search field while scrolling.
            Flexible(
              child: Material(
                color: AppColors.transparent,
                clipBehavior: Clip.hardEdge,
                child: _buildBody(),
              ),
            ),
            if (_showOsmAttribution)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.slateBorder),
                  ),
                ),
                alignment: Alignment.centerRight,
                child: Text(
                  '© OpenStreetMap contributors',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    const fieldRadius = BorderRadius.all(Radius.circular(12));
    return SizedBox(
      height: 44,
      child: TextField(
        key: ValueKey('$keyPrefix-search'),
        controller: searchController,
        focusNode: searchFocus,
        onChanged: onQueryChanged,
        textInputAction: TextInputAction.search,
        cursorColor: AppColors.brandBlue,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: AppColors.slateTextDark,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.pageBackgroundAlt,
          hintText: searchHint,
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.slateTextLight,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.brandBlue,
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 38,
            minHeight: 38,
          ),
          suffixIcon: _hasQuery
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSearchingPlaces)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ),
                    IconButton(
                      key: ValueKey('$keyPrefix-search-clear'),
                      tooltip: 'Hapus pencarian',
                      onPressed: onClearQuery,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                )
              : null,
          border: const OutlineInputBorder(
            borderRadius: fieldRadius,
            borderSide: BorderSide(color: AppColors.slateBorder),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: fieldRadius,
            borderSide: BorderSide(color: AppColors.slateBorder),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: fieldRadius,
            borderSide: BorderSide(color: AppColors.brandBlue, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (!supportsPlaceSearch) {
      if (items.isEmpty) return _buildEmpty();
      return ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        itemCount: items.length,
        itemBuilder: (context, index) => _buildOption(items[index]),
      );
    }

    final children = <Widget>[];

    if (!_hasQuery) {
      if (hasSearchedPlace && onClearSearchedPlace != null) {
        children.add(_buildResetPlaceTile());
        children.add(const SizedBox(height: 6));
      }
      if (history.isNotEmpty) {
        children.add(
          _buildSectionHeader(
            'PENCARIAN TERAKHIR',
            trailing: GestureDetector(
              onTap: onClearHistory,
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
        for (final place in history.take(4)) {
          children.add(_buildPlaceTile(place, isHistory: true));
        }
        children.add(const SizedBox(height: 8));
      }
      if (items.isNotEmpty) {
        children.add(_buildSectionHeader('WILAYAH TERSEDIA'));
        for (final item in items) {
          children.add(_buildOption(item));
        }
      }
    } else {
      if (items.isNotEmpty) {
        children.add(_buildSectionHeader('WILAYAH TERSEDIA'));
        for (final item in items) {
          children.add(_buildOption(item));
        }
      }

      if (localHits.isNotEmpty && onLocalSelected != null) {
        if (children.isNotEmpty) children.add(const SizedBox(height: 8));
        children.add(_buildSectionHeader('DESTINASI TERDAFTAR'));
        for (final hit in localHits) {
          children.add(_buildLocalHitTile(hit));
        }
      }

      final hasEnoughChars = query.length >= GeoSearchService.minQueryLength;
      if (hasEnoughChars) {
        if (children.isNotEmpty) children.add(const SizedBox(height: 8));
        if (isSearchingPlaces) {
          children.add(_buildSectionHeader('TEMPAT LAINNYA'));
          children.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.brandBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Mencari tempat…',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (placeSearchFailed && children.isNotEmpty) {
          children.add(_buildSectionHeader('TEMPAT LAINNYA'));
          children.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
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
                      'Pencarian tempat gagal. Periksa koneksi internet.',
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
        } else if (places.isNotEmpty) {
          children.add(_buildSectionHeader('TEMPAT LAINNYA'));
          for (final place in places) {
            children.add(_buildPlaceTile(place, isHistory: false));
          }
        }
      } else if (children.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 16),
            child: Text(
              'Ketik minimal ${GeoSearchService.minQueryLength} huruf untuk mencari tempat lain.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
              ),
            ),
          ),
        );
      }
    }

    if (children.isEmpty) {
      return _buildEmpty();
    }

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: children,
    );
  }

  Widget _buildSectionHeader(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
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

  Widget _buildResetPlaceTile() {
    return InkWell(
      onTap: onClearSearchedPlace,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.brandBluePastel.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.brandBlue.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.my_location_rounded,
              size: 18,
              color: AppColors.brandBlue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Kembali ke wilayah semula',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceTile(GeoPlace place, {required bool isHistory}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: () => onPlaceSelected?.call(place),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.pageBackgroundAlt.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.brandBluePastel,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isHistory
                      ? Icons.history_rounded
                      : Icons.travel_explore_rounded,
                  size: 17,
                  color: AppColors.brandBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    if (place.subtitle.isNotEmpty)
                      Text(
                        place.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.north_west_rounded,
                size: 15,
                color: AppColors.slateTextLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocalHitTile(LocalSearchHit hit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: () => onLocalSelected?.call(hit),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.brandBluePastel,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.place_rounded,
                  size: 17,
                  color: AppColors.brandBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      hit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    if (hit.subtitle.isNotEmpty)
                      Text(
                        hit.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 28,
            color: AppColors.slateTextLight,
          ),
          const SizedBox(height: 6),
          Text(
            emptyText,
            key: ValueKey('$keyPrefix-empty'),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMuted,
            ),
          ),
          if (placeSearchFailed) ...[
            const SizedBox(height: 4),
            Text(
              'Periksa koneksi internet untuk hasil tempat lainnya.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.slateTextLight,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(RegionDropdownItem item) {
    final isSelected = item.id == selectedId;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: InkWell(
        key: ValueKey('$keyPrefix-option-${item.id}'),
        onTap: () => onSelected(item),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.brandBluePastel.withValues(alpha: 0.5)
                : AppColors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(
                item.isAll ? Icons.public_rounded : Icons.location_on_rounded,
                size: 20,
                color: isSelected
                    ? AppColors.brandBlue
                    : AppColors.slateTextMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.brandBlue
                        : AppColors.slateTextDark,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.brandBluePastel
                      : AppColors.slateDivider,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${item.count} $countSuffix',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.brandBlue
                        : AppColors.slateTextMuted,
                  ),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: AppColors.brandBlue,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
