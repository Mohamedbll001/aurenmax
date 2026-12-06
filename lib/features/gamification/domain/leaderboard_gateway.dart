/// Future opt-in habit-only rankings. The device's score is informational;
/// an online implementation will require server-verified activity.
abstract interface class LeaderboardGateway {
  Future<void> enroll({required String alias, required String consentVersion});
  Future<List<HabitLeaderboardEntry>> list({required String seasonId});
  Future<void> withdraw();
}

class HabitLeaderboardEntry {
  const HabitLeaderboardEntry({
    required this.alias,
    required this.position,
    required this.activeDays,
  });

  final String alias;
  final int position;
  final int activeDays;
}
