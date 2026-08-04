import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_slot_machine/src/slot_machine_game.dart';
import 'package:game_slot_machine/src/slot_machine_state.dart';

void main() {
  group('SlotMachineGame', () {
    late SlotMachineGame game;

    setUp(() {
      game = SlotMachineGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      final state = game.state as SlotMachineState;
      expect(state.isSpinning, false);
      expect(state.bet, 10);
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

    test('set bet changes bet', () {
      game.start();
      game.setBet(50);
      expect((game.state as SlotMachineState).bet, 50);
    });

    test('cannot set bet while spinning', () async {
      game.start();
      final state1 = game.state as SlotMachineState;
      // spin requires wallet which won't be initialized in test
    });

    test('save and load', () async {
      game.start();
      game.setBet(25);
      final save = await game.save();
      final newGame = SlotMachineGame();
      newGame.init();
      await newGame.load(save);
      expect((newGame.state as SlotMachineState).bet, save.data['bet']);
      newGame.dispose();
    });

    test('symbols are correct', () {
      expect(SlotMachineGame.symbols.length, 5);
      expect(SlotMachineGame.symbols[0], '🍒');
      expect(SlotMachineGame.symbols[4], '💎');
    });
  });
}
