class RegionItem {
  final String id;
  final String name;
  final String shortName;
  final int missionCount;

  const RegionItem({
    required this.id,
    required this.name,
    required this.shortName,
    required this.missionCount,
  });

  String get province {
    final separator = name.indexOf(',');
    if (separator < 0) return '';
    return name.substring(separator + 1).trim();
  }

  RegionItem copyWith({
    String? id,
    String? name,
    String? shortName,
    int? missionCount,
  }) {
    return RegionItem(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      missionCount: missionCount ?? this.missionCount,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegionItem &&
        other.id == id &&
        other.name == name &&
        other.shortName == shortName &&
        other.missionCount == missionCount;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        shortName,
        missionCount,
      );
}
