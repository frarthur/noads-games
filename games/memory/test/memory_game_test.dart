import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_memory/src/memory_game.dart';

void main() {
  group('MemoryGame', () {
    late MemoryGame game;

    setUp(() {
      game = MemoryGame(cols: 4, rows: 4);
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

    test('has correct number of cards', () {
      game.start();
      final state = game.state;
      expect(state.cards.length, 16); // 4x4
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = MemoryGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.score, save.data['score']);
      newGame.dispose();
    });
  });
}
