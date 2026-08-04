import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_battleship/src/battleship_game.dart';
import 'package:game_battleship/src/battleship_state.dart';

void main() {
  group('BattleshipGame', () {
    late BattleshipGame game;

    setUp(() {
      game = BattleshipGame(boardSize: 7);
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets playing state in placement phase', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
      expect(game.state.phase, BattleshipPhase.placement);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('board size is correct for easy', () {
      game.start();
      expect(game.state.boardSize, 7);
    });

    test('board size is correct for medium', () {
      final med = BattleshipGame(boardSize: 10);
      med.start();
      expect(med.state.boardSize, 10);
      med.dispose();
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = BattleshipGame(boardSize: 7);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.boardSize, 7);
      newGame.dispose();
    });
  });
}
