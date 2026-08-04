import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_numberlink/src/numberlink_game.dart';
import 'package:game_numberlink/src/numberlink_generator.dart';

void main() {
  group('NumberlinkGenerator', () {
    test('generates puzzle with correct number of pairs', () {
      final gen = NumberlinkGenerator();
      final puzzle = gen.generatePuzzle(6, 8);
      final counts = <int, int>{};
      for (final row in puzzle) {
        for (final cell in row) {
          if (cell > 0) {
            counts[cell] = (counts[cell] ?? 0) + 1;
          }
        }
      }
      expect(counts.length, 8);
      for (final c in counts.values) {
        expect(c, 2);
      }
    });
  });

  group('NumberlinkGame', () {
    late NumberlinkGame game;

    setUp(() {
      game = NumberlinkGame(size: 4, pairs: 3);
    });

    tearDown(() {
      game.dispose();
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('save and load', () async {
      game.start();
      game.tapCell(0, 1);
      final save = await game.save();
      final newGame = NumberlinkGame(size: 4, pairs: 3);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.status, GameStatus.idle);
      newGame.dispose();
    });
  });
}
