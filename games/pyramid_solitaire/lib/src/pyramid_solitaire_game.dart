import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'pyramid_solitaire_state.dart';

int _rank(int card) => card % 13;

class PyramidSolitaireGame extends GameInstance {
  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  late List<PyramidCard> _pyramid;
  late List<int> _stock;
  int? _stockTop;
  int _stockIndex = 0;
  int? _firstSelectedIndex;
  bool _stockSelected = false;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late PyramidSolitaireState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initDeal() {
    final deck = List.generate(52, (i) => i)..shuffle(_random);

    _pyramid = [];
    int deckIndex = 0;

    for (int row = 0; row < 7; row++) {
      for (int col = 0; col <= row; col++) {
        _pyramid.add(PyramidCard(card: deck[deckIndex++], row: row, col: col));
      }
    }

    _stock = deck.sublist(deckIndex);
    _stockTop = _stock.isNotEmpty ? _stock.removeLast() : null;
    _stockIndex = _stock.isNotEmpty ? _stock.length : 0;
    _firstSelectedIndex = null;
    _stockSelected = false;
  }

  @override
  void init() {
    _initDeal();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _initDeal();
    _accumulatedTime = Duration.zero;
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
  }

  @override
  void pause() {
    _tickElapsed();
    _pauseTime = DateTime.now();
    _updateState(GameStatus.paused);
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    _updateState(GameStatus.playing);
  }

  @override
  void dispose() {
    _stateController.close();
  }

  bool _isCovered(int index) {
    final pc = _pyramid[index];
    for (int i = 0; i < _pyramid.length; i++) {
      if (i == index) continue;
      final other = _pyramid[i];
      if (other.removed) continue;
      if (other.row == pc.row + 1 &&
          (other.col == pc.col || other.col == pc.col + 1)) {
        return true;
      }
    }
    return false;
  }

  void tapPyramidCard(int index) {
    if (state.status != GameStatus.playing) return;
    final pc = _pyramid[index];
    if (pc.removed) return;
    if (_isCovered(index)) return;

    final cardRank = _rank(pc.card);
    final cardValue = cardRank == 12 ? 13 : cardRank + 1;

    if (_stockSelected && _stockTop != null) {
      final stockRank = _rank(_stockTop!);
      final stockValue = stockRank == 12 ? 13 : stockRank + 1;
      if (cardValue + stockValue == 13) {
        pc.removed = true;
        _stockSelected = false;
        _stockTop = _stock.isNotEmpty ? _stock.removeLast() : null;
        _updateScore();
        _checkWin();
        _updateState(GameStatus.playing);
        return;
      }
      _stockSelected = false;
      _firstSelectedIndex = null;
      _updateState(GameStatus.playing);
      return;
    }

    if (_firstSelectedIndex == null) {
      if (cardValue == 13) {
        pc.removed = true;
        _updateScore();
        _checkWin();
        _updateState(GameStatus.playing);
        return;
      }
      _firstSelectedIndex = index;
      _updateState(GameStatus.playing);
      return;
    }

    if (_firstSelectedIndex == index) {
      _firstSelectedIndex = null;
    _stockSelected = false;
      _updateState(GameStatus.playing);
      return;
    }

    final firstPc = _pyramid[_firstSelectedIndex!];
    final firstRank = _rank(firstPc.card);
    final firstValue = firstRank == 12 ? 13 : firstRank + 1;

    if (firstValue + cardValue == 13) {
      firstPc.removed = true;
      pc.removed = true;
      _firstSelectedIndex = null;
    _stockSelected = false;
      _updateScore();
      _checkWin();
      _updateState(GameStatus.playing);
      return;
    }

    _firstSelectedIndex = index;
    _updateState(GameStatus.playing);
  }

  void tapStock() {
    if (state.status != GameStatus.playing) return;
    if (_stockTop == null) {
      if (_stock.isNotEmpty) {
        _stockTop = _stock.removeLast();
      }
      _firstSelectedIndex = null;
      _stockSelected = false;
      _updateState(GameStatus.playing);
      return;
    }

    if (_stockSelected) {
      _stockSelected = false;
      _updateState(GameStatus.playing);
      return;
    }

    if (_firstSelectedIndex != null) {
      final firstPc = _pyramid[_firstSelectedIndex!];
      final firstRank = _rank(firstPc.card);
      final firstValue = firstRank == 12 ? 13 : firstRank + 1;
      final stockRank = _rank(_stockTop!);
      final stockValue = stockRank == 12 ? 13 : stockRank + 1;

      if (firstValue + stockValue == 13) {
        firstPc.removed = true;
        _firstSelectedIndex = null;
        _stockSelected = false;
        _updateScore();
        _stockTop = _stock.isNotEmpty ? _stock.removeLast() : null;
        _checkWin();
      }
      _firstSelectedIndex = null;
      _stockSelected = false;
      _updateState(GameStatus.playing);
      return;
    }

    _firstSelectedIndex = null;
    _stockSelected = true;
    _updateState(GameStatus.playing);
  }

  void _updateScore() {}

  void _checkWin() {
    bool allCleared = true;
    for (final pc in _pyramid) {
      if (!pc.removed) {
        allCleared = false;
        break;
      }
    }
    if (allCleared) {
      _tickElapsed();
      _updateState(GameStatus.won);
    }
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore() {
    int removed = 0;
    for (final pc in _pyramid) {
      if (pc.removed) removed++;
    }
    return removed * 10;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = PyramidSolitaireState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      pyramid: _pyramid
          .map(
            (pc) => PyramidCard(
              card: pc.card,
              row: pc.row,
              col: pc.col,
              removed: pc.removed,
            ),
          )
          .toList(),
      stock: List.from(_stock),
      stockTop: _stockTop,
      stockIndex: _stockIndex,
      firstSelectedIndex: _firstSelectedIndex,
      stockSelected: _stockSelected,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'pyramid_solitaire',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'pyramid': _pyramid.map((pc) => pc.toJson()).toList(),
        'stock': _stock,
        'stockTop': _stockTop,
        'stockIndex': _stockIndex,
        'firstSelectedIndex': _firstSelectedIndex,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _pyramid = (json['pyramid'] as List)
        .map((pc) => PyramidCard.fromJson(pc as Map<String, dynamic>))
        .toList();
    _stock = List<int>.from(json['stock'] as List);
    _stockTop = json['stockTop'] as int?;
    _stockIndex = json['stockIndex'] as int;
    _firstSelectedIndex = json['firstSelectedIndex'] as int?;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
