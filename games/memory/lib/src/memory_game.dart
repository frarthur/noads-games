import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'memory_state.dart';

class MemoryGame extends GameInstance {
  final int _cols;
  final int _rows;
  late List<MemoryCard> _cards;
  int _attempts = 0;
  int _matchedPairs = 0;
  int? _firstFlippedId;
  bool _waitingForFlipBack = false;

  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  static const _symbols = [
    '🐶',
    '🐱',
    '🐭',
    '🐹',
    '🐰',
    '🦊',
    '🐻',
    '🐼',
    '🐨',
    '🐯',
    '🦁',
    '🐮',
    '🐷',
    '🐸',
    '🐵',
    '🐔',
    '🐧',
    '🐦',
    '🐤',
    '🦋',
    '🐙',
    '🐳',
    '🐬',
    '🦀',
    '🍎',
    '🍊',
    '🍋',
    '🍇',
    '🍓',
    '🍒',
  ];

  MemoryGame({int cols = 4, int rows = 4}) : _cols = cols, _rows = rows;

  int get totalPairs => (_cols * _rows) ~/ 2;

  @override
  late MemoryState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initCards() {
    final shuffledSymbols = List<String>.from(_symbols)..shuffle(_random);
    final pairSymbols = shuffledSymbols.take(totalPairs).toList();
    final cardList = <MemoryCard>[];
    var id = 0;
    for (var pairId = 0; pairId < pairSymbols.length; pairId++) {
      cardList.add(
        MemoryCard(id: id++, pairId: pairId, symbol: pairSymbols[pairId]),
      );
      cardList.add(
        MemoryCard(id: id++, pairId: pairId, symbol: pairSymbols[pairId]),
      );
    }
    cardList.shuffle(_random);
    _cards = cardList;
    _attempts = 0;
    _matchedPairs = 0;
    _firstFlippedId = null;
    _waitingForFlipBack = false;
  }

  @override
  void init() {
    _initCards();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _initCards();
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

  Future<void> flipCard(int cardId) async {
    if (state.status != GameStatus.playing) return;
    if (_waitingForFlipBack) return;

    final card = _cards.firstWhere((c) => c.id == cardId);
    if (card.isFlipped || card.isMatched) return;

    if (_firstFlippedId == null) {
      card.isFlipped = true;
      _firstFlippedId = cardId;
      _updateState(GameStatus.playing);
    } else {
      card.isFlipped = true;
      _attempts++;
      _updateState(GameStatus.playing);

      final firstCard = _cards.firstWhere((c) => c.id == _firstFlippedId);

      if (firstCard.pairId == card.pairId) {
        firstCard.isMatched = true;
        card.isMatched = true;
        _matchedPairs++;
        _firstFlippedId = null;

        if (_matchedPairs == totalPairs) {
          _tickElapsed();
          _updateState(GameStatus.won);
        }
      } else {
        _waitingForFlipBack = true;
        _updateState(GameStatus.playing);
        await Future.delayed(const Duration(milliseconds: 800));
        if (_waitingForFlipBack) {
          firstCard.isFlipped = false;
          card.isFlipped = false;
          _firstFlippedId = null;
          _waitingForFlipBack = false;
          _updateState(GameStatus.playing);
        }
      }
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
    if (_matchedPairs == 0) return 0;
    final accuracy = _matchedPairs / _attempts;
    return (_matchedPairs * 100 * accuracy).round();
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = MemoryState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      cards: _cards
          .map(
            (c) => MemoryCard(
              id: c.id,
              pairId: c.pairId,
              symbol: c.symbol,
              isFlipped: c.isFlipped,
              isMatched: c.isMatched,
            ),
          )
          .toList(),
      cols: _cols,
      rows: _rows,
      attempts: _attempts,
      matchedPairs: _matchedPairs,
      totalPairs: totalPairs,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'memory',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'cards': _cards.map((c) => c.toJson()).toList(),
        'attempts': _attempts,
        'matchedPairs': _matchedPairs,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
        'cols': _cols,
        'rows': _rows,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _cards = (json['cards'] as List)
        .map((c) => MemoryCard.fromJson(c as Map<String, dynamic>))
        .toList();
    _attempts = json['attempts'] as int;
    _matchedPairs = json['matchedPairs'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
