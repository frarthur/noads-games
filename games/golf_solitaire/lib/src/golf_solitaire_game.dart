import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'golf_solitaire_state.dart';

int _rank(int card) => card % 13;

class GolfSolitaireGame extends GameInstance {
  static const int columnCount = 7;
  static const int columnHeight = 5;

  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  late List<List<int>> _columns;
  late List<int> _stock;
  late List<int> _waste;
  int? _currentStockCard;
  int _stockIndex = 0;
  int _removedCount = 0;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late GolfSolitaireState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initDeal() {
    final deck = List.generate(52, (i) => i)..shuffle(_random);

    _columns = List.generate(columnCount, (_) => <int>[]);

    int deckIndex = 0;
    for (int row = 0; row < columnHeight; row++) {
      for (int col = 0; col < columnCount; col++) {
        _columns[col].add(deck[deckIndex++]);
      }
    }

    _stock = deck.sublist(deckIndex);
    _waste = [];
    _currentStockCard = _stock.isNotEmpty ? _stock.removeLast() : null;
    _stockIndex = _stock.length;
    _removedCount = 0;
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

  bool _canRemove(int card) {
    if (_currentStockCard == null) return false;
    final currentRank = _rank(_currentStockCard!);
    final cardRank = _rank(card);

    final diff = (cardRank - currentRank) % 13;
    if (diff < 0) {
      return diff + 13 == 1 || diff + 13 == 12;
    }
    return diff == 1 || diff == 12;
  }

  void tapColumn(int col) {
    if (state.status != GameStatus.playing) return;
    if (_columns[col].isEmpty) return;

    final card = _columns[col].last;
    if (!_canRemove(card)) return;

    _columns[col].removeLast();
    _removedCount++;

    _checkWin();
    _updateState(GameStatus.playing);
  }

  void tapStock() {
    if (state.status != GameStatus.playing) return;

    if (_stock.isEmpty) {
      if (_waste.isEmpty) {
        _currentStockCard = null;
        _stockIndex = 0;
        _checkWin();
        _updateState(GameStatus.playing);
        return;
      }
      _stock = List.from(_waste.reversed);
      _waste.clear();
    }

    if (_currentStockCard != null) {
      _waste.add(_currentStockCard!);
    }
    _currentStockCard = _stock.removeLast();
    _stockIndex = _stock.length;
    _updateState(GameStatus.playing);
  }

  void _checkWin() {
    bool allEmpty = true;
    for (final col in _columns) {
      if (col.isNotEmpty) {
        allEmpty = false;
        break;
      }
    }
    if (allEmpty) {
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
    return _removedCount * 10;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = GolfSolitaireState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      columns: _columns.map((c) => List<int>.from(c)).toList(),
      stock: List.from(_stock),
      waste: List.from(_waste),
      currentStockCard: _currentStockCard,
      stockIndex: _stockIndex,
      removedCount: _removedCount,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'golf_solitaire',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'columns': _columns,
        'stock': _stock,
        'waste': _waste,
        'currentStockCard': _currentStockCard,
        'stockIndex': _stockIndex,
        'removedCount': _removedCount,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _columns = (json['columns'] as List)
        .map((c) => List<int>.from(c as List))
        .toList();
    _stock = List<int>.from(json['stock'] as List);
    _waste = json['waste'] != null ? List<int>.from(json['waste'] as List) : [];
    _currentStockCard = json['currentStockCard'] as int?;
    _stockIndex = json['stockIndex'] as int;
    _removedCount = json['removedCount'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
