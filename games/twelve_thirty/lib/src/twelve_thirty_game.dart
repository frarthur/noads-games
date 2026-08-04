import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'twelve_thirty_generator.dart';
import 'twelve_thirty_state.dart';

class TwelveThirtyGame extends GameInstance {
  final TwelveThirtyGenerator _generator;
  final GameDifficulty _difficulty;

  @override
  late TwelveThirtyState state;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;
  Timer? _cpuTimer;
  bool _disposed = false;
  bool _cpuPlayLow = false;

  TwelveThirtyGame({TwelveThirtyGenerator? generator, GameDifficulty difficulty = GameDifficulty.easy})
    : _generator = generator ?? TwelveThirtyGenerator(),
      _difficulty = difficulty {
    _initState();
  }

  bool get isRealDice => _difficulty == GameDifficulty.hard;

  void _initState() {
    final dice = List.filled(6, 0);
    state = TwelveThirtyState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      dice: dice,
      kept: List.filled(6, false), locked: List.filled(6, false),
    );
  }

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  @override
  void init() {
    _initState();
    _emit();
  }

  @override
  void start() {
    _initState();
    state = state.copyWith(status: GameStatus.playing);
    _startTime = DateTime.now();
    _accumulatedTime = Duration.zero;
    _emit();
  }

  @override
  void pause() {
    _cpuTimer?.cancel();
    _pauseTime = DateTime.now();
    state = state.copyWith(status: GameStatus.paused);
    _emit();
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    state = state.copyWith(status: GameStatus.playing);
    _emit();
  }

  @override
  void dispose() {
    _disposed = true;
    _cpuTimer?.cancel();
    _stateController.close();
  }

  void setDieValue(int index) {
    if (!isRealDice) return;
    if (state.status != GameStatus.playing) return;
    if (!state.isPlayerTurn) return;
    if (index < 0 || index >= state.dice.length) return;
    if (state.locked[index]) return;
    if (state.kept[index]) return;

    final newDice = List<int>.from(state.dice);
    newDice[index] = newDice[index] >= 6 ? 1 : newDice[index] + 1;
    state = state.copyWith(dice: newDice);
    _updateElapsedTime();
    _emit();
  }

  void toggleKeep(int index) {
    if (state.status != GameStatus.playing) return;
    if (!state.isPlayerTurn) return;
    if (state.isPenaltyPhase) return;
    if (index < 0 || index >= state.dice.length) return;
    if (state.locked[index]) return;

    final newKept = List<bool>.from(state.kept);
    newKept[index] = !newKept[index];
    if (newKept.where((k) => k).isEmpty) return;

    state = state.copyWith(kept: newKept, clearMessage: true);

    if (newKept.every((k) => k)) {
      _autoDetermineAndStartPenalty();
    }

    _updateElapsedTime();
    _emit();
  }

  void rollDice() {
    if (state.status != GameStatus.playing) return;
    if (!state.isPlayerTurn) return;
    if (state.isPenaltyPhase) return;
    if (state.allDiceKept) return;

    final isFirstRoll = state.dice.every((d) => d == 0);
    final keptCount = state.kept.where((k) => k).length;
    if (!isFirstRoll && keptCount == 0) return;
    if (!isFirstRoll) {
      final hasNewKept = state.kept.asMap().entries.any((e) => e.value && !state.locked[e.key]);
      if (!hasNewKept) return;
    }

    final newLocked = List<bool>.from(state.locked);
    for (var i = 0; i < 6; i++) {
      if (state.kept[i]) newLocked[i] = true;
    }

    final newDice = List<int>.from(state.dice);
    for (int i = 0; i < state.dice.length; i++) {
      if (!newLocked[i] || isFirstRoll) {
        newDice[i] = _generator.randomInt(6) + 1;
      }
    }

    final newKept = isFirstRoll ? List<bool>.filled(6, false) : List<bool>.from(state.kept);
    state = state.copyWith(
      dice: newDice, kept: newKept, locked: newLocked, clearMessage: true,
    );
    _updateElapsedTime();
    _emit();
  }

  void confirmKeep() {
    if (state.status != GameStatus.playing) return;
    if (!state.isPlayerTurn) return;
    if (state.isPenaltyPhase) return;
    if (state.allDiceKept) return;

    final keptCount = state.kept.where((k) => k).length;
    if (keptCount == 0) return;

    _autoDetermineAndStartPenalty();
    _updateElapsedTime();
    _emit();
  }

  void _autoDetermineAndStartPenalty() {
    final sum = state.keptSum;

    if (sum <= 12) {
      state = state.copyWith(playLow: true, allDiceKept: true);
      _startPenaltyPhaseIfGoalReached();
    } else if (sum >= 30) {
      state = state.copyWith(playLow: false, allDiceKept: true);
      _startPenaltyPhaseIfGoalReached();
    } else {
      state = state.copyWith(
        message: 'Somme $sum invalide (13-29) — gardez ou relancez',
      );
    }
  }

  void _startPenaltyPhaseIfGoalReached() {
    if (!state.goalReached) return;

    final achieved = state.keptSum;
    final targetValue = state.playLow! ? 12 - achieved : achieved - 30;
    if (targetValue <= 0) return;

    final newDice = isRealDice ? List.filled(6, 1) : _generator.rollDice(6);
    final newKept = List<bool>.generate(6, (_) => false);
    int penaltyCount = 0;

    for (int i = 0; i < 6; i++) {
      if (newDice[i] == targetValue) {
        newKept[i] = true;
        penaltyCount++;
      }
    }

    state = state.copyWith(
      dice: newDice,
      kept: newKept,
      isPenaltyPhase: true,
      targetValue: targetValue,
      penaltyCount: penaltyCount,
      roundScore: penaltyCount * targetValue,
      message: 'Phase de pénalité ! Cible : $targetValue',
      allDiceKept: newKept.every((k) => k),
    );
  }

  void penaltyRoll() {
    if (state.status != GameStatus.playing) return;
    if (!state.isPlayerTurn) return;
    if (!state.isPenaltyPhase) return;
    if (state.allDiceKept) return;

    final newDice = List<int>.from(state.dice);
    final newKept = List<bool>.from(state.kept);
    int newMatches = 0;

    for (int i = 0; i < 6; i++) {
      if (!newKept[i]) {
        if (!isRealDice) {
          newDice[i] = _generator.randomInt(6) + 1;
        }
        if (newDice[i] == state.targetValue) {
          newKept[i] = true;
          newMatches++;
        }
      }
    }

    final totalPenalty = state.penaltyCount + newMatches;

    if (newMatches == 0) {
      _applyPenaltyDamage();
      _startNextTurn();
      return;
    }

    final allDone = newKept.every((k) => k);

    state = state.copyWith(
      dice: newDice,
      kept: newKept,
      penaltyCount: totalPenalty,
      roundScore: totalPenalty * state.targetValue,
      allDiceKept: allDone,
      message: allDone
          ? 'Tous les dés correspondent !'
          : '+$newMatches dé(s) !',
    );

    if (allDone) {
      _applyPenaltyDamage();
      _startNextTurn();
    }

    _updateElapsedTime();
    _emit();
  }

  void endTurn() {
    if (state.status != GameStatus.playing) return;
    if (!state.isPlayerTurn) return;

    if (state.isPenaltyPhase) {
      _applyPenaltyDamage();
    }

    _startNextTurn();
  }

  void _applyPenaltyDamage() {
    final damage = state.roundScore;
    if (state.isPlayerTurn) {
      final newCpuHP = (state.cpuHP - damage).clamp(0, 30);
      state = state.copyWith(
        cpuHP: newCpuHP,
        message: 'Vous infligez $damage dégâts au CPU !',
      );

      if (newCpuHP <= 0) {
        state = state.copyWith(status: GameStatus.won);
        _updateElapsedTime();
        _emit();
        return;
      }
    } else {
      final newPlayerHP = (state.playerHP - damage).clamp(0, 30);
      state = state.copyWith(
        playerHP: newPlayerHP,
        message: 'Le CPU vous inflige $damage dégâts !',
      );

      if (newPlayerHP <= 0) {
        state = state.copyWith(status: GameStatus.lost);
        _updateElapsedTime();
        _emit();
        return;
      }
    }
  }

  void _startNextTurn() {
    if (state.status != GameStatus.playing) return;

    final wasPlayerTurn = state.isPlayerTurn;
    final newIsPlayerTurn = !wasPlayerTurn;
    final dice = (isRealDice && newIsPlayerTurn) ? List.filled(6, 1) : _generator.rollDice(6);

    state = state.copyWith(
      dice: dice,
      kept: List.filled(6, false), locked: List.filled(6, false),
      isPlayerTurn: newIsPlayerTurn,
      clearPlayLow: true,
      isPenaltyPhase: false,
      targetValue: 0,
      penaltyCount: 0,
      roundScore: 0,
      allDiceKept: false,
      message: newIsPlayerTurn ? 'À votre tour !' : 'Tour du CPU...',
    );

    _updateElapsedTime();
    _emit();

    if (!newIsPlayerTurn) {
      _startCpuTurn();
    }
  }

  void _startCpuTurn() {
    _cpuPlayLow = _generator.randomDouble() < 0.5;
    _cpuTimer?.cancel();
    _cpuTimer = Timer(const Duration(seconds: 1), () {
      if (_disposed || state.status != GameStatus.playing) return;
      _cpuChooseKeeps();
    });
  }

  void _cpuChooseKeeps() {
    if (_disposed || state.status != GameStatus.playing) return;

    final newDice = List<int>.from(state.dice);
    final newKept = List<bool>.filled(6, false);

    for (int i = 0; i < newDice.length; i++) {
      if (_cpuPlayLow) {
        if (newDice[i] <= 2) {
          newKept[i] = true;
        }
      } else {
        if (newDice[i] >= 5) {
          newKept[i] = true;
        }
      }
    }

    if (newKept.every((k) => !k)) {
      int bestIdx = 0;
      int bestVal = _cpuPlayLow ? 7 : 0;
      for (int i = 0; i < newDice.length; i++) {
        if (_cpuPlayLow) {
          if (newDice[i] < bestVal) {
            bestVal = newDice[i];
            bestIdx = i;
          }
        } else {
          if (newDice[i] > bestVal) {
            bestVal = newDice[i];
            bestIdx = i;
          }
        }
      }
      newKept[bestIdx] = true;
    }

    final allKept = newKept.every((k) => k);
    state = state.copyWith(kept: newKept, allDiceKept: allKept);

    final achieved = state.keptSum;
    final goalReached = _cpuPlayLow ? achieved <= 12 : achieved >= 30;

    if (goalReached) {
      state = state.copyWith(playLow: _cpuPlayLow);
      _startPenaltyPhaseIfGoalReached();

      if (state.status != GameStatus.playing) {
        _emit();
        return;
      }

      _emit();
      _cpuTimer = Timer(const Duration(milliseconds: 800), () {
        if (_disposed || state.status != GameStatus.playing) return;
        _cpuPenaltyTurn();
      });
    } else if (allKept) {
      state = state.copyWith(message: 'Le CPU garde tous ses dés mais rate.');
      _emit();
      _cpuTimer = Timer(const Duration(seconds: 1), () {
        if (_disposed || state.status != GameStatus.playing) return;
        _startNextTurn();
      });
    } else {
      state = state.copyWith(message: 'Le CPU garde ses dés et relance...');
      _emit();

      _cpuTimer = Timer(const Duration(milliseconds: 800), () {
        if (_disposed || state.status != GameStatus.playing) return;
        _cpuReroll();
      });
    }
  }

  void _cpuReroll() {
    if (_disposed || state.status != GameStatus.playing) return;

    final newDice = List<int>.from(state.dice);
    for (int i = 0; i < state.dice.length; i++) {
      if (!state.kept[i]) {
        newDice[i] = _generator.randomInt(6) + 1;
      }
    }

    state = state.copyWith(dice: newDice);

    final newKept = List<bool>.from(state.kept);

    for (int i = 0; i < newDice.length; i++) {
      if (!newKept[i]) {
        if (_cpuPlayLow) {
          if (newDice[i] <= 2) {
            newKept[i] = true;
          }
        } else {
          if (newDice[i] >= 5) {
            newKept[i] = true;
          }
        }
      }
    }

    final allKept = newKept.every((k) => k);
    state = state.copyWith(kept: newKept, allDiceKept: allKept);

    final achieved = state.keptSum;
    final goalReached = _cpuPlayLow ? achieved <= 12 : achieved >= 30;

    if (goalReached) {
      state = state.copyWith(playLow: _cpuPlayLow);
      _startPenaltyPhaseIfGoalReached();

      if (state.status != GameStatus.playing) {
        _emit();
        return;
      }

      _emit();
      _cpuTimer = Timer(const Duration(milliseconds: 800), () {
        if (_disposed || state.status != GameStatus.playing) return;
        _cpuPenaltyTurn();
      });
    } else if (allKept) {
      state = state.copyWith(message: 'Le CPU garde tous ses dés mais rate.');
      _emit();
      _cpuTimer = Timer(const Duration(seconds: 1), () {
        if (_disposed || state.status != GameStatus.playing) return;
        _startNextTurn();
      });
    } else {
      state = state.copyWith(message: 'Le CPU relance...');
      _emit();
      _cpuTimer = Timer(const Duration(milliseconds: 800), () {
        if (_disposed || state.status != GameStatus.playing) return;
        _cpuReroll();
      });
    }
  }

  void _cpuPenaltyTurn() {
    if (_disposed || state.status != GameStatus.playing) return;
    if (!state.isPenaltyPhase) return;
    if (state.allDiceKept) return;

    _cpuTimer = Timer(const Duration(milliseconds: 600), () {
      if (_disposed || state.status != GameStatus.playing) return;

      final newDice = List<int>.from(state.dice);
      final newKept = List<bool>.from(state.kept);
      int newMatches = 0;

      for (int i = 0; i < 6; i++) {
        if (!newKept[i]) {
          newDice[i] = _generator.randomInt(6) + 1;
          if (newDice[i] == state.targetValue) {
            newKept[i] = true;
            newMatches++;
          }
        }
      }

      final totalPenalty = state.penaltyCount + newMatches;

      if (newMatches == 0) {
        _applyPenaltyDamage();
        if (state.status != GameStatus.playing) {
          _emit();
          return;
        }
        _startNextTurn();
        return;
      }

      final allDone = newKept.every((k) => k);
      state = state.copyWith(
        dice: newDice,
        kept: newKept,
        penaltyCount: totalPenalty,
        roundScore: totalPenalty * state.targetValue,
        allDiceKept: allDone,
      );

      if (allDone) {
        _applyPenaltyDamage();
        if (state.status != GameStatus.playing) {
          _emit();
          return;
        }
        _startNextTurn();
        return;
      }

      _emit();
      _cpuPenaltyTurn();
    });
  }

  void _updateElapsedTime() {
    final now = DateTime.now();
    final elapsed = _startTime != null
        ? _accumulatedTime + now.difference(_startTime!)
        : _accumulatedTime;
    state = state.copyWith(elapsedTime: elapsed);
  }

  void _emit() {
    if (!_disposed) {
      _stateController.add(state);
    }
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'twelve_thirty',
      version: 1,
      savedAt: DateTime.now(),
      data: state.toJson(),
    );
  }

  @override
  Future<void> load(SaveData data) async {
    state = TwelveThirtyState.fromJson(data.data);
    _emit();
  }
}
