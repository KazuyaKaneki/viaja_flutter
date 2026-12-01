enum MissionBadgeRarity { common, rare, epic, legendary }

class MissionBadgeReward {
  final String id;
  final String name;
  final String subtitle;
  final String iconKey;
  final MissionBadgeRarity rarity;

  const MissionBadgeReward({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.iconKey,
    required this.rarity,
  });

  String get fullName => '$name · $subtitle';

  String get rarityLabel {
    switch (rarity) {
      case MissionBadgeRarity.common:
        return 'Common';
      case MissionBadgeRarity.rare:
        return 'Rare';
      case MissionBadgeRarity.epic:
        return 'Epic';
      case MissionBadgeRarity.legendary:
        return 'Legendary';
    }
  }
}

class MissionBadgeCatalog {
  const MissionBadgeCatalog._();

  static const Map<String, MissionBadgeReward> _byMissionId = {};

  static MissionBadgeReward forMission({
    required String missionId,
    required String title,
    required int xpReward,
  }) {
    final known = _byMissionId[missionId];
    if (known != null) return known;
    return MissionBadgeReward(
      id: '$missionId-badge',
      name: title,
      subtitle: 'Penjelajah',
      iconKey: 'pin',
      rarity: rarityForXp(xpReward),
    );
  }

  static MissionBadgeRarity rarityForXp(int xp) {
    if (xp >= 1500) return MissionBadgeRarity.legendary;
    if (xp >= 800) return MissionBadgeRarity.epic;
    if (xp >= 250) return MissionBadgeRarity.rare;
    return MissionBadgeRarity.common;
  }
}
