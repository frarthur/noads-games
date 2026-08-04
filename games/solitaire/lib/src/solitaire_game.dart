import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'solitaire_state.dart';

enum SolitaireMode { english, french, german, asymmetrical, diamond }

int suit(int card) => card ~/ 13;
int rank(int card) => card % 13;
bool isRed(int card) => suit(card) < 2;

class SolitaireGame extends GameInstance {
  static const int foundationCount = 4;
  final SolitaireMode _mode;

  int get _tableauCount {
    switch (_mode) {
      case SolitaireMode.german: return 8;
      case SolitaireMode.diamond: return 7;
      default: return 7;
    }
  }

  int get _drawCount {
    switch (_mode) {
      case SolitaireMode.english: return 1;
      default: return 3;
    }
  }

  bool get _infinitePasses {
    switch (_mode) {
      case SolitaireMode.english: return false;
      default: return true;
    }
  }

  List<int> get _columnHeights {
    switch (_mode) {
      case SolitaireMode.diamond: return const [1, 2, 3, 4, 3, 2, 1];
      default: return List.generate(_tableauCount, (i) => i + 1);
    }
  }

  SolitaireGame({required SolitaireMode mode}) : _mode = mode;

  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();
  final List<_Snapshot> _undoStack = [];

  late List<CardPile> _tableau;
  late List<CardPile> _foundations;
  late CardPile _stock;
  late CardPile _waste;
  int? _selectedPileId;
  int? _selectedCardIndex;
  int _moves = 0;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late SolitaireState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _pushUndo() {
    _undoStack.add(
      _Snapshot(
        tableau: _tableau.map((p) => p.copyWith()).toList(),
        foundations: _foundations.map((p) => p.copyWith()).toList(),
        stock: _stock.copyWith(),
        waste: _waste.copyWith(),
        selectedPileId: _selectedPileId,
        selectedCardIndex: _selectedCardIndex,
        moves: _moves,
      ),
    );
  }

  bool canUndo() => _undoStack.isNotEmpty;

  void undo() {
    if (_undoStack.isEmpty) return;
    final snap = _undoStack.removeLast();
    _tableau = snap.tableau;
    _foundations = snap.foundations;
    _stock = snap.stock;
    _waste = snap.waste;
    _selectedPileId = snap.selectedPileId;
    _selectedCardIndex = snap.selectedCardIndex;
    _moves = snap.moves;
    _updateState(GameStatus.playing);
  }

  void _initDeal() {
    final deck = List.generate(52, (i) => i)..shuffle(_random);
    final cols = _tableauCount;
    final heights = _columnHeights;

    _tableau = List.generate(cols, (i) => CardPile(id: i, type: PileType.tableau));
    _foundations = List.generate(
      foundationCount,
      (i) => CardPile(id: i + cols, type: PileType.foundation),
    );

    int deckIndex = 0;
    for (int col = 0; col < cols; col++) {
      for (int row = 0; row < heights[col]; row++) {
        if (row == heights[col] - 1) {
          _tableau[col].cards.add(deck[deckIndex]);
        } else {
          _tableau[col].faceDown.add(deck[deckIndex]);
        }
        deckIndex++;
      }
    }

    _stock = CardPile(
      id: cols + foundationCount,
      type: PileType.stock,
      cards: deck.sublist(deckIndex),
    );
    _waste = CardPile(
      id: cols + foundationCount + 1,
      type: PileType.waste,
    );
    _selectedPileId = null;
    _selectedCardIndex = null;
    _moves = 0;
  }

