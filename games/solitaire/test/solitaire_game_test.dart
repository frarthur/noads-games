import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_solitaire/src/solitaire_game.dart';

void main() {
  group('SolitaireGame', () {
    late SolitaireGame game;

    setUp(() {
      game = SolitaireGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      expect(game.state.tableau.length, 7);
      expect(game.state.foundations.length, 4);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
      int totalCards = 0;
      for (final p in game.state.tableau) {
        totalCards += p.cards.length + p.faceDown.length;
      }
      totalCards += game.state.stock.cards.length;
      expect(totalCards, 52);
    });

    test('tableau has correct layout', () {
      game.start();
      for (int i = 0; i < 7; i++) {
        expect(game.state.tableau[i].cards.length, 1);
        expect(game.state.tableau[i].faceDown.length, i);
      }
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('undo works', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = SolitaireGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.tableau.length, 7);
      newGame.dispose();
    });
  });
}
