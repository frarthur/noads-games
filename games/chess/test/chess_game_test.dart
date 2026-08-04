import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_chess/src/chess_game.dart';

void main() {
  group('ChessGame', () {
    late ChessGame game;

    setUp(() {
      game = ChessGame();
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

    test('initial board has correct pieces', () {
      game.start();
      final board = game.state.board;
      expect(board[0][0], -4);
      expect(board[0][4], -6);
      expect(board[7][0], 4);
      expect(board[7][4], 6);
      expect(board[1][0], -1);
      expect(board[6][0], 1);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = ChessGame();
      newGame.init();
      await newGame.load(save);
      final board = newGame.state.board;
      expect(board[7][0], 4);
      newGame.dispose();
    });
  });
}
