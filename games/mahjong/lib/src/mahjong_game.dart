import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'mahjong_state.dart';

class MahjongGame extends GameInstance {
  static const int gridSize = 6;
  List<MahjongTile> _tiles = [];
  int _removedPairs = 0;
  int _wins = 0;
  MahjongTile? _selected;
  MahjongTile? get selected => _selected;
  final int _totalPairs = 18;

  bool isTileFree(MahjongTile tile) => _isTileFree(tile);

  final _random = Random();

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late MahjongState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  List<MahjongTile> _generateTiles() {
    final pairs = List.generate(18, (i) => i);
    final tileList = <int>[];
    for (final v in pairs) {
      tileList.add(v);
      tileList.add(v);
    }
    tileList.shuffle(_random);

    final tiles = <MahjongTile>[];
    for (var i = 0; i < tileList.length; i++) {
      final row = i ~/ gridSize;
      final col = i % gridSize;
      tiles.add(
        MahjongTile(id: i, row: row, col: col, layer: 0, value: tileList[i]),
      );
    }
    return tiles;
  }

  bool _isTileFree(MahjongTile tile) {
    if (tile.removed) return false;

    final freeLeft = tile.col == 0 || !_hasTileAt(tile.row, tile.col - 1, false);
    final freeRight =
        tile.col == gridSize - 1 || !_hasTileAt(tile.row, tile.col + 1, false);

    return freeLeft || freeRight;
  }

  bool _hasTileAt(int row, int col, bool countRemoved) {
    for (final tile in _tiles) {
      if (tile.row == row && tile.col == col) {
        if (!countRemoved && tile.removed) continue;
        return true;
      }
    }
    return false;
  }

  bool _hasRemainingMoves() {
    final free = _tiles.where((t) => _isTileFree(t)).toList();
    for (var i = 0; i < free.length; i++) {
      for (var j = i + 1; j < free.length; j++) {
        if (free[i].value == free[j].value) return true;
      }
    }
    return false;
  }

  @override
  void init() {
    _tiles = _generateTiles();
    _removedPairs = 0;
    _wins = 0;
    _selected = null;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _tiles = _generateTiles();
    _removedPairs = 0;
    _selected = null;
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

  void selectTile(MahjongTile tile) {
    if (state.status != GameStatus.playing) return;
    if (tile.removed) return;
    if (!_isTileFree(tile)) return;

    if (_selected == null) {
      _selected = tile;
      _updateState(GameStatus.playing);
      return;
    }

    if (_selected!.id == tile.id) {
      _selected = null;
      _updateState(GameStatus.playing);
      return;
    }

    if (_selected!.value == tile.value) {
      _tiles[tile.id] = tile.copyWith(removed: true);
      _tiles[_selected!.id] = _selected!.copyWith(removed: true);
      _selected = null;
      _removedPairs++;

      if (_removedPairs >= _totalPairs) {
        _wins++;
        _tickElapsed();
        _updateState(GameStatus.won);
        return;
      }

      if (!_hasRemainingMoves()) {
        _tickElapsed();
        _updateState(GameStatus.lost);
        return;
      }

      _updateState(GameStatus.playing);
      return;
    }

    _selected = tile;
    _updateState(GameStatus.playing);
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore() {
    return _wins * 100 + _removedPairs * 10;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = MahjongState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      tiles: _tiles.map((t) => t.copyWith()).toList(),
      removedPairs: _removedPairs,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'mahjong',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'tiles': _tiles
            .map(
              (t) => {
                'id': t.id,
                'row': t.row,
                'col': t.col,
                'layer': t.layer,
                'value': t.value,
                'removed': t.removed,
              },
            )
            .toList(),
        'removedPairs': _removedPairs,
        'wins': _wins,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _tiles = (json['tiles'] as List)
        .map(
          (t) => MahjongTile(
            id: t['id'] as int,
            row: t['row'] as int,
            col: t['col'] as int,
            layer: t['layer'] as int,
            value: t['value'] as int,
            removed: t['removed'] as bool,
          ),
        )
        .toList();
    _removedPairs = json['removedPairs'] as int;
    _wins = json['wins'] as int;
    _selected = null;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