  @override
  void init() {
    _initDeal();
    _accumulatedTime = Duration.zero;
    _undoStack.clear();
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _initDeal();
    _accumulatedTime = Duration.zero;
    _startTime = DateTime.now();
    _undoStack.clear();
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

  void tapStock() {
    if (state.status != GameStatus.playing) return;
    _pushUndo();

    if (_stock.cards.isEmpty) {
      _stock.cards.addAll(_waste.cards.reversed);
      _waste.cards.clear();
    } else {
      for (int i = 0; i < _drawCount && _stock.cards.isNotEmpty; i++) {
        _waste.cards.add(_stock.cards.removeLast());
      }
    }
    _selectedPileId = null;
    _selectedCardIndex = null;
    _updateState(GameStatus.playing);
  }

  void tapWaste() {
    if (state.status != GameStatus.playing) return;
    if (_waste.cards.isEmpty) return;

    if (_selectedPileId == _waste.id) {
      _selectedPileId = null;
      _selectedCardIndex = null;
      _updateState(GameStatus.playing);
      return;
    }

    _selectedPileId = _waste.id;
    _selectedCardIndex = _waste.cards.length - 1;
    _updateState(GameStatus.playing);
  }

  void tapTableau(int col, [int? cardIndex]) {
    if (state.status != GameStatus.playing) return;
    final pile = _tableau[col];

    if (pile.cards.isEmpty && pile.faceDown.isEmpty) {
      if (_selectedPileId != null) {
        _tryMoveToEmptyTableau(col);
      }
      return;
    }

    if (_selectedPileId == null) {
      if (pile.cards.isEmpty) return;
      _selectedPileId = pile.id;
      _selectedCardIndex = cardIndex ?? pile.cards.length - 1;
      _updateState(GameStatus.playing);
      return;
    }

    if (_selectedPileId == pile.id) {
      if (cardIndex != null &&
          cardIndex != _selectedCardIndex &&
          pile.cards.isNotEmpty &&
          cardIndex < pile.cards.length) {
        _selectedCardIndex = cardIndex;
        _updateState(GameStatus.playing);
        return;
      }
      _selectedPileId = null;
      _selectedCardIndex = null;
      _updateState(GameStatus.playing);
      return;
    }

    _tryMoveToTableau(pile);
  }

  void tapFoundation(int index) {
    if (state.status != GameStatus.playing) return;

    final foundation = _foundations[index];

    if (_selectedPileId == foundation.id) {
      _selectedPileId = null;
      _selectedCardIndex = null;
      _updateState(GameStatus.playing);
      return;
    }

    if (_selectedPileId != null) {
      _tryMoveToFoundation(index);
      return;
    }

    if (foundation.cards.isEmpty) return;

    _selectedPileId = foundation.id;
    _selectedCardIndex = foundation.cards.length - 1;
    _updateState(GameStatus.playing);
  }

  void tapTableauFaceDown(int col) {
    return;
  }

  void _tryMoveToFoundation(int foundationIndex) {
    if (_selectedPileId == null || _selectedCardIndex == null) return;

    final int movingCard = _getSelectedCard();
    if (movingCard == -1) return;

    final targetPile = _foundations[foundationIndex];

    if (targetPile.cards.isEmpty) {
      if (rank(movingCard) != 0) return;
      _pushUndo();
      _removeSelectedCard();
      targetPile.cards.add(movingCard);
      targetPile.foundationSuit = suit(movingCard);
      _moves++;
      _clearSelection();
      _checkWin();
      _updateState(GameStatus.playing);
      return;
    }

    final topCard = targetPile.cards.last;
    if (suit(movingCard) != suit(topCard)) return;
    if (rank(movingCard) != rank(topCard) + 1) return;

    _pushUndo();
    _removeSelectedCard();
    targetPile.cards.add(movingCard);
    _moves++;
    _clearSelection();
    _checkWin();
    _updateState(GameStatus.playing);
  }

  void _tryMoveToTableau(CardPile targetPile) {
    if (_selectedPileId == null || _selectedCardIndex == null) return;

    final movingCard = _getSelectedCard();
    if (movingCard == -1) return;

    if (targetPile.cards.isNotEmpty) {
      final topTarget = targetPile.cards.last;
      if (isRed(movingCard) == isRed(topTarget)) return;
      if (rank(movingCard) != rank(topTarget) - 1) return;
    } else {
      if (rank(movingCard) != 12) return;
    }

    final selectedPile = _getSelectedPileCard();
    if (selectedPile == null) return;
    final fromPileIndex = _findPileIndexById(_selectedPileId!);

    _pushUndo();
    final movingCards = <int>[];
    for (int i = _selectedCardIndex!; i < selectedPile.cards.length; i++) {
      movingCards.add(selectedPile.cards[i]);
    }
    selectedPile.cards.removeRange(
      _selectedCardIndex!,
      selectedPile.cards.length,
    );
    targetPile.cards.addAll(movingCards);

    if (fromPileIndex != -1 && fromPileIndex < _tableauCount) {
      _tryFlipFaceDown(fromPileIndex);
    }

    _moves++;
    _clearSelection();
    _updateState(GameStatus.playing);
  }

  void _tryMoveToEmptyTableau(int col) {
    final movingCard = _getSelectedCard();
    if (movingCard == -1) return;
    if (rank(movingCard) != 12) return;

    final selectedPile = _getSelectedPileCard();
    if (selectedPile == null) return;
    final fromPileIndex = _findPileIndexById(_selectedPileId!);

    _pushUndo();
    final movingCards = <int>[];
    for (int i = _selectedCardIndex!; i < selectedPile.cards.length; i++) {
      movingCards.add(selectedPile.cards[i]);
    }
    selectedPile.cards.removeRange(
      _selectedCardIndex!,
      selectedPile.cards.length,
    );
    _tableau[col].cards.addAll(movingCards);

    if (fromPileIndex != -1 && fromPileIndex < _tableauCount) {
      _tryFlipFaceDown(fromPileIndex);
    }

    _moves++;
    _clearSelection();
    _updateState(GameStatus.playing);
  }

  void _tryFlipFaceDown(int col) {
    final pile = _tableau[col];
    if (pile.cards.isEmpty && pile.faceDown.isNotEmpty) {
      pile.cards.add(pile.faceDown.removeLast());
    }
  }

  int _getSelectedCard() {
    if (_selectedPileId == null || _selectedCardIndex == null) return -1;
    final pileCard = _getSelectedPileCard();
    if (pileCard == null) return -1;
    if (_selectedCardIndex! >= pileCard.cards.length) return -1;
    return pileCard.cards[_selectedCardIndex!];
  }

  CardPile? _getSelectedPileCard() {
    if (_selectedPileId == null) return null;
    final idx = _findPileIndexById(_selectedPileId!);
    if (idx != -1 && idx < _tableauCount) return _tableau[idx];
    if (idx != -1 &&
        idx >= _tableauCount &&
        idx < _tableauCount + foundationCount) {
      return _foundations[idx - _tableauCount];
    }
    if (_selectedPileId == _waste.id) return _waste;
    return null;
  }

  int _findPileIndexById(int id) {
    for (int i = 0; i < _tableau.length; i++) {
      if (_tableau[i].id == id) return i;
    }
    for (int i = 0; i < _foundations.length; i++) {
      if (_foundations[i].id == id) return _tableauCount + i;
    }
    return -1;
  }

  void _removeSelectedCard() {
    if (_selectedPileId == null || _selectedCardIndex == null) return;
    final pileCard = _getSelectedPileCard();
    if (pileCard == null) return;
    if (_selectedCardIndex! >= pileCard.cards.length) return;
    pileCard.cards.removeAt(_selectedCardIndex!);

    final fromPileIndex = _findPileIndexById(_selectedPileId!);
    if (fromPileIndex != -1 && fromPileIndex < _tableauCount) {
      _tryFlipFaceDown(fromPileIndex);
    }
  }

  void _clearSelection() {
    _selectedPileId = null;
    _selectedCardIndex = null;
  }

  void _checkWin() {
    int foundationTotal = 0;
    for (final f in _foundations) {
      foundationTotal += f.cards.length;
    }
    if (foundationTotal == 52) {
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
      base += f.cards.length * 10;
    }
    return base - _moves;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = SolitaireState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      tableau: _tableau.map((p) => p.copyWith()).toList(),
      foundations: _foundations.map((p) => p.copyWith()).toList(),
      stock: _stock.copyWith(),
      waste: _waste.copyWith(),
      selectedPileId: _selectedPileId,
      selectedCardIndex: _selectedCardIndex,
      moves: _moves,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'solitaire',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'tableau': _tableau.map((p) => p.toJson()).toList(),
        'foundations': _foundations.map((p) => p.toJson()).toList(),
        'stock': _stock.toJson(),
        'waste': _waste.toJson(),
        'selectedPileId': _selectedPileId,
        'selectedCardIndex': _selectedCardIndex,
        'moves': _moves,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'undoStack': _undoStack.map((s) => s.toJson()).toList(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _tableau = (json['tableau'] as List)
        .map((p) => CardPile.fromJson(p as Map<String, dynamic>))
        .toList();
    _foundations = (json['foundations'] as List)
        .map((p) => CardPile.fromJson(p as Map<String, dynamic>))
        .toList();
    _stock = CardPile.fromJson(json['stock'] as Map<String, dynamic>);
    _waste = CardPile.fromJson(json['waste'] as Map<String, dynamic>);
    _selectedPileId = json['selectedPileId'] as int?;
    _selectedCardIndex = json['selectedCardIndex'] as int?;
    _moves = json['moves'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _undoStack.clear();
    for (final s in (json['undoStack'] as List)) {
      _undoStack.add(_Snapshot.fromJson(s as Map<String, dynamic>));
    }
    _updateState(GameStatus.idle);
  }
}

class _Snapshot {
  final List<CardPile> tableau;
  final List<CardPile> foundations;
  final CardPile stock;
  final CardPile waste;
  final int? selectedPileId;
  final int? selectedCardIndex;
  final int moves;

  _Snapshot({
    required this.tableau,
    required this.foundations,
    required this.stock,
    required this.waste,
    this.selectedPileId,
    this.selectedCardIndex,
    required this.moves,
  });

  Map<String, dynamic> toJson() => {
    'tableau': tableau.map((p) => p.toJson()).toList(),
    'foundations': foundations.map((p) => p.toJson()).toList(),
    'stock': stock.toJson(),
    'waste': waste.toJson(),
    'selectedPileId': selectedPileId,
    'selectedCardIndex': selectedCardIndex,
    'moves': moves,
  };

  factory _Snapshot.fromJson(Map<String, dynamic> json) => _Snapshot(
    tableau: (json['tableau'] as List)
        .map((p) => CardPile.fromJson(p as Map<String, dynamic>))
        .toList(),
    foundations: (json['foundations'] as List)
        .map((p) => CardPile.fromJson(p as Map<String, dynamic>))
        .toList(),
    stock: CardPile.fromJson(json['stock'] as Map<String, dynamic>),
    waste: CardPile.fromJson(json['waste'] as Map<String, dynamic>),
    selectedPileId: json['selectedPileId'] as int?,
    selectedCardIndex: json['selectedCardIndex'] as int?,
    moves: json['moves'] as int,
  );
}
