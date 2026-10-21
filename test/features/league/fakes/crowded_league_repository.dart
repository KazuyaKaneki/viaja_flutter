import 'package:viaja_app/features/league/data/repositories/league_repository.dart';
import 'package:viaja_app/features/league/domain/models/league_participant.dart';

class CrowdedLeagueRepository extends LeagueRepository {
  const CrowdedLeagueRepository();

  @override
  List<LeagueParticipant> getRivals() {
    return [
      ...super.getRivals(),
      const LeagueParticipant(
        id: 'kilat-pratama',
        name: 'Kilat Pratama',
        level: 15,
        weeklyXp: 1000,
      ),
    ];
  }
}
