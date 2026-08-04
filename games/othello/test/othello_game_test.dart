import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_othello/src/othello_game.dart';

void main() {
  group('OthelloGame', () {
    late OthelloGame game;

    setUp(() {
      game = OthelloGame(boardSize: 6);
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('initial board has correct center pieces', () {
      game.start();
      final state = game.state;
      expect(state.blackCount, 2);
      expect(state.whiteCount, 2);
      expect(state.currentPlayer, 1);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('board size is correct', () {
      game.start();
      expect(game.state.boardSize, 6);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = OthelloGame(boardSize: 6);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.blackCount, 2);
      newGame.dispose();
    });
  });
}
