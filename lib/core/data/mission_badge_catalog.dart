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

  static const Map<String, MissionBadgeReward> _byMissionId = {
    'mgl-borobudur-challenge': MissionBadgeReward(
      id: 'borobudur-master-kuil',
      name: 'Borobudur',
      subtitle: 'Master Kuil',
      iconKey: 'star',
      rarity: MissionBadgeRarity.epic,
    ),
    'ranu-kumbolo-sunrise': MissionBadgeReward(
      id: 'ranu-kumbolo-fajar',
      name: 'Ranu Kumbolo',
      subtitle: 'Fajar Tanjakan',
      iconKey: 'mountain_lake',
      rarity: MissionBadgeRarity.rare,
    ),
    'ijen-blue-fire': MissionBadgeReward(
      id: 'ijen-api-biru',
      name: 'Kawah Ijen',
      subtitle: 'Api Biru',
      iconKey: 'fire',
      rarity: MissionBadgeRarity.epic,
    ),
    'lawang-sewu-pintu-seribu': MissionBadgeReward(
      id: 'lawang-sewu-pintu-seribu',
      name: 'Lawang Sewu',
      subtitle: 'Pintu Seribu',
      iconKey: 'museum',
      rarity: MissionBadgeRarity.rare,
    ),
    'kota-lama-jejak': MissionBadgeReward(
      id: 'kota-lama-penjelajah',
      name: 'Kota Lama',
      subtitle: 'Penjelajah Kolonial',
      iconKey: 'museum',
      rarity: MissionBadgeRarity.rare,
    ),
    'gedong-songo-kabut': MissionBadgeReward(
      id: 'gedong-songo-sembilan',
      name: 'Gedong Songo',
      subtitle: 'Sembilan Kabut',
      iconKey: 'mountain',
      rarity: MissionBadgeRarity.common,
    ),
    'curug-lawe-kembar': MissionBadgeReward(
      id: 'curug-lawe-air-kembar',
      name: 'Curug Lawe',
      subtitle: 'Air Kembar',
      iconKey: 'water',
      rarity: MissionBadgeRarity.common,
    ),
  };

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
