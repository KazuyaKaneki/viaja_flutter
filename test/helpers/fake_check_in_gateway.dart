import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';

/// Accepts every check-in without a server, awarding [xp] on top of the
/// local total (newTotalXp stays null).
class FakeCheckInGateway implements CheckInGateway {
  final int xp;
  final String? failure;
  final DateTime? checkedInAt;
  final List<ExplorationDestination> submitted = [];

  FakeCheckInGateway({this.xp = 50, this.failure, this.checkedInAt});

  final List<CheckInMethod> methods = [];
  final List<String?> codes = [];

  @override
  Future<CheckInResult> submit(
    ExplorationDestination destination, {
    CheckInMethod method = CheckInMethod.gps,
    String? code,
  }) async {
    submitted.add(destination);
    methods.add(method);
    codes.add(code);
    final error = failure;
    if (error != null) throw CheckInFailure(error);
    return CheckInResult(
      destinationName: destination.name,
      xpAwarded: xp,
      checkedInAt: checkedInAt ?? DateTime.utc(2026, 10, 22, 2, 12),
    );
  }
}
