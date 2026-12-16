import 'package:flutter/material.dart';
import 'package:viaja_app/core/data/category_visuals.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class CategoryPopupOption<T> {
  final T value;
  final String label;
  final String? icon;
  final String? hexColor;
  final bool enabled;

  const CategoryPopupOption({
    required this.value,
    required this.label,
    this.icon,
    this.hexColor,
    this.enabled = true,
  });
}

/// Shared popup selector with clickable category chips and icons.
class CategoryPopupSelector<T> extends StatelessWidget {
  final List<CategoryPopupOption<T>> options;
  final List<T> selectedValues;
  final ValueChanged<List<T>> onChanged;
  final String allLabel;
  final String placeholder;
  final bool multiSelect;
  final bool compact;
  final String? errorText;

  const CategoryPopupSelector({
    super.key,
    required this.options,
    required this.selectedValues,
    required this.onChanged,
    required this.allLabel,
    this.placeholder = 'Pilih kategori',
    this.multiSelect = false,
    this.compact = false,
    this.errorText,
  });

  List<CategoryPopupOption<T>> get _selectedOptions {
    if (selectedValues.isEmpty) return const [];
    final selectedSet = selectedValues.toSet();
    return [
      for (final option in options)
        if (selectedSet.contains(option.value)) option,
    ];
  }

  CategoryVisual _visualForOption(CategoryPopupOption<T> option) {
    final fallback = resolveCategoryVisual(option.label);
    return CategoryVisual(
      color: CategoryVisuals.colorFromHex(
        option.hexColor,
        fallback: fallback.color,
      ),
      icon: CategoryVisuals.iconFor(option.icon, fallback: fallback.icon),
    );
  }

  Future<void> _openPopup(BuildContext context) async {
    final result = await showViajaAdaptivePicker<List<T>>(
      context: context,
      maxDialogWidth: 460,
      builder: (context) => _CategoryPopupDialog<T>(
        options: options,
        selectedValues: selectedValues,
        allLabel: allLabel,
        multiSelect: multiSelect,
      ),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final emptyLabel = multiSelect ? allLabel : placeholder;
    final selectedOptions = _selectedOptions;

    if (compact) {
      final activeVisual = selectedOptions.isEmpty
          ? null
          : _visualForOption(selectedOptions.first);
      return Tooltip(
        message: selectedOptions.isEmpty
            ? emptyLabel
            : selectedOptions.map((o) => o.label).join(', '),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _openPopup(context),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: activeVisual == null
                  ? context.cardBg
                  : activeVisual.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: activeVisual == null
                    ? context.dividerColor
                    : activeVisual.color.withValues(alpha: 0.45),
              ),
            ),
            child: Icon(
              activeVisual?.icon ?? Icons.filter_alt_outlined,
              size: 18,
              color: activeVisual?.color ?? context.textPrimary,
            ),
          ),
        ),
      );
    }

    return InputDecorator(
      decoration: InputDecoration(
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.borderColor),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openPopup(context),
        child: Row(
          children: [
            Expanded(
              child: selectedOptions.isEmpty
                  ? Row(
                      children: [
                        Icon(
                          Icons.sell_outlined,
                          size: 16,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            emptyLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final option in selectedOptions)
                          CategoryChip(
                            label: option.label,
                            icon: option.icon,
                            hexColor: option.hexColor,
                            onTap: () => _openPopup(context),
                            onRemove: multiSelect
                                ? () => onChanged(
                                    selectedValues
                                        .where((v) => v != option.value)
                                        .toList(),
                                  )
                                : () => onChanged(const []),
                          ),
                      ],
                    ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.tune_rounded,
              size: 18,
              color: selectedOptions.isEmpty
                  ? context.textMuted
                  : context.brandColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPopupDialog<T> extends StatefulWidget {
  final List<CategoryPopupOption<T>> options;
  final List<T> selectedValues;
  final String allLabel;
  final bool multiSelect;

  const _CategoryPopupDialog({
    required this.options,
    required this.selectedValues,
    required this.allLabel,
    required this.multiSelect,
  });

  @override
  State<_CategoryPopupDialog<T>> createState() =>
      _CategoryPopupDialogState<T>();
}

class _CategoryPopupDialogState<T> extends State<_CategoryPopupDialog<T>> {
  late Set<T> _selected;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedValues.toSet();
  }

  List<CategoryPopupOption<T>> get _filteredOptions {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return widget.options
        .where((o) => o.label.toLowerCase().contains(query))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredOptions;
    final isPopup = ResponsiveLayout.isTabletOrDesktop(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final content = Column(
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
                color: context.dividerColor,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ],
        // Header
        Padding(
          padding: EdgeInsets.fromLTRB(20, isPopup ? 18 : 14, 12, 14),
          child: Row(
            children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: context.brandColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.brandColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.sell_rounded,
                      size: 18,
                      color: context.brandColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih Kategori',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.multiSelect
                              ? 'Klik satu atau beberapa kategori'
                              : 'Klik salah satu kategori',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => AppNav.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    color: context.textMuted,
                    tooltip: 'Tutup',
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: context.dividerColor),

            // Search & toolbar
            if (widget.options.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Cari kategori...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: context.textMuted,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: context.textMuted,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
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
                      ),
                    ),
                    if (widget.multiSelect) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ActionChip(
                            label: Text(
                              widget.allLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            backgroundColor: _selected.isEmpty
                                ? context.brandColor.withValues(alpha: 0.12)
                                : context.cardBg,
                            side: BorderSide(
                              color: _selected.isEmpty
                                  ? context.brandColor
                                  : context.borderColor,
                            ),
                            onPressed: () => setState(_selected.clear),
                          ),
                          const Spacer(),
                          Text(
                            '${_selected.length} dipilih',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

            // Clickable Category Chips Grid
            Flexible(
              child: widget.options.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Tidak ada kategori',
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textMuted,
                          ),
                        ),
                      ),
                    )
                  : filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Tidak ada kategori yang cocok',
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textMuted,
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in filtered)
                            _PopupCategoryChip<T>(
                              option: option,
                              selected: _selected.contains(option.value),
                              onTap: !option.enabled
                                  ? null
                                  : () {
                                      if (!widget.multiSelect) {
                                        AppNav.pop(context, [option.value]);
                                        return;
                                      }
                                      setState(() {
                                        if (_selected.contains(option.value)) {
                                          _selected.remove(option.value);
                                        } else {
                                          _selected.add(option.value);
                                        }
                                      });
                                    },
                            ),
                        ],
                      ),
                    ),
            ),

            // Footer
            if (widget.multiSelect) ...[
              Divider(height: 1, color: context.dividerColor),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => AppNav.pop(context),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () =>
                          AppNav.pop(context, _selected.toList()),
                      child: const Text('Terapkan'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );

    if (isPopup) {
      return content;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.82),
        child: content,
      ),
    );
  }
}

class _PopupCategoryChip<T> extends StatelessWidget {
  final CategoryPopupOption<T> option;
  final bool selected;
  final VoidCallback? onTap;

  const _PopupCategoryChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fallbackVisual = resolveCategoryVisual(option.label);
    final color = CategoryVisuals.colorFromHex(
      option.hexColor,
      fallback: fallbackVisual.color,
    );
    final iconData = CategoryVisuals.iconFor(
      option.icon,
      fallback: fallbackVisual.icon,
    );

    return Material(
      color: selected ? color.withValues(alpha: 0.12) : context.cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : context.borderColor,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(iconData, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                option.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: option.enabled
                      ? context.textPrimary
                      : context.textMuted,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_circle_rounded, size: 16, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
