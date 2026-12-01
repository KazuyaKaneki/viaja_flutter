import 'package:flutter/material.dart';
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

/// Shared popup selector for category fields and category filters.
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

  Future<void> _showMultiSelect(BuildContext context) async {
    final result = await showDialog<List<T>>(
      context: context,
      builder: (context) => _MultiCategoryDialog<T>(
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
    final content = compact
        ? Tooltip(
            message: label,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.slateDivider),
              ),
              child: Icon(
                Icons.filter_alt_outlined,
                size: 18,
                color: selectedValues.isEmpty
                    ? AppColors.slateTextDark
                    : AppColors.brandBlue,
              ),
            ),
          )
        : Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selectedValues.isEmpty && !multiSelect
                        ? AppColors.slateTextMuted
                        : AppColors.slateTextDark,
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          );

    if (compact) {
      return PopupMenuButton<T>(
        tooltip: label,
        initialValue: selectedValues.isEmpty ? null : selectedValues.first,
        onSelected: (value) => onChanged([value]),
        itemBuilder: (context) => [
          if (options.isEmpty)
            PopupMenuItem<T>(
              enabled: false,
              child: const Text('Tidak ada kategori'),
            )
          else
            for (final option in options)
              PopupMenuItem<T>(
                value: option.value,
                enabled: option.enabled,
                child: Text(option.label),
              ),
        ],
        child: content,
      );
    }

    return InputDecorator(
      decoration: InputDecoration(
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.slateBorder),
        ),
      ),
      child: multiSelect
          ? InkWell(onTap: () => _showMultiSelect(context), child: content)
          : PopupMenuButton<T>(
              tooltip: 'Pilih kategori',
              initialValue: selectedValues.isEmpty
                  ? null
                  : selectedValues.first,
              onSelected: (value) => onChanged([value]),
              itemBuilder: (context) => [
                if (options.isEmpty)
                  PopupMenuItem<T>(
                    enabled: false,
                    child: const Text('Tidak ada kategori'),
                  )
                else
                  for (final option in options)
                    PopupMenuItem<T>(
                      value: option.value,
                      enabled: option.enabled,
                      child: Text(option.label),
                    ),
              ],
              child: content,
            ),
    );
  }
}

class _MultiCategoryDialog<T> extends StatefulWidget {
  final List<CategoryPopupOption<T>> options;
  final List<T> selectedValues;
  final String allLabel;

  const _MultiCategoryDialog({
    required this.options,
    required this.selectedValues,
    required this.allLabel,
  });

  @override
  State<_MultiCategoryDialog<T>> createState() =>
      _MultiCategoryDialogState<T>();
}

class _MultiCategoryDialogState<T> extends State<_MultiCategoryDialog<T>> {
  late Set<T> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedValues.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kategori'),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(widget.allLabel),
                value: _selected.isEmpty,
                onChanged: (_) => setState(_selected.clear),
              ),
              for (final option in widget.options)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.label),
                  value: _selected.contains(option.value),
                  onChanged: (checked) => setState(() {
                    if (checked == true) {
                      _selected.add(option.value);
                    } else {
                      _selected.remove(option.value);
                    }
                  }),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected.toList()),
          child: const Text('Terapkan'),
        ),
      ],
    );
  }
}
