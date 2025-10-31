import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_tournament_bracket/src/model/tournament_match.dart';
import 'package:flutter_tournament_bracket/src/model/tournament_model.dart';
import 'package:flutter_tournament_bracket/src/utils/calculate_separator_height.dart';
import 'package:flutter_tournament_bracket/src/utils/third_place_utils.dart';

import 'widgets/bracket_match_card.dart';

/// A widget that displays a tournament bracket.
///
/// The [TournamentBracket] widget arranges a list of matches in a tournament format,
/// with lines connecting the matches to indicate progression.
///
/// The widget supports zooming and panning for better visibility.
class TournamentBracket extends StatelessWidget {
  /// Creates a [TournamentBracket] widget.
  ///
  /// The [list] parameter must not be null.
  const TournamentBracket({
    super.key,
    this.itemsMarginVertical = 20.0,
    this.cardHeight = 100.0,
    this.cardWidth = 220.0,
    this.card,
    required this.list,
    this.lineColor = Colors.green,
    this.lineBorderRadius = 10.0,
    this.lineWidth = 60.0,
    this.lineThickness = 5.0,
    this.hasThirdPlaceMatch = false,
    this.thirdPlaceLineColor,
  }) : assert(lineThickness <= cardHeight / 2,
            "The line thickness must not exceed half the card height. Ensure that 'lineThickness' ($lineThickness) is <= 'cardHeight / 2' (${cardHeight / 2})");

  /// The vertical margin between items in the bracket.
  final double itemsMarginVertical;

  /// The height of each match card.
  final double cardHeight;

  /// The width of each match card
  final double cardWidth;

  /// A custom widget builder for the match card. If not provided, a default card will be used.
  ///
  /// The custom card widget should accept a `TournamentMatch` object as a parameter.
  ///
  /// Example usage:
  /// ```dart
  /// TournamentBracket(
  ///   card: (match) {
  ///     return CustomMatchCard(match); // Replace with your custom card widget.
  ///   },
  ///   // other parameters
  /// )
  /// ```
  ///
  /// In the example above, `CustomMatchCard` is a custom widget used to display details of
  /// each `TournamentMatch`. You can customize the appearance and behavior of match cards
  /// by implementing this builder function.
  final Widget Function(TournamentMatch match)? card;

  /// The color of the lines connecting the matches in the tournament bracket.
  final Color lineColor;

  /// The border radius of the lines connecting the matches.
  /// This determines how rounded the corners of the lines appear.
  final double lineBorderRadius;

  /// The width of the lines connecting the matches.
  /// This defines the horizontal span of the connecting lines.
  final double lineWidth;

  /// The thickness of the lines connecting the matches.
  ///
  /// Controls the thickness of the connector lines, affecting
  /// how bold the lines appear. The value must not exceed half of
  /// the [cardHeight] to maintain proper alignment and visual balance.
  final double lineThickness;

  /// Whether the tournament includes a third-place match.
  ///
  /// When true, the final Tournament in [list] must contain exactly 2 matches:
  /// - First match (index 0) = Final match
  /// - Second match (index 1) = Third-place match
  ///
  /// The third-place match is typically contested by the losers of the semifinals.
  ///
  /// Note: This requirement is validated at runtime when the widget is built.
  /// If the data structure is invalid, an [ArgumentError] will be thrown.
  final bool hasThirdPlaceMatch;

  /// The color of connector lines leading to the third-place match.
  ///
  /// If null, uses the same color as [lineColor].
  /// Recommended to use a different color to visually distinguish
  /// third-place paths from final paths.
  final Color? thirdPlaceLineColor;

  /// Retained for backward compatibility. Labels are no longer rendered.
  ///
  /// If you need headings, add them inside your match card widgets.
  /// A list representing the matches in the tournament.
  /// Each element in the list should have a `matches` property indicating the number of matches in that round.
  /// The number of matches should follow a structure where each round contains a number of matches that is a power of 2 (e.g., 16, 8, 4, 2, 1),
  /// reflecting the standard tournament elimination format where the number of matches halves each round.
  ///
  /// Example:
  ///
  /// ```dart
  /// final List<Tournament> tournaments = [
  ///   Tournament(matches: [
  ///     TournamentMatch(id: "1", teamA: "Real Madrid", teamB: "Barcelona", scoreTeamA: "3", scoreTeamB: "1"),
  ///     TournamentMatch(id: "2", teamA: "Chelsea", teamB: "Liverpool", scoreTeamA: "0", scoreTeamB: "1"),
  ///     TournamentMatch(id: "3", teamA: "Juventus", teamB: "Paris Saint-Germain", scoreTeamA: "0", scoreTeamB: "2"),
  ///     TournamentMatch(id: "4", teamA: "Manchester City", teamB: "Inter Milan", scoreTeamA: "4", scoreTeamB: "2"),
  ///   ]),
  ///   Tournament(matches: [
  ///     TournamentMatch(id: "1", teamA: "AC Milan", teamB: "Atletico Madrid", scoreTeamA: "4", scoreTeamB: "0"),
  ///     TournamentMatch(id: "2", teamA: "Borussia Dortmund", teamB: "Tottenham Hotspur", scoreTeamA: "2", scoreTeamB: "1"),
  ///   ]),
  ///   Tournament(matches: [
  ///     TournamentMatch(id: "1", teamA: "Ajax", teamB: "Sevilla", scoreTeamA: "4", scoreTeamB: "3"),
  ///   ]),
  /// ];
  ///
  final List<Tournament> list;

