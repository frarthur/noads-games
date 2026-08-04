import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_tictactoe/src/tictactoe_game.dart';

void main() {
  group('TicTacToeGame', () {
    late TicTacToeGame game;

    setUp(() {
      game = TicTacToeGame();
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

    test('board starts empty with player X', () {
      game.start();
      final state = game.state;
      expect(state.board.every((c) => c == 0), isTrue);
      expect(state.currentPlayer, 1);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = TicTacToeGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.board, save.data['board']);
      newGame.dispose();
    });
  });
}
