import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/category_visuals.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class CategoryPopupOption<T> {
  final T value;
  final String label;
  final bool enabled;

  const CategoryPopupOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });
}

/// Shared icon-rich selector for category fields and category filters across
/// Exploration, Gallery, and Destination Submission forms.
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

  String get _selectionLabel {
    if (selectedValues.isEmpty) return allLabel;
    if (multiSelect && selectedValues.length > 1) {
      return '${selectedValues.length} kategori dipilih';
    }
    return options
            .where((option) => option.value == selectedValues.first)
            .map((option) => option.label)
            .firstOrNull ??
        placeholder;
  }

  CategoryVisual get _triggerVisual {
    if (selectedValues.isEmpty) {
      return const CategoryVisual(
        color: AppColors.brandBlue,
        icon: Icons.apps_rounded,
      );
    }
    if (multiSelect && selectedValues.length > 1) {
      return const CategoryVisual(
        color: AppColors.brandBlue,
        icon: Icons.filter_list_rounded,
      );
    }
    final label = options
        .where((option) => option.value == selectedValues.first)
        .map((option) => option.label)
        .firstOrNull;
    return resolveCategoryVisual(label);
  }

  Future<void> _showSingleSelect(BuildContext context) async {
    final result = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SingleCategorySheet<T>(
        options: options,
        selectedValue: selectedValues.isEmpty ? null : selectedValues.first,
      ),
    );
    if (result != null) onChanged([result]);
  }

  Future<void> _showMultiSelect(BuildContext context) async {
    final result = await showModalBottomSheet<List<T>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _MultiCategorySheet<T>(
        options: options,
        selectedValues: selectedValues,
        allLabel: allLabel,
      ),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final label = selectedValues.isEmpty && !multiSelect
        ? placeholder
        : _selectionLabel;
    final hasSelection = selectedValues.isNotEmpty || multiSelect;

    if (compact) {
      return Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _showSingleSelect(context),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: selectedValues.isEmpty
                    ? AppColors.cardWhite
                    : _triggerVisual.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selectedValues.isEmpty
                      ? AppColors.slateDivider
                      : _triggerVisual.color.withValues(alpha: 0.45),
                ),
              ),
              child: Icon(
                selectedValues.isEmpty
                    ? Icons.filter_alt_outlined
                    : _triggerVisual.icon,
                size: 18,
                color: selectedValues.isEmpty
                    ? AppColors.slateTextDark
                    : _triggerVisual.color,
              ),
            ),
          ),
        ),
      );
    }

    final triggerVisual = _triggerVisual;
    return InputDecorator(
      decoration: InputDecoration(
        errorText: errorText,
        filled: true,
        fillColor: AppColors.cardWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => multiSelect
              ? _showMultiSelect(context)
              : _showSingleSelect(context),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: triggerVisual.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  triggerVisual.icon,
                  size: 16,
                  color: triggerVisual.color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: hasSelection
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: hasSelection
                        ? AppColors.slateTextDark
                        : AppColors.slateTextMuted,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.slateTextMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String title;
  final String? badgeText;

  const _SheetHeader({required this.title, this.badgeText});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.slateBorderLight,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText!,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandBlueDark,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.slateDivider,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.slateDivider),
      ],
    );
  }
}

class _CategoryOptionTile extends StatelessWidget {
  final String label;
  final CategoryVisual visual;
  final bool selected;
  final bool enabled;
  final bool showCheckbox;
  final VoidCallback? onTap;

  const _CategoryOptionTile({
    required this.label,
    required this.visual,
    required this.selected,
    this.enabled = true,
    this.showCheckbox = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = enabled
        ? visual.color.withValues(alpha: 0.14)
        : AppColors.slateDivider;
    final iconColor = enabled ? visual.color : AppColors.slateTextLight;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? AppColors.brandBluePastel.withValues(alpha: 0.45)
            : AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppColors.brandBlue.withValues(alpha: 0.55)
                    : AppColors.slateBorder,
                width: selected ? 1.4 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(visual.icon, size: 19, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: enabled
                          ? (selected
                                ? AppColors.brandBlueDark
                                : AppColors.slateTextDark)
                          : AppColors.slateTextLight,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (showCheckbox)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.brandBlue
                          : AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: selected
                            ? AppColors.brandBlue
                            : AppColors.slateBorderLight,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: AppColors.cardWhite,
                          )
                        : null,
                  )
                else if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: AppColors.brandBlue,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SingleCategorySheet<T> extends StatelessWidget {
  final List<CategoryPopupOption<T>> options;
  final T? selectedValue;

  const _SingleCategorySheet({required this.options, this.selectedValue});

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _SheetHeader(title: 'Pilih Kategori'),
          if (options.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 28 + bottomInset),
              child: Text(
                'Tidak ada kategori',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.slateTextMuted,
                ),
              ),
            )
          else
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final option in options)
                      _CategoryOptionTile(
                        label: option.label,
                        visual: resolveCategoryVisual(option.label),
                        selected: selectedValue == option.value,
                        enabled: option.enabled,
                        onTap: () => Navigator.of(context).pop(option.value),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MultiCategorySheet<T> extends StatefulWidget {
  final List<CategoryPopupOption<T>> options;
  final List<T> selectedValues;
  final String allLabel;

  const _MultiCategorySheet({
    required this.options,
    required this.selectedValues,
    required this.allLabel,
  });

  @override
  State<_MultiCategorySheet<T>> createState() => _MultiCategorySheetState<T>();
}

class _MultiCategorySheetState<T> extends State<_MultiCategorySheet<T>> {
  late Set<T> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedValues.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHeader(
            title: 'Kategori',
            badgeText: _selected.isEmpty ? null : '${_selected.length} dipilih',
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CategoryOptionTile(
                    label: widget.allLabel,
                    visual: resolveCategoryVisual(widget.allLabel),
                    selected: _selected.isEmpty,
                    showCheckbox: true,
                    onTap: () => setState(_selected.clear),
                  ),
                  for (final option in widget.options)
                    _CategoryOptionTile(
                      label: option.label,
                      visual: resolveCategoryVisual(option.label),
                      selected: _selected.contains(option.value),
                      enabled: option.enabled,
                      showCheckbox: true,
                      onTap: () => setState(() {
                        if (!_selected.add(option.value)) {
                          _selected.remove(option.value);
                        }
                      }),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 12 + bottomInset),
            decoration: const BoxDecoration(
              color: AppColors.cardWhite,
              border: Border(top: BorderSide(color: AppColors.slateBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.slateTextDark,
                        side: const BorderSide(
                          color: AppColors.slateBorderLight,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context).pop(_selected.toList()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Terapkan',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
