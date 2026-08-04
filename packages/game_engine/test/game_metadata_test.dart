import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('GameMetadata', () {
    test('should hold correct values', () {
      const metadata = GameMetadata(
        id: 'snake',
        nameKey: 'game.snake.name',
        descriptionKey: 'game.snake.description',
        category: GameCategory.arcade,
        difficulties: [
          GameDifficulty.easy,
          GameDifficulty.medium,
          GameDifficulty.hard,
        ],
      );

      expect(metadata.id, 'snake');
      expect(metadata.category, GameCategory.arcade);
      expect(metadata.difficulties, hasLength(3));
    });
  });
}
