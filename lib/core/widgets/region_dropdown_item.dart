import 'package:flutter/foundation.dart';

@immutable
class RegionDropdownItem {
  static const String allId = 'all';

  final String id;
  final String name;
  final String subtitle;
  final int count;
  final bool isAll;

  const RegionDropdownItem({
    required this.id,
    required this.name,
    this.subtitle = '',
    required this.count,
    this.isAll = false,
  });

  const RegionDropdownItem.all({
    this.name = 'Semua Wilayah',
    required this.count,
  })  : id = allId,
        subtitle = '',
        isAll = true;

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return name.toLowerCase().contains(normalized) ||
        subtitle.toLowerCase().contains(normalized);
  }

  static List<RegionDropdownItem> filter(
    List<RegionDropdownItem> items,
    String query,
  ) {
    return List.unmodifiable(items.where((item) => item.matches(query)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegionDropdownItem &&
        other.id == id &&
        other.name == name &&
        other.subtitle == subtitle &&
        other.count == count &&
        other.isAll == isAll;
  }

  @override
  int get hashCode => Object.hash(id, name, subtitle, count, isAll);
}
