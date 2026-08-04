import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_golf_solitaire/src/golf_solitaire_game.dart';

void main() {
  group('GolfSolitaireGame', () {
    late GolfSolitaireGame game;

    setUp(() {
      game = GolfSolitaireGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      expect(game.state.columns.length, 7);
      expect(game.state.columns.every((c) => c.length == 5), true);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
      int totalCards = 0;
      for (final col in game.state.columns) {
        totalCards += col.length;
      }
      totalCards += game.state.stock.length;
      if (game.state.currentStockCard != null) totalCards++;
      expect(totalCards, 52);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('columns have 5 cards each', () {
      game.start();
      for (final col in game.state.columns) {
        expect(col.length, 5);
      }
      expect(
        game.state.stock.length + (game.state.currentStockCard != null ? 1 : 0),
        17,
      );
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = GolfSolitaireGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.columns.length, 7);
      newGame.dispose();
    });
  });
}
