import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tournament_bracket/flutter_tournament_bracket.dart';

void main() {
  group('ThirdPlaceMatches', () {
    test('extractThirdPlaceMatches returns correct matches', () {
      final finalMatch = TournamentMatch(
        id: 'final',
        teamA: 'Team A',
        teamB: 'Team B',
      );
      final thirdMatch = TournamentMatch(
        id: 'third',
        teamA: 'Team C',
        teamB: 'Team D',
      );

      final finalRound = Tournament(matches: [finalMatch, thirdMatch]);

      final result = extractThirdPlaceMatches(finalRound);

      expect(result.finalMatch, equals(finalMatch));
      expect(result.thirdPlaceMatch, equals(thirdMatch));
    });

    test('extractThirdPlaceMatches throws error with wrong match count', () {
      final finalRound = Tournament(matches: [
        TournamentMatch(id: 'only', teamA: 'A', teamB: 'B'),
      ]);

      expect(
        () => extractThirdPlaceMatches(finalRound),
        throwsArgumentError,
      );
    });

    test('extractThirdPlaceMatches throws error with too many matches', () {
      final finalRound = Tournament(matches: [
        TournamentMatch(id: '1', teamA: 'A', teamB: 'B'),
        TournamentMatch(id: '2', teamA: 'C', teamB: 'D'),
        TournamentMatch(id: '3', teamA: 'E', teamB: 'F'),
      ]);

      expect(
        () => extractThirdPlaceMatches(finalRound),
        throwsArgumentError,
      );
    });
  });

  group('TournamentBracket Validation', () {
    test('validates third-place data correctly with 2 matches', () {
      final tournaments = [
        Tournament(matches: [
          TournamentMatch(id: '1', teamA: 'A', teamB: 'B'),
          TournamentMatch(id: '2', teamA: 'C', teamB: 'D'),
        ]),
        Tournament(matches: [
          TournamentMatch(id: 'final', teamA: 'A', teamB: 'C'),
          TournamentMatch(id: 'third', teamA: 'B', teamB: 'D'),
        ]),
      ];

      // Should not throw
      expect(
        () => TournamentBracket(
          list: tournaments,
          hasThirdPlaceMatch: true,
        ),
        returnsNormally,
      );
    });

    testWidgets(
        'throws error when third-place enabled but final round has 1 match',
        (WidgetTester tester) async {
      final tournaments = [
        Tournament(matches: [
          TournamentMatch(id: '1', teamA: 'A', teamB: 'B'),
        ]),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: TournamentBracket(
            list: tournaments,
            hasThirdPlaceMatch: true,
          ),
        ),
      );

      expect(tester.takeException(), isArgumentError);
    });

    testWidgets('throws error when third-place enabled with empty list',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TournamentBracket(
            list: [],
            hasThirdPlaceMatch: true,
          ),
        ),
      );

      expect(tester.takeException(), isArgumentError);
    });

    test('does not throw when third-place disabled with any match count', () {
      final tournaments = [
        Tournament(matches: [
          TournamentMatch(id: '1', teamA: 'A', teamB: 'B'),
        ]),
      ];

      expect(
        () => TournamentBracket(
          list: tournaments,
          hasThirdPlaceMatch: false,
        ),
        returnsNormally,
      );
    });
  });
}