  /// Checks if the round at the given index is the third-place final round.
  bool _isThirdPlaceRound(int roundIndex) {
    return hasThirdPlaceMatch && roundIndex == list.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    // Validate third-place match requirements
    if (hasThirdPlaceMatch) {
      if (list.isEmpty) {
        throw ArgumentError(
            'Tournament list cannot be empty when hasThirdPlaceMatch is true.');
      }
      if (list.last.matches.length != 2) {
        throw ArgumentError(
            'When hasThirdPlaceMatch is true, the final Tournament must have exactly 2 matches. '
            'The first match should be the final, and the second match should be the third-place match. '
            'Found ${list.last.matches.length} matches in the final round.');
      }
    }

    double separatorH = itemsMarginVertical;

    // Calculate total height, accounting for third-place match if enabled
    double totalHeight = (list.first.matches.length * cardHeight) +
        ((list.first.matches.length - 1) * separatorH) +
        100;

    if (hasThirdPlaceMatch) {
      // Add extra height for third-place match, spacing, and labels
      totalHeight += cardHeight + (cardHeight * 0.8) + itemsMarginVertical + 60;
    }

    return InteractiveViewer(
      minScale: 0.1,
      maxScale: 3.0,
      boundaryMargin: const EdgeInsets.all(200.0),
      constrained: false,
      child: SizedBox(
        height: totalHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: list.length,
          itemBuilder: (_, index) {
            final Tournament item = list[index];

            // Check if this is the third-place final round
            if (_isThirdPlaceRound(index)) {
              separatorH = calculateSeparatorHeight(
                  groupsSize: index - 1,
                  itemsMarginVertical: itemsMarginVertical,
                  cardHeight: cardHeight);
              return _buildThirdPlaceFinalRound(
                finalRound: item,
              );
            }

            separatorH = calculateSeparatorHeight(
                groupsSize: index,
                itemsMarginVertical: itemsMarginVertical,
                cardHeight: cardHeight);
            return _MatchesList(
              cardWidth: cardWidth,
              cardHeight: cardHeight,
              card: card,
              matchCount: item.matches.length,
              separatorHeight: separatorH,
              matches: item.matches,
            );
          },
          separatorBuilder: (_, index) {
            final Tournament item = list[index];

            // Check if next round is third-place final round
            if (index + 1 < list.length && _isThirdPlaceRound(index + 1)) {
              return _buildThirdPlaceConnectors(
                separatorHeight: separatorH,
              );
            }

            // Normal connectors
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: SizedBox(
                    width: lineWidth,
                    child: ListView.separated(
                      itemCount: item.matches.length ~/ 2,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (_, connectorIndex) {
                        return _buildLShapeConnector(
                          height: separatorH + cardHeight,
                          color: lineColor,
                        );
                      },
                      separatorBuilder: (_, index) {
                        return SizedBox(
                          height: (cardHeight + separatorH),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Builds a single L-shaped connector.
  ///
  /// Reusable component for creating bracket connectors.
  Widget _buildLShapeConnector({
    required double height,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.horizontal(
                right: Radius.circular(lineBorderRadius),
              ),
              border: Border(
                top: BorderSide(
                  color: color,
                  width: lineThickness,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
                right: BorderSide(
                  color: color,
                  width: lineThickness,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
                bottom: BorderSide(
                  color: color,
                  width: lineThickness,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Divider(
            thickness: lineThickness,
            height: lineThickness,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Builds connectors for third-place matches.
  ///
  /// Creates 4 connectors: 2 from semifinals to final, 2 from semifinals to third-place.
  Widget _buildThirdPlaceConnectors({
    required double separatorHeight,
  }) {
    final thirdColor = thirdPlaceLineColor ?? lineColor;
    final double matchSpacing = cardHeight * 0.8 + itemsMarginVertical;

    final double offsetToThird = (cardHeight + matchSpacing) / 2;
    final double offsetToFinal = -offsetToThird;
    final double mergeHeight = separatorHeight + cardHeight;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: SizedBox(
            width: lineWidth,
            child: _buildSplitConnector(
              mergeHeight: mergeHeight,
              offsetToFinal: offsetToFinal,
              offsetToThird: offsetToThird,
              finalColor: lineColor,
              thirdColor: thirdColor,
              baseColor: lineColor,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds a split connector that merges two semifinals then splits to two destinations.
  Widget _buildSplitConnector({
    required double mergeHeight,
    required double offsetToFinal,
    required double offsetToThird,
    required Color finalColor,
    required Color thirdColor,
    required Color baseColor,
  }) {
    final double pivot = mergeHeight / 2;
    final double finalY = pivot + offsetToFinal;
    final double thirdY = pivot + offsetToThird;
    final double halfWidth = lineWidth / 2;
    final double maxCornerRadius = math.max(0, halfWidth - lineThickness);
    final double cornerRadius = math.min(lineBorderRadius, maxCornerRadius);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: Standard L-bracket merging semifinals
        SizedBox(
          width: halfWidth,
          child: Container(
            height: mergeHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.horizontal(
                right: Radius.circular(lineBorderRadius),
              ),
              border: Border(
                top: BorderSide(
                  color: lineColor,
                  width: lineThickness,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
                right: BorderSide(
                  color: lineColor,
                  width: lineThickness,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
                bottom: BorderSide(
                  color: lineColor,
                  width: lineThickness,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
              ),
            ),
          ),
        ),
        // Right: Custom painter that branches to final and third place
        SizedBox(
          width: halfWidth,
          child: SizedBox(
            height: mergeHeight,
            child: CustomPaint(
              painter: _SplitConnectorPainter(
                pivotY: pivot,
                finalY: finalY,
                thirdY: thirdY,
                strokeWidth: lineThickness,
                baseColor: baseColor,
                finalColor: finalColor,
                thirdColor: thirdColor,
                cornerRadius: cornerRadius,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the final round widget when third-place match is enabled.
  ///
  /// Displays both the final match and third-place match stacked vertically.
  Widget _buildThirdPlaceFinalRound({
    required Tournament finalRound,
  }) {
    final matches = extractThirdPlaceMatches(finalRound);
    final double matchSpacing = cardHeight * 0.8 + itemsMarginVertical;
    final double connectorGap = lineWidth / 2;
    final Color thirdColor = thirdPlaceLineColor ?? lineColor;

    return SizedBox(
      width: cardWidth + connectorGap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _FinalMatchRow(
            match: matches.finalMatch,
            cardBuilder: card,
            cardHeight: cardHeight,
            connectorWidth: connectorGap,
            connectorColor: lineColor,
            lineThickness: lineThickness,
          ),

          // Spacing between matches
          SizedBox(height: matchSpacing),

          _FinalMatchRow(
            match: matches.thirdPlaceMatch,
            cardBuilder: card,
            cardHeight: cardHeight,
            connectorWidth: connectorGap,
            connectorColor: thirdColor,
            lineThickness: lineThickness,
          ),
        ],
      ),
    );
  }
}

/// A widget that displays a list of matches.
///
/// The [_MatchesList] widget arranges match cards in a vertical list with separators between them.
class _MatchesList extends StatelessWidget {
  /// Creates a [_MatchesList] widget.
  const _MatchesList({
    required this.matchCount,
    required this.separatorHeight,
    this.cardHeight = 100.0,
    this.cardWidth = 220.0,
    this.card,
    required this.matches,
  });

  /// The number of matches to be displayed.
  final int matchCount;

  /// The height of the separator between match cards.
  final double separatorHeight;

  /// The height of each match card.
  final double? cardHeight;

  /// The width of the lines connecting the matches.
  final double? cardWidth;

  /// A custom widget for the match card. If not provided, a default card is used.
  /// To apply data to custom card use:
  /// ```dart
  /// card: (item) {
  //   ///   return YourCustomWidget(item);
  //   /// }
  /// ```
  /// card: (item) {
  ///   return YourCustomWidget(item);
  /// }
  final Widget Function(TournamentMatch match)? card;

  final List<TournamentMatch> matches;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cardWidth ?? 220.0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ListView.separated(
              itemCount: matches.length,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (_, index) {
                final TournamentMatch item = matches[index];

                return SizedBox(
                    height: cardHeight ?? 100.0,
                    child: card != null
                        ? card!(item)
                        : BracketMatchCard(
                            item: item,
                          ));
              },
              separatorBuilder: (_, int index) {
                return Container(
                  height: separatorHeight,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SplitConnectorPainter extends CustomPainter {
  _SplitConnectorPainter({
    required this.pivotY,
    required this.finalY,
    required this.thirdY,
    required this.strokeWidth,
    required this.baseColor,
    required this.finalColor,
    required this.thirdColor,
    required this.cornerRadius,
  });

  final double pivotY;
  final double finalY;
  final double thirdY;
  final double strokeWidth;
  final Color baseColor;
  final Color finalColor;
  final Color thirdColor;
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final double clampedPivot = pivotY.clamp(0.0, size.height);
    final double clampedFinal = finalY.clamp(0.0, size.height);
    final double clampedThird = thirdY.clamp(0.0, size.height);
    final double maxCorner = math.min(cornerRadius, size.width);
    final double branchX = (size.width - maxCorner)
        .clamp(strokeWidth / 2, size.width - strokeWidth / 2);
    final double effectiveCorner = math.min(maxCorner, size.width - branchX);

    final Paint basePaint = Paint()
      ..color = baseColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Shared horizontal stub from the merge point to the branch inset.
    final double branchAnchor = branchX;

    canvas.drawLine(
      Offset(0, clampedPivot),
      Offset(branchAnchor, clampedPivot),
      basePaint,
    );

    _drawBranch(
      canvas: canvas,
      stubEndX: size.width,
      branchX: branchAnchor,
      pivotY: clampedPivot,
      targetY: clampedFinal,
      color: finalColor,
      maxCornerRadius: effectiveCorner,
    );

    _drawBranch(
      canvas: canvas,
      stubEndX: size.width,
      branchX: branchAnchor,
      pivotY: clampedPivot,
      targetY: clampedThird,
      color: thirdColor,
      maxCornerRadius: effectiveCorner,
    );
  }

  @override
  bool shouldRepaint(covariant _SplitConnectorPainter oldDelegate) {
    return pivotY != oldDelegate.pivotY ||
        finalY != oldDelegate.finalY ||
        thirdY != oldDelegate.thirdY ||
        strokeWidth != oldDelegate.strokeWidth ||
        baseColor != oldDelegate.baseColor ||
        finalColor != oldDelegate.finalColor ||
        thirdColor != oldDelegate.thirdColor ||
        cornerRadius != oldDelegate.cornerRadius;
  }

  void _drawBranch({
    required Canvas canvas,
    required double stubEndX,
    required double branchX,
    required double pivotY,
    required double targetY,
    required Color color,
    required double maxCornerRadius,
  }) {
    final double clampedTarget = targetY;
    final double verticalDistance = (clampedTarget - pivotY).abs();

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (verticalDistance < 0.5 || maxCornerRadius <= strokeWidth / 2) {
      // Targets aligned with pivot; draw straight horizontal segment.
      canvas.drawLine(
        Offset(branchX, pivotY),
        Offset(stubEndX, pivotY),
        paint,
      );
      return;
    }

    double radius = math.min(maxCornerRadius, verticalDistance);
    radius = math.max(radius, strokeWidth / 2);

    final double direction = clampedTarget >= pivotY ? 1.0 : -1.0;
    final Path path = Path()
      ..moveTo(branchX, pivotY)
      ..lineTo(branchX, clampedTarget - direction * radius)
      ..quadraticBezierTo(
        branchX,
        clampedTarget,
        branchX + radius,
        clampedTarget,
      )
      ..lineTo(stubEndX, clampedTarget);

    canvas.drawPath(path, paint);
  }
}

class _FinalMatchRow extends StatelessWidget {
  const _FinalMatchRow({
    required this.match,
    required this.cardBuilder,
    required this.cardHeight,
    required this.connectorWidth,
    required this.connectorColor,
    required this.lineThickness,
  });

  final TournamentMatch match;
  final Widget Function(TournamentMatch match)? cardBuilder;
  final double cardHeight;
  final double connectorWidth;
  final Color connectorColor;
  final double lineThickness;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cardHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ConnectorGap(
            width: connectorWidth,
            color: connectorColor,
            thickness: lineThickness,
          ),
          Expanded(
            child: SizedBox(
              height: cardHeight,
              child: cardBuilder != null
                  ? cardBuilder!(match)
                  : BracketMatchCard(item: match),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectorGap extends StatelessWidget {
  const _ConnectorGap({
    required this.width,
    required this.color,
    required this.thickness,
  });

  final double width;
  final Color color;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Center(
        child: Container(
          width: width,
          height: thickness,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(thickness / 2),
          ),
        ),
      ),
    );
  }
}
