import 'game_category.dart';
import 'game_difficulty.dart';

class GameMetadata {
  final String id;
  final String nameKey;
  final String descriptionKey;
  final GameCategory category;
  final List<GameDifficulty> difficulties;
  final String? rules;
  final Map<GameDifficulty, String>? modeLabels;

  const GameMetadata({
    required this.id,
    required this.nameKey,
    required this.descriptionKey,
    required this.category,
    required this.difficulties,
    this.rules,
    this.modeLabels,
  });
}
