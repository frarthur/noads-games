import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_snake/src/snake_plugin.dart';

void main() {
  group('SnakePlugin', () {
    test('metadata has correct id', () {
      final plugin = SnakePlugin();
      expect(plugin.metadata.id, 'snake');
    });

    test('metadata has correct category', () {
      final plugin = SnakePlugin();
      expect(plugin.metadata.category, GameCategory.arcade);
    });

    test('createGame returns SnakeGame for each difficulty', () {
      final plugin = SnakePlugin();
      for (final d in GameDifficulty.values) {
        final game = plugin.createGame(d);
        expect(game, isNotNull);
        game.dispose();
      }
    });
  });
}
