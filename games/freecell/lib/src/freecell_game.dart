import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'freecell_state.dart';

int _suit(int card) => card ~/ 13;
int _rank(int card) => card % 13;
bool _isRed(int card) => _suit(card) < 2;

class FreeCellGame extends GameInstance {
  static const int tableauCount = 8;
  static const int freeCellCount = 4;
  static const int foundationCount = 4;

  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  late List<List<int>> _tableau;
  late List<int?> _freeCells;
  late List<List<int>> _foundations;
  int? _selectedSourceType;
  int? _selectedSourceIndex;
  int? _selectedCardIndex;
  int _moves = 0;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  static const int srcTableau = 0;
  static const int srcFreeCell = 1;
  static const int srcFoundation = 2;

  @override
  late FreeCellState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initDeal() {
    final deck = List.generate(52, (i) => i)..shuffle(_random);

    _tableau = List.generate(tableauCount, (_) => <int>[]);
    int cardIndex = 0;
    for (int i = 0; i < 52; i++) {
      _tableau[i % tableauCount].add(deck[cardIndex++]);
    }

    _freeCells = List.filled(freeCellCount, null);
    _foundations = List.generate(foundationCount, (_) => <int>[]);
    _selectedSourceType = null;
    _selectedSourceIndex = null;
    _selectedCardIndex = null;
    _moves = 0;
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

  void tapTableau(int col) {
    if (state.status != GameStatus.playing) return;
    final column = _tableau[col];

    if (_selectedSourceType != null) {
      _tryMoveToTableau(col);
      return;
    }

    if (column.isEmpty) return;
    _selectedSourceType = srcTableau;
    _selectedSourceIndex = col;
    _selectedCardIndex = column.length - 1;
    _updateState(GameStatus.playing);
  }

  void tapFreeCell(int index) {
    if (state.status != GameStatus.playing) return;

    if (_selectedSourceType != null) {
      if (_freeCells[index] != null) return;
      _moveToFreeCell(index);
      return;
    }

    if (_freeCells[index] == null) return;
    _selectedSourceType = srcFreeCell;
    _selectedSourceIndex = index;
    _selectedCardIndex = 0;
    _updateState(GameStatus.playing);
  }

  void tapFoundation(int index) {
    if (state.status != GameStatus.playing) return;

    if (_selectedSourceType != null) {
      _tryMoveToFoundation(index);
      return;
    }

    if (_foundations[index].isEmpty) return;
    _selectedSourceType = srcFoundation;
    _selectedSourceIndex = index;
    _selectedCardIndex = _foundations[index].length - 1;
    _updateState(GameStatus.playing);
  }

  void _clearSelection() {
    _selectedSourceType = null;
    _selectedSourceIndex = null;
    _selectedCardIndex = null;
  }

  int _getSelectedCard() {
    if (_selectedSourceType == null) return -1;
    if (_selectedSourceType == srcTableau) {
      final col = _tableau[_selectedSourceIndex!];
      if (col.isEmpty) return -1;
      return col.last;
    }
    if (_selectedSourceType == srcFreeCell) {
      return _freeCells[_selectedSourceIndex!] ?? -1;
    }
    if (_selectedSourceType == srcFoundation) {
      final f = _foundations[_selectedSourceIndex!];
      if (f.isEmpty) return -1;
      return f.last;
    }
    return -1;
  }

  bool _removeSelectedCard() {
    if (_selectedSourceType == null) return false;
    if (_selectedSourceType == srcTableau) {
      final col = _tableau[_selectedSourceIndex!];
      if (col.isEmpty) return false;
      col.removeLast();
      return true;
    }
    if (_selectedSourceType == srcFreeCell) {
      _freeCells[_selectedSourceIndex!] = null;
      return true;
    }
    return false;
  }

  void _moveToFreeCell(int index) {
    final card = _getSelectedCard();
    if (card == -1) return;
    if (_freeCells[index] != null) return;
    _removeSelectedCard();
    _freeCells[index] = card;
    _moves++;
    _clearSelection();
    _updateState(GameStatus.playing);
  }

  void _tryMoveToFoundation(int index) {
    final card = _getSelectedCard();
    if (card == -1) return;

    final targetPile = _foundations[index];

    if (targetPile.isEmpty) {
      if (_rank(card) != 0) return;
    } else {
      final topCard = targetPile.last;
      if (_suit(card) != _suit(topCard)) return;
      if (_rank(card) != _rank(topCard) + 1) return;
    }

    _removeSelectedCard();
    targetPile.add(card);
    _moves++;
    _clearSelection();
    _checkWin();
    _updateState(GameStatus.playing);
  }

  void _tryMoveToTableau(int col) {
    final card = _getSelectedCard();
    if (card == -1) return;

    final column = _tableau[col];

    if (column.isNotEmpty) {
      final topTarget = column.last;
      if (_isRed(card) == _isRed(topTarget)) return;
      if (_rank(card) != _rank(topTarget) - 1) return;
    }

    _removeSelectedCard();
    column.add(card);
    _moves++;
    _clearSelection();
    _updateState(GameStatus.playing);
  }

  void _checkWin() {
    int total = 0;
    for (final f in _foundations) {
      total += f.length;
    }
    if (total == 52) {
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
    int base = 0;
    for (final f in _foundations) {
      base += f.length * 10;
    }
    return base;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = FreeCellState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      tableau: _tableau.map((c) => List<int>.from(c)).toList(),
      freeCells: List<int?>.from(_freeCells),
      foundations: _foundations.map((f) => List<int>.from(f)).toList(),
      selectedSourceType: _selectedSourceType,
      selectedSourceIndex: _selectedSourceIndex,
      selectedCardIndex: _selectedCardIndex,
      moves: _moves,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'freecell',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'tableau': _tableau,
        'freeCells': _freeCells,
        'foundations': _foundations,
        'selectedSourceType': _selectedSourceType,
        'selectedSourceIndex': _selectedSourceIndex,
        'selectedCardIndex': _selectedCardIndex,
        'moves': _moves,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _tableau = (json['tableau'] as List)
        .map((c) => List<int>.from(c as List))
        .toList();
    _freeCells = List<int?>.from(json['freeCells'] as List);
    _foundations = (json['foundations'] as List)
        .map((f) => List<int>.from(f as List))
        .toList();
    _selectedSourceType = json['selectedSourceType'] as int?;
    _selectedSourceIndex = json['selectedSourceIndex'] as int?;
    _selectedCardIndex = json['selectedCardIndex'] as int?;
    _moves = json['moves'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
