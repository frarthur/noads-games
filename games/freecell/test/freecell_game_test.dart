import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_freecell/src/freecell_game.dart';

void main() {
  group('FreeCellGame', () {
    late FreeCellGame game;

    setUp(() {
      game = FreeCellGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      expect(game.state.tableau.length, 8);
      expect(game.state.freeCells.length, 4);
      expect(game.state.foundations.length, 4);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
      int totalCards = 0;
      for (final col in game.state.tableau) {
        totalCards += col.length;
      }
      expect(totalCards, 52);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('tableau has correct column counts', () {
      game.start();
      final counts = game.state.tableau.map((c) => c.length).toList();
      expect(counts.where((c) => c == 6).length, 4);
      expect(counts.where((c) => c == 7).length, 4);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = FreeCellGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.tableau.length, 8);
      expect(newGame.state.freeCells.length, 4);
      newGame.dispose();
    });
  });
}
