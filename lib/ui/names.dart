import '../engine/ai.dart';
import '../engine/board.dart';
import '../game/match_state.dart';
import '../l10n/l10n.dart';

extension Names on L {
  String level(AiLevel l) => switch (l) {
    AiLevel.beginner => levelBeginner,
    AiLevel.easy => levelEasy,
    AiLevel.medium => levelMedium,
    AiLevel.hard => levelHard,
    AiLevel.expert => levelExpert,
  };

  String variant(Variant v) => v == Variant.classic ? classic : nardy;

  String player(MatchState s, int p) => s.mode == GameMode.twoPlayers
      ? (p == 0 ? light : dark)
      : (p == 0 ? you : computer);
}
