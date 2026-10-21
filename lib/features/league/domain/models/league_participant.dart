class LeagueParticipant {
  final String id;
  final String name;
  final int level;
  final int weeklyXp;
  final String avatarPath;
  final String title;
  final bool isCurrentUser;

  const LeagueParticipant({
    required this.id,
    required this.name,
    required this.level,
    required this.weeklyXp,
    this.avatarPath = '',
    this.title = 'Penjelajah',
    this.isCurrentUser = false,
  });

  bool get hasAvatar => avatarPath.trim().isNotEmpty;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get levelLabel => 'Lv $level $title';

  LeagueParticipant copyWith({
    String? name,
    int? level,
    int? weeklyXp,
    String? avatarPath,
    String? title,
  }) {
    return LeagueParticipant(
      id: id,
      name: name ?? this.name,
      level: level ?? this.level,
      weeklyXp: weeklyXp ?? this.weeklyXp,
      avatarPath: avatarPath ?? this.avatarPath,
      title: title ?? this.title,
      isCurrentUser: isCurrentUser,
    );
  }
}
