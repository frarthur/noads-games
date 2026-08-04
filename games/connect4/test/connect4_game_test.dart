import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_connect4/src/connect4_game.dart';

void main() {
  group('Connect4Game', () {
    late Connect4Game game;

    setUp(() {
      game = Connect4Game();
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

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('board has correct dimensions', () {
      game.start();
      final state = game.state;
      expect(state.board.length, 6);
      expect(state.board[0].length, 7);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = Connect4Game();
      newGame.init();
      await newGame.load(save);
      final loadedBoard = newGame.state.board;
      expect(loadedBoard.length, 6);
      expect(loadedBoard[0].length, 7);
      newGame.dispose();
    });
  });
}
