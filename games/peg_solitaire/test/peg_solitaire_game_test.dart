import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_peg_solitaire/src/peg_solitaire_game.dart';

void main() {
  group('PegSolitaireGame', () {
    late PegSolitaireGame game;

    setUp(() {
      game = PegSolitaireGame(boardShape: BoardShape.english);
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

    test('board has correct size for english', () {
      game.start();
      final state = game.state;
      expect(state.boardSize, 7);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = PegSolitaireGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.boardSize, 7);
      newGame.dispose();
    });
  });

  group('PegSolitaireGame Triangle', () {
    late PegSolitaireGame game;

    setUp(() {
      game = PegSolitaireGame(boardShape: BoardShape.triangle);
    });

    tearDown(() {
      game.dispose();
    });

    test('triangle board has size 5', () {
      game.start();
      expect(game.state.boardSize, 5);
    });
  });
}
