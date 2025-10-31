import 'package:flutter_tournament_bracket/src/model/tournament_match.dart';
import 'package:flutter_tournament_bracket/src/model/tournament_model.dart';

/// A class representing the final and third-place matches extracted from a tournament.
///
/// Used to separate the final match from the third-place match when
/// [TournamentBracket.hasThirdPlaceMatch] is true.
class ThirdPlaceMatches {
  /// Creates a [ThirdPlaceMatches] instance.
  const ThirdPlaceMatches({
    required this.finalMatch,
    required this.thirdPlaceMatch,
  });

  /// The final match (typically between the winners of the semifinals).
  final TournamentMatch finalMatch;

  /// The third-place match (typically between the losers of the semifinals).
  final TournamentMatch thirdPlaceMatch;
}

/// Extracts the final and third-place matches from a final round.
///
/// The [finalRound] must contain exactly 2 matches:
/// - First match (index 0) = Final match
/// - Second match (index 1) = Third-place match
///
/// Throws an [ArgumentError] if [finalRound] does not contain exactly 2 matches.
///
/// Example:
/// ```dart
/// final finalRound = Tournament(matches: [
///   TournamentMatch(id: "final", teamA: "Team A", teamB: "Team B"),
///   TournamentMatch(id: "third", teamA: "Team C", teamB: "Team D"),
/// ]);
///
/// final matches = extractThirdPlaceMatches(finalRound);
/// print(matches.finalMatch.id); // "final"
/// print(matches.thirdPlaceMatch.id); // "third"
/// ```
ThirdPlaceMatches extractThirdPlaceMatches(Tournament finalRound) {
  if (finalRound.matches.length != 2) {
    throw ArgumentError(
      'Final round must contain exactly 2 matches for third-place extraction. '
      'Got ${finalRound.matches.length} match(es).',
    );
  }

  return ThirdPlaceMatches(
    finalMatch: finalRound.matches[0],
    thirdPlaceMatch: finalRound.matches[1],
  );
}
