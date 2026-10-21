import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/league/domain/models/league_participant.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';

class LeagueRepository {
  const LeagueRepository();

  static const String currentUserId = 'current-user';

  int get promotionCutoff => 7;

  int get demotionCount => 5;

  int get previousRank => 9;

  int get leaderboardLimit => 10;

  int get promotionTargetXp => weeklyTierTargetXp;

  String get currentUserTitle => 'Wanderer';

  List<LeagueTier> getTiers() {
    return const [
      LeagueTier(
        kind: LeagueTierKind.bronze,
        name: 'Perunggu',
        status: LeagueTierStatus.passed,
      ),
      LeagueTier(
        kind: LeagueTierKind.silver,
        name: 'Perak',
        status: LeagueTierStatus.current,
      ),
      LeagueTier(
        kind: LeagueTierKind.gold,
        name: 'Emas',
        status: LeagueTierStatus.locked,
      ),
      LeagueTier(
        kind: LeagueTierKind.emerald,
        name: 'Zamrud',
        status: LeagueTierStatus.locked,
      ),
      LeagueTier(
        kind: LeagueTierKind.diamond,
        name: 'Berlian',
        status: LeagueTierStatus.locked,
      ),
    ];
  }

  List<LeagueParticipant> getRivals() {
    return const [
      LeagueParticipant(
        id: 'nadira-putri',
        name: 'Nadira Putri',
        level: 18,
        weeklyXp: 1420,
      ),
      LeagueParticipant(
        id: 'dimas-arga',
        name: 'Dimas Arga',
        level: 16,
        weeklyXp: 1310,
      ),
      LeagueParticipant(
        id: 'maya-anindya',
        name: 'Maya Anindya',
        level: 15,
        weeklyXp: 1180,
      ),
      LeagueParticipant(
        id: 'bayu-pranata',
        name: 'Bayu Pranata',
        level: 15,
        weeklyXp: 1040,
      ),
      LeagueParticipant(
        id: 'salsa-kirana',
        name: 'Salsa Kirana',
        level: 14,
        weeklyXp: 960,
      ),
      LeagueParticipant(
        id: 'raka-mahendra',
        name: 'Raka Mahendra',
        level: 14,
        weeklyXp: 905,
      ),
      LeagueParticipant(
        id: 'intan-larasati',
        name: 'Intan Larasati',
        level: 13,
        weeklyXp: 850,
      ),
      LeagueParticipant(
        id: 'fajar-nugroho',
        name: 'Fajar Nugroho',
        level: 12,
        weeklyXp: 790,
      ),
      LeagueParticipant(
        id: 'citra-lestari',
        name: 'Citra Lestari',
        level: 12,
        weeklyXp: 745,
      ),
      LeagueParticipant(
        id: 'galih-saputra',
        name: 'Galih Saputra',
        level: 12,
        weeklyXp: 710,
      ),
      LeagueParticipant(
        id: 'putri-ayuningtyas',
        name: 'Putri Ayuningtyas',
        level: 11,
        weeklyXp: 680,
      ),
      LeagueParticipant(
        id: 'yoga-pratama',
        name: 'Yoga Pratama',
        level: 11,
        weeklyXp: 645,
      ),
      LeagueParticipant(
        id: 'nabila-zahra',
        name: 'Nabila Zahra',
        level: 11,
        weeklyXp: 610,
      ),
      LeagueParticipant(
        id: 'rizky-ramadhan',
        name: 'Rizky Ramadhan',
        level: 10,
        weeklyXp: 575,
      ),
      LeagueParticipant(
        id: 'ayu-wulandari',
        name: 'Ayu Wulandari',
        level: 10,
        weeklyXp: 540,
      ),
      LeagueParticipant(
        id: 'hendra-wijaya',
        name: 'Hendra Wijaya',
        level: 10,
        weeklyXp: 500,
      ),
      LeagueParticipant(
        id: 'dewi-anggraini',
        name: 'Dewi Anggraini',
        level: 9,
        weeklyXp: 470,
      ),
      LeagueParticipant(
        id: 'arif-hidayat',
        name: 'Arif Hidayat',
        level: 9,
        weeklyXp: 435,
      ),
      LeagueParticipant(
        id: 'laras-sekar',
        name: 'Laras Sekar',
        level: 9,
        weeklyXp: 400,
      ),
      LeagueParticipant(
        id: 'bima-sakti',
        name: 'Bima Sakti',
        level: 8,
        weeklyXp: 365,
      ),
      LeagueParticipant(
        id: 'tasya-amelia',
        name: 'Tasya Amelia',
        level: 8,
        weeklyXp: 330,
      ),
      LeagueParticipant(
        id: 'eko-prasetyo',
        name: 'Eko Prasetyo',
        level: 8,
        weeklyXp: 295,
      ),
      LeagueParticipant(
        id: 'sinta-maharani',
        name: 'Sinta Maharani',
        level: 7,
        weeklyXp: 260,
      ),
      LeagueParticipant(
        id: 'dodi-kurniawan',
        name: 'Dodi Kurniawan',
        level: 7,
        weeklyXp: 220,
      ),
      LeagueParticipant(
        id: 'rara-oktaviani',
        name: 'Rara Oktaviani',
        level: 6,
        weeklyXp: 185,
      ),
      LeagueParticipant(
        id: 'wahyu-setiawan',
        name: 'Wahyu Setiawan',
        level: 6,
        weeklyXp: 150,
      ),
      LeagueParticipant(
        id: 'mega-puspita',
        name: 'Mega Puspita',
        level: 5,
        weeklyXp: 110,
      ),
      LeagueParticipant(
        id: 'teguh-santoso',
        name: 'Teguh Santoso',
        level: 5,
        weeklyXp: 75,
      ),
      LeagueParticipant(
        id: 'vina-oktavia',
        name: 'Vina Oktavia',
        level: 4,
        weeklyXp: 40,
      ),
    ];
  }

  LeagueParticipant buildCurrentUser({
    required String name,
    required int level,
    required int weeklyXp,
    required String avatarPath,
  }) {
    return LeagueParticipant(
      id: currentUserId,
      name: name,
      level: level,
      weeklyXp: weeklyXp,
      avatarPath: avatarPath,
      title: currentUserTitle,
      isCurrentUser: true,
    );
  }
}

final leagueRepositoryProvider = Provider<LeagueRepository>(
  (ref) => const LeagueRepository(),
);
