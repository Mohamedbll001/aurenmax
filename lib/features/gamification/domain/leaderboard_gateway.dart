import 'competition_week.dart';

/// Proposed authenticated ports only. No implementation or provider is
/// registered. The service takes identity and adult eligibility from its
/// verified session, never from a local profile or a caller-supplied user id.
abstract interface class PseudonymousAccountGateway {
  Future<CompetitionAccount?> current();
  Future<CompetitionAccount> create({required String alias});
  Future<CompetitionAccount> changeAlias({required String alias});

  /// Requires fresh authentication. Returns an opaque deletion receipt.
  Future<String> requestDeletion();
}

class CompetitionAccount {
  const CompetitionAccount({required this.alias, required this.consentVersion});

  final String alias;

  /// Null for private accounts, including after withdrawal.
  final String? consentVersion;
}

enum BoardScope { global, weekly }

enum ReportReason { unsafeAlias, impersonation, harassment, cheating }

/// The server checks the current consent version, account state, moderation
/// and both directions of blocking on every read, including cursor requests.
abstract interface class LeaderboardGateway {
  Future<void> enroll({required String consentVersion});
  Future<void> withdraw();
  Future<LeaderboardPage> list({required BoardScope scope, String? cursor});
  Future<WeeklyChallengeProgress> weeklyChallenge();

  Future<void> report({
    required String subjectRef,
    required ReportReason reason,
  });
  Future<void> block({required String subjectRef});
  Future<List<BlockedAccount>> blockedAccounts();
  Future<void> unblock({required String blockRef});
}

class LeaderboardPage {
  LeaderboardPage({
    required this.scope,
    required this.asOf,
    required List<HabitLeaderboardEntry> entries,
    this.nextCursor,
  }) : entries = List.unmodifiable(entries);

  final BoardScope scope;
  final DateTime asOf;
  final List<HabitLeaderboardEntry> entries;
  final String? nextCursor;

  CompetitionWeek? get week =>
      scope == BoardScope.weekly ? CompetitionWeek.containing(asOf) : null;
}

class HabitLeaderboardEntry {
  const HabitLeaderboardEntry({
    required this.subjectRef,
    required this.alias,
    required this.position,
    required this.xp,
  });

  /// Opaque, viewer-scoped report/block reference. Never an auth identifier.
  final String subjectRef;
  final String alias;
  final int position;
  final int xp;
}

class BlockedAccount {
  const BlockedAccount({required this.blockRef, required this.alias});

  final String blockRef;
  final String alias;
}

/// A receipt refers to independently verified activity. A local XP event,
/// client timestamp or task key is never sufficient evidence.
abstract interface class RankedActivityGateway {
  Future<ClaimOutcome> claim({
    required String evidenceRef,
    required String requestId,
  });
}

enum ClaimOutcome { credited, alreadyCredited, pendingReview, rejected }
