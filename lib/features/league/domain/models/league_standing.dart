import 'package:viaja_app/features/league/domain/models/league_participant.dart';

class LeagueStanding {
  final int rank;
  final LeagueParticipant participant;

  const LeagueStanding({required this.rank, required this.participant});

  bool get isCurrentUser => participant.isCurrentUser;
}
