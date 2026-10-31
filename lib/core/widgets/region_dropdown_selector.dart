import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    this.maxPanelHeight = 340,
    this.searchHint = 'Cari lokasi…',
    this.emptyText = 'Lokasi tidak ditemukan',
  });

  @override
  State<RegionDropdownSelector> createState() => _RegionDropdownSelectorState();
}

class _RegionDropdownSelectorState extends State<RegionDropdownSelector>
    with SingleTickerProviderStateMixin {
  static const double _gap = 8;
  static const double _shadowInset = 14;
  static const double _screenMargin = 12;
  static const double _minPanelHeight = 150;

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final AnimationController _animation;
  late final CurvedAnimation _curve;
  bool _isOpen = false;
  String _query = '';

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

  Future<void> _open() async {
    if (_isOpen || !mounted) return;
    _searchController.clear();
    setState(() {
      _isOpen = true;
      _query = '';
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
    _searchFocus.unfocus();
    setState(() => _isOpen = false);
    await _animation.reverse();
    if (!mounted || _isOpen) return;
    _portal.hide();
    _searchController.clear();
    _query = '';
  }

  void _select(RegionDropdownItem item) {
    widget.onSelected(item);
    _close();
  }

  void _updateQuery(String value) => setState(() => _query = value);

  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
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
                  child: _RegionDropdownPanel(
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
                    hasQuery: _query.isNotEmpty,
                    onQueryChanged: _updateQuery,
                    onClearQuery: _clearQuery,
                    onSelected: _select,
                  ),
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
  final Widget? trailing;

  const _RegionDropdownTrigger({
    required this.style,
    required this.label,
    required this.value,
    required this.isOpen,
    required this.showBorder,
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
              Icons.location_on_rounded,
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
          if (trailing != null) ...[
            const SizedBox(width: 8),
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
  final bool hasQuery;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<RegionDropdownItem> onSelected;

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
    required this.hasQuery,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(18));
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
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
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: AppColors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                child: _buildSearchField(),
              ),
              Flexible(child: items.isEmpty ? _buildEmpty() : _buildList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    const fieldRadius = BorderRadius.all(Radius.circular(12));
    return SizedBox(
      height: 42,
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
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.slateTextMuted,
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 38,
            minHeight: 38,
          ),
          suffixIcon: hasQuery
              ? IconButton(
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

  Widget _buildList() {
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildOption(items[index]),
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
