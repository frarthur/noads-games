import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_twelve_thirty/src/twelve_thirty_game.dart';
import 'package:game_twelve_thirty/src/twelve_thirty_state.dart';
import 'package:game_twelve_thirty/src/twelve_thirty_generator.dart';

class FixedGenerator extends TwelveThirtyGenerator {
  final List<int> _rolls;
  final List<double> _randoms;
  int _rollIndex = 0;
  int _randomIndex = 0;

  FixedGenerator({
    List<int> rolls = const [],
    List<double> randoms = const [],
    List<int> ints = const [],
  }) : _rolls = rolls,
       _randoms = randoms;

  @override
  List<int> rollDice(int count) {
    if (_rollIndex >= _rolls.length) {
      return List.filled(count, 1);
    }
    return List.filled(count, _rolls[_rollIndex++]);
  }

  @override
  double randomDouble() {
    if (_randomIndex >= _randoms.length) return 0.5;
    return _randoms[_randomIndex++];
  }

  @override
  int randomInt(int max) {
    if (_rollIndex >= _rolls.length) return 1;
    return _rolls[_rollIndex++] % max;
  }
}

void main() {
  group('TwelveThirtyGame', () {
    late TwelveThirtyGame game;

    setUp(() {
      game = TwelveThirtyGame(
        generator: FixedGenerator(
          rolls: [5, 3, 2, 1, 4, 6, 1, 1, 1],
          randoms: [0.3],
        ),
      );
    });

    tearDown(() {
      game.dispose();
    });

    test('initial state is idle', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets status to playing', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('initial HP is 30 for both', () {
      game.start();
      final state = game.state as TwelveThirtyState;
      expect(state.playerHP, 30);
      expect(state.cpuHP, 30);
    });

    test('initial dice count is 6', () {
      game.start();
      final state = game.state as TwelveThirtyState;
      expect(state.dice.length, 6);
    });

    test('selectDirection sets playLow', () {
      game.start();
      game.selectDirection(true);
      final state = game.state as TwelveThirtyState;
      expect(state.playLow, true);
    });

    test('selectDirection sets playLow false for high play', () {
      game.start();
      game.selectDirection(false);
      final state = game.state as TwelveThirtyState;
      expect(state.playLow, false);
    });

    test('toggleKeep marks die as kept', () {
      game.start();
      game.selectDirection(true);
      game.toggleKeep(0);
      final state = game.state as TwelveThirtyState;
      expect(state.kept[0], true);
    });

    test('toggleKeep unmarks die when other kept', () {
      game.start();
      game.selectDirection(true);
      game.toggleKeep(0);
      game.toggleKeep(1);
      game.toggleKeep(0);
      final state = game.state as TwelveThirtyState;
      expect(state.kept[0], false);
      expect(state.kept[1], true);
    });

    test('cannot keep zero dice', () {
      game.start();
      game.selectDirection(true);
      game.toggleKeep(0);
      game.toggleKeep(0);
      final state = game.state as TwelveThirtyState;
      final keptCount = state.kept.where((k) => k).length;
      expect(keptCount, 1);
    });

    test('cannot unkeep last die', () {
      game.start();
      game.selectDirection(true);
      game.toggleKeep(0);
      expect((game.state as TwelveThirtyState).kept[0], true);
      game.toggleKeep(0);
      expect((game.state as TwelveThirtyState).kept[0], true);
      game.toggleKeep(1);
      expect((game.state as TwelveThirtyState).kept[1], true);
      game.toggleKeep(0);
      expect((game.state as TwelveThirtyState).kept[0], false);
    });

    test('pause sets status to paused', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
    });

    test('resume sets status to playing', () {
      game.start();
      game.pause();
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('TwelveThirtyState toJson and fromJson round-trip', () {
      final state = TwelveThirtyState(
        status: GameStatus.playing,
        score: 42,
        elapsedTime: const Duration(seconds: 10),
        dice: [1, 2, 3, 4, 5, 6],
        kept: [true, false, true, false, true, false],
        playerHP: 25,
        cpuHP: 20,
        isPlayerTurn: true,
        playLow: true,
        isPenaltyPhase: true,
        targetValue: 6,
        penaltyCount: 3,
        message: 'test',
      );
      final json = state.toJson();
      final restored = TwelveThirtyState.fromJson(json);
      expect(restored.score, 42);
      expect(restored.dice, [1, 2, 3, 4, 5, 6]);
      expect(restored.playerHP, 25);
      expect(restored.cpuHP, 20);
      expect(restored.playLow, true);
      expect(restored.targetValue, 6);
      expect(restored.penaltyCount, 3);
    });

    test('keptSum calculates sum of kept dice', () {
      final state = TwelveThirtyState(
        status: GameStatus.playing,
        score: 0,
        elapsedTime: Duration.zero,
        dice: [1, 2, 3, 4, 5, 6],
        kept: [true, true, true, false, false, false],
      );
      expect(state.keptSum, 6);
    });

    test('diceSum calculates total sum', () {
      final state = TwelveThirtyState(
        status: GameStatus.playing,
        score: 0,
        elapsedTime: Duration.zero,
        dice: [1, 2, 3, 4, 5, 6],
        kept: List.filled(6, false),
      );
      expect(state.diceSum, 21);
    });
  });
}
