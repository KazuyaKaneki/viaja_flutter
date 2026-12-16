import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Option item displayed inside [SearchableSelectorField] and
/// [showViajaSearchableSelector].
class SearchableSelectorOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final String? badgeText;
  final IconData? icon;
  final String? searchKeywords;

  const SearchableSelectorOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.badgeText,
    this.icon,
    this.searchKeywords,
  });

  bool matches(String normalizedQuery) {
    if (normalizedQuery.isEmpty) return true;
    if (label.toLowerCase().contains(normalizedQuery)) return true;
    if (subtitle != null && subtitle!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    if (badgeText != null &&
        badgeText!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    if (searchKeywords != null &&
        searchKeywords!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    return false;
  }
}

/// One page returned by a remote paginated [SearchableSelectorLoader].
class SearchableSelectorPage<T> {
  final List<SearchableSelectorOption<T>> items;
  final bool hasMore;

  const SearchableSelectorPage({required this.items, required this.hasMore});
}

typedef SearchableSelectorLoader<T> =
    Future<SearchableSelectorPage<T>> Function(String query, int page);

/// Opens a responsive single-select list:
/// - Usable bottom sheet on mobile (`< 600 px`)
/// - Centered popup dialog on tablet and desktop (`>= 600 px`)
///
/// Supports either static [options] or paginated backend loading via [loadPage].
Future<SearchableSelectorOption<T>?> showViajaSearchableSelector<T>({
  required BuildContext context,
  required String title,
  List<SearchableSelectorOption<T>> options = const [],
  SearchableSelectorLoader<T>? loadPage,
  T? selectedValue,
  String? subtitle,
  String searchHint = 'Cari…',
  String emptyMessage = 'Data tidak ditemukan',
  bool searchable = true,
  IconData headerIcon = Icons.list_alt_rounded,
  Duration searchDebounce = const Duration(milliseconds: 350),
}) async {
  return showViajaAdaptivePicker<SearchableSelectorOption<T>>(
    context: context,
    maxDialogWidth: 500,
    builder: (_) => _SearchableSelectorContent<T>(
      title: title,
      subtitle: subtitle,
      options: options,
      loadPage: loadPage,
      selectedValue: selectedValue,
      searchHint: searchHint,
      emptyMessage: emptyMessage,
      searchable: searchable,
      headerIcon: headerIcon,
      searchDebounce: searchDebounce,
    ),
  );
}

/// Form-compatible single-select trigger that opens a responsive bottom sheet
/// on mobile and a popup dialog on tablet/desktop, with built-in search and
/// optional paginated remote loading via [loadPage].
class SearchableSelectorField<T> extends StatefulWidget {
  final Key? fieldKey;
  final T? value;
  final List<SearchableSelectorOption<T>> options;
  final SearchableSelectorLoader<T>? loadPage;
  final SearchableSelectorOption<T>? selectedOption;
  final ValueChanged<T>? onChanged;
  final ValueChanged<SearchableSelectorOption<T>>? onOptionSelected;
  final String title;
  final String? sheetSubtitle;
  final String placeholder;
  final String searchHint;
  final String emptyMessage;
  final bool enabled;
  final bool searchable;
  final InputDecoration? decoration;
  final FormFieldValidator<T>? validator;
  final IconData headerIcon;

  const SearchableSelectorField({
    super.key,
    this.fieldKey,
    required this.value,
    this.options = const [],
    this.loadPage,
    this.selectedOption,
    required this.onChanged,
    this.onOptionSelected,
    required this.title,
    this.sheetSubtitle,
    required this.placeholder,
    this.searchHint = 'Cari…',
    this.emptyMessage = 'Data tidak ditemukan',
    this.enabled = true,
    this.searchable = true,
    this.decoration,
    this.validator,
    this.headerIcon = Icons.search_rounded,
  });

  @override
  State<SearchableSelectorField<T>> createState() =>
      _SearchableSelectorFieldState<T>();
}

class _SearchableSelectorFieldState<T>
    extends State<SearchableSelectorField<T>> {
  SearchableSelectorOption<T>? _lastPickedOption;

  SearchableSelectorOption<T>? _resolveSelected(T? currentValue) {
    if (widget.selectedOption != null &&
        widget.selectedOption!.value == currentValue) {
      return widget.selectedOption;
    }
    if (_lastPickedOption != null && _lastPickedOption!.value == currentValue) {
      return _lastPickedOption;
    }
    for (final option in widget.options) {
      if (option.value == currentValue) return option;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      key: widget.fieldKey,
      initialValue: widget.value,
      validator: widget.validator,
      enabled: widget.enabled,
      builder: (field) {
        if (field.value != widget.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (field.mounted) {
              field.didChange(widget.value);
            }
          });
        }

        final selected = _resolveSelected(widget.value);
        final displayLabel = selected == null
            ? widget.placeholder
            : (selected.subtitle != null && selected.subtitle!.isNotEmpty
                  ? '${selected.label} · ${selected.subtitle}'
                  : selected.label);

        final effectiveDecoration =
            (widget.decoration ??
                    InputDecoration(
                      filled: true,
                      fillColor: context.pageBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: context.borderColor,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: context.borderColor,
                        ),
                      ),
                    ))
                .copyWith(hintText: null, errorText: field.errorText);

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap:
              widget.enabled &&
                  (widget.onChanged != null || widget.onOptionSelected != null)
              ? () async {
                  final picked = await showViajaSearchableSelector<T>(
                    context: context,
                    title: widget.title,
                    subtitle: widget.sheetSubtitle,
                    options: widget.options,
                    loadPage: widget.loadPage,
                    selectedValue: widget.value,
                    searchHint: widget.searchHint,
                    emptyMessage: widget.emptyMessage,
                    searchable: widget.searchable,
                    headerIcon: widget.headerIcon,
                  );
                  if (picked == null) return;
                  if (mounted) {
                    setState(() => _lastPickedOption = picked);
                  }
                  field.didChange(picked.value);
                  widget.onOptionSelected?.call(picked);
                  widget.onChanged?.call(picked.value);
                }
              : null,
          child: InputDecorator(
            decoration: effectiveDecoration,
            isEmpty: selected == null,
            child: Row(
              children: [
                if (selected?.icon != null) ...[
                  Icon(selected!.icon, size: 18, color: AppColors.brandBlue),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    displayLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: selected == null
                          ? FontWeight.w400
                          : FontWeight.w500,
                      color: !widget.enabled
                          ? context.textMuted
                          : (selected == null
                                ? context.textMuted
                                : context.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: widget.enabled
                      ? AppColors.slateTextMuted
                      : AppColors.slateDivider,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SearchableSelectorContent<T> extends StatefulWidget {
  final String title;
  final String? subtitle;
  final List<SearchableSelectorOption<T>> options;
  final SearchableSelectorLoader<T>? loadPage;
  final T? selectedValue;
  final String searchHint;
  final String emptyMessage;
  final bool searchable;
  final IconData headerIcon;
  final Duration searchDebounce;

  const _SearchableSelectorContent({
    required this.title,
    required this.subtitle,
    required this.options,
    required this.loadPage,
    required this.selectedValue,
    required this.searchHint,
    required this.emptyMessage,
    required this.searchable,
    required this.headerIcon,
    required this.searchDebounce,
  });

  @override
  State<_SearchableSelectorContent<T>> createState() =>
      _SearchableSelectorContentState<T>();
}

class _SearchableSelectorContentState<T>
    extends State<_SearchableSelectorContent<T>> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _query = '';
  Timer? _debounce;
  int _requestId = 0;

  final List<SearchableSelectorOption<T>> _remoteItems = [];
  final Set<T> _seenValues = {};
  int _currentPage = 0;
  bool _hasMore = false;
  bool _isLoadingInitial = false;
  bool _isLoadingMore = false;
  bool _initialError = false;
  bool _loadMoreError = false;

  bool get _isRemote => widget.loadPage != null;

  @override
  void initState() {
    super.initState();
    if (_isRemote) {
      _scrollController.addListener(_onScroll);
      _fetchPage(page: 1, reset: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_isRemote || !_scrollController.hasClients) return;
    if (_isLoadingInitial || _isLoadingMore || !_hasMore || _loadMoreError) {
      return;
    }
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _fetchPage(page: _currentPage + 1, reset: false);
    }
  }

  Future<void> _fetchPage({required int page, required bool reset}) async {
    final loader = widget.loadPage;
    if (loader == null) return;
    if (!reset && (_isLoadingInitial || _isLoadingMore || !_hasMore)) return;

    final requestId = reset ? ++_requestId : _requestId;
    final querySnapshot = _query.trim();

    setState(() {
      if (reset) {
        _isLoadingInitial = true;
        _isLoadingMore = false;
        _initialError = false;
        _loadMoreError = false;
        _currentPage = 0;
        _hasMore = true;
        _remoteItems.clear();
        _seenValues.clear();
      } else {
        _isLoadingMore = true;
        _loadMoreError = false;
      }
    });

    try {
      final result = await loader(querySnapshot, page);
      if (!mounted || requestId != _requestId) return;

      setState(() {
        for (final item in result.items) {
          if (_seenValues.add(item.value)) {
            _remoteItems.add(item);
          }
        }
        _currentPage = page;
        _hasMore = result.hasMore;
        _isLoadingInitial = false;
        _isLoadingMore = false;
        _initialError = false;
        _loadMoreError = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoadingInitial = false;
        _isLoadingMore = false;
        if (reset) {
          _initialError = true;
        } else {
          _loadMoreError = true;
        }
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
    if (!_isRemote) return;
    _debounce?.cancel();
    _debounce = Timer(widget.searchDebounce, () {
      if (mounted) {
        _fetchPage(page: 1, reset: true);
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _debounce?.cancel();
    setState(() => _query = '');
    if (_isRemote) {
      _fetchPage(page: 1, reset: true);
    }
  }

  List<SearchableSelectorOption<T>> get _visibleItems {
    if (_isRemote) return _remoteItems;
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    return widget.options
        .where((option) => option.matches(q))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final isPopup = ResponsiveLayout.isTabletOrDesktop(context);
    final items = _visibleItems;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final showFooterSlot = _isRemote && (_isLoadingMore || _loadMoreError);

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isPopup) ...[
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.slateDivider,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ],
        Padding(
          padding: EdgeInsets.fromLTRB(20, isPopup ? 18 : 14, 12, 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.brandBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  widget.headerIcon,
                  size: 18,
                  color: AppColors.brandBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    if (widget.subtitle != null &&
                        widget.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(
                  Icons.close_rounded,
                  color: context.textMuted,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: context.dividerColor),
        if (widget.searchable)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              autofocus: isPopup,
              onChanged: _onSearchChanged,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: context.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: context.textMuted,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: context.textMuted,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textMuted,
                        ),
                        onPressed: _clearSearch,
                      ),
                filled: true,
                fillColor: context.pageBg,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.borderColor),
                ),
              ),
            ),
          ),
        if (_isLoadingInitial)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: ViajaLottie(
                asset: ViajaLottieAssets.loadingPaperplane,
                width: 84,
                height: 84,
                fallback: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.brandBlue,
                ),
              ),
            ),
          )
        else if (_initialError)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ViajaLottie(
                  asset: ViajaLottieAssets.connectionError,
                  width: 84,
                  height: 84,
                  repeat: false,
                  fallback: Icon(
                    Icons.wifi_off_rounded,
                    size: 36,
                    color: AppColors.slateTextLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Gagal memuat data. Periksa koneksi Anda.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => _fetchPage(page: 1, reset: true),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          )
        else if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ViajaLottie(
                  asset: ViajaLottieAssets.emptySearch,
                  width: 92,
                  height: 92,
                  fallback: Icon(
                    Icons.search_off_rounded,
                    size: 36,
                    color: AppColors.slateTextLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.emptyMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          )
        else
          Flexible(
            child: ListView.separated(
              controller: _scrollController,
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
              itemCount: items.length + (showFooterSlot ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                if (index >= items.length) {
                  if (_loadMoreError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: TextButton.icon(
                          onPressed: () => _fetchPage(
                            page: _currentPage + 1,
                            reset: false,
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Gagal memuat. Coba lagi'),
                        ),
                      ),
                    );
                  }
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  );
                }

                final option = items[index];
                final isSelected = option.value == widget.selectedValue;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.of(context).pop(option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandBlue.withValues(alpha: 0.08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.brandBlue.withValues(alpha: 0.35)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        if (option.icon != null) ...[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.brandColor.withValues(alpha: 0.16)
                                  : context.subtleBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              option.icon,
                              size: 18,
                              color: isSelected
                                  ? context.brandColor
                                  : context.textMuted,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.label,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? context.brandColor
                                      : context.textPrimary,
                                ),
                              ),
                              if (option.subtitle != null &&
                                  option.subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  option.subtitle!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (option.badgeText != null &&
                            option.badgeText!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDarkMode
                                  ? context.brandColor.withValues(alpha: 0.16)
                                  : AppColors.skyBlueBadge,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              option.badgeText!,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: context.brandColor,
                              ),
                            ),
                          ),
                        ],
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: AppColors.brandBlue,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );

    if (isPopup) {
      return body;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.82),
        child: body,
      ),
    );
  }
}
