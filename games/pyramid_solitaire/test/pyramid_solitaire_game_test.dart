import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_pyramid_solitaire/src/pyramid_solitaire_game.dart';

void main() {
  group('PyramidSolitaireGame', () {
    late PyramidSolitaireGame game;

    setUp(() {
      game = PyramidSolitaireGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      expect(game.state.pyramid.length, 28);
      expect(
        game.state.stock.length + (game.state.stockTop != null ? 1 : 0),
        24,
      );
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
      expect(game.state.pyramid.length, 28);
      expect(
        game.state.stock.length + (game.state.stockTop != null ? 1 : 0),
        24,
      );
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('pyramid has correct shape', () {
      game.start();
      int totalRows = 0;
      for (final pc in game.state.pyramid) {
        if (pc.row + 1 > totalRows) totalRows = pc.row + 1;
      }
      expect(totalRows, 7);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = PyramidSolitaireGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.pyramid.length, 28);
      newGame.dispose();
    });
  });
}
