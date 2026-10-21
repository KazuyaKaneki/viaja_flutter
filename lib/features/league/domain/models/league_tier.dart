enum LeagueTierKind { bronze, silver, gold, emerald, diamond }

enum LeagueTierStatus { passed, current, locked }

class LeagueTier {
  final LeagueTierKind kind;
  final String name;
  final LeagueTierStatus status;

  const LeagueTier({
    required this.kind,
    required this.name,
    required this.status,
  });

  bool get isCurrent => status == LeagueTierStatus.current;
  bool get isPassed => status == LeagueTierStatus.passed;
  bool get isLocked => status == LeagueTierStatus.locked;

  String get displayName => 'Liga $name';
}
