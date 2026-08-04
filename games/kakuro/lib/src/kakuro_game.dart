import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'kakuro_generator.dart';
import 'kakuro_state.dart';

class KakuroGame extends GameInstance {
  late KakuroState _state;
  final KakuroGenerator _generator = KakuroGenerator();
  late List<List<KakuroCell>> _cells;
  final int _rows;
  final int _cols;
  int? _selectedRow;
  int? _selectedCol;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  KakuroGame({required int rows, required int cols})
    : _rows = rows,
      _cols = cols;

  @override
  KakuroState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    final puzzle = _generator.generatePuzzle(_rows, _cols);
    _cells = puzzle.cells;
  }

  @override
  void init() {
    _cells = _emptyCells();
    _state = KakuroState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      cells: _deepCopyCells(_cells),
      rows: _rows,
      cols: _cells.isNotEmpty ? _cells[0].length : _cols,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _generate();
    _cells = _deepCopyCells(_cells);
    _selectedRow = null;
    _selectedCol = null;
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

  void selectCell(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (row < 0 || row >= _cells.length) return;
    if (col < 0 || col >= _cells[row].length) return;
    final cell = _cells[row][col];
    if (cell.type != KakuroCellType.input || cell.given) return;
    _selectedRow = row;
    _selectedCol = col;
    _updateState(GameStatus.playing);
  }

  void inputNumber(int number) {
    if (_state.status != GameStatus.playing) return;
    if (_selectedRow == null || _selectedCol == null) return;
    final r = _selectedRow!;
    final c = _selectedCol!;
    if (_cells[r][c].type != KakuroCellType.input || _cells[r][c].given) return;

    final current = _cells[r][c];
    final newValue = current.value == number ? 0 : number;
    _cells[r][c] = KakuroCell(
      type: current.type,
      value: newValue,
      given: current.given,
    );

    _tickElapsed();

    if (_isWin()) {
      _selectedRow = null;
      _selectedCol = null;
      _updateState(GameStatus.won);
    } else {
      _updateState(GameStatus.playing);
    }
  }

  int? get selectedRow => _selectedRow;
  int? get selectedCol => _selectedCol;

  bool _isWin() {
    for (var r = 0; r < _cells.length; r++) {
      for (var c = 0; c < _cells[r].length; c++) {
        final cell = _cells[r][c];
        if (cell.type != KakuroCellType.input) continue;
        if (cell.value < 1 || cell.value > 9) return false;
      }
    }

    for (var r = 0; r < _cells.length; r++) {
      final rowCells = _cells[r];
      var segmentStart = -1;
      for (var c = 0; c < rowCells.length; c++) {
        if (rowCells[c].type == KakuroCellType.input) {
          if (segmentStart < 0) {
            final prevC = c - 1;
            if (prevC >= 0 && rowCells[prevC].type == KakuroCellType.clue) {
              segmentStart = c;
            }
          }
        } else {
          if (segmentStart >= 0) {
            if (!_checkRowSegment(r, segmentStart, c)) return false;
            segmentStart = -1;
          }
        }
      }
      if (segmentStart >= 0) {
        if (!_checkRowSegment(r, segmentStart, rowCells.length)) return false;
      }
    }

    for (var c = 0; c < (_cells.isNotEmpty ? _cells[0].length : 0); c++) {
      var segmentStart = -1;
      for (var r = 0; r < _cells.length; r++) {
        final cell = _cells[r][c];
        if (cell.type == KakuroCellType.input) {
          if (segmentStart < 0) {
            final prevR = r - 1;
            if (prevR >= 0 && _cells[prevR][c].type == KakuroCellType.clue) {
              segmentStart = r;
            }
          }
        } else {
          if (segmentStart >= 0) {
            if (!_checkColSegment(segmentStart, r, c)) return false;
            segmentStart = -1;
          }
        }
      }
      if (segmentStart >= 0) {
        if (!_checkColSegment(segmentStart, _cells.length, c)) return false;
      }
    }

    return true;
  }

  bool _checkRowSegment(int r, int startC, int endC) {
    final cells = _cells[r];
    final clueC = startC - 1;
    if (clueC < 0 || cells[clueC].type != KakuroCellType.clue) return false;
    final target = cells[clueC].rowSum;

    var sum = 0;
    final seen = <int>{};
    for (var c = startC; c < endC; c++) {
      final v = cells[c].value;
      if (seen.contains(v)) return false;
      seen.add(v);
      sum += v;
    }
    return sum == target;
  }

  bool _checkColSegment(int startR, int endR, int c) {
    final clueR = startR - 1;
    if (clueR < 0 || _cells[clueR][c].type != KakuroCellType.clue) return false;
    final target = _cells[clueR][c].colSum;

    var sum = 0;
    final seen = <int>{};
    for (var r = startR; r < endR; r++) {
      final v = _cells[r][c].value;
      if (seen.contains(v)) return false;
      seen.add(v);
      sum += v;
    }
    return sum == target;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _state = KakuroState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      cells: _deepCopyCells(_cells),
      rows: _rows,
      cols: _cells.isNotEmpty ? _cells[0].length : _cols,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var total = 0;
    var filled = 0;
    for (var r = 0; r < _cells.length; r++) {
      for (var c = 0; c < _cells[r].length; c++) {
        if (_cells[r][c].type == KakuroCellType.input) {
          total++;
          if (_cells[r][c].value > 0) filled++;
        }
      }
    }
    if (total == 0) return 0;
    return ((filled / total) * 1000).round();
  }

  List<List<KakuroCell>> _emptyCells() {
    return List.generate(_rows, (_) => List.filled(_cols, KakuroCell()));
  }

  List<List<KakuroCell>> _deepCopyCells(List<List<KakuroCell>> cells) {
    return cells.map((row) {
      return row.map((c) {
        return KakuroCell(
          type: c.type,
          rowSum: c.rowSum,
          colSum: c.colSum,
          value: c.value,
          given: c.given,
        );
      }).toList();
    }).toList();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'kakuro',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'rows': _rows,
        'cols': _cols,
        'cells': _cells.map((row) {
          return row.map((c) {
            return {
              'type': c.type.index,
              'rowSum': c.rowSum,
              'colSum': c.colSum,
              'value': c.value,
              'given': c.given,
            };
          }).toList();
        }).toList(),
        'selectedRow': _selectedRow,
        'selectedCol': _selectedCol,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _cells = (json['cells'] as List).map((row) {
      return (row as List).map((c) {
        final m = c as Map<String, dynamic>;
        return KakuroCell(
          type: KakuroCellType.values[m['type'] as int],
          rowSum: m['rowSum'] as int,
          colSum: m['colSum'] as int,
          value: m['value'] as int,
          given: m['given'] as bool,
        );
      }).toList();
    }).toList();
    _selectedRow = json['selectedRow'] as int?;
    _selectedCol = json['selectedCol'] as int?;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
