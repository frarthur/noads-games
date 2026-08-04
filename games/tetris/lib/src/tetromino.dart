import 'dart:ui';

enum TetrominoType { I, O, T, S, Z, J, L }

class Tetromino {
  final TetrominoType type;
  final List<List<int>> shape;
  final Color color;

  const Tetromino._({
    required this.type,
    required this.shape,
    required this.color,
  });

  static const List<Tetromino> all = [
    Tetromino._(
      type: TetrominoType.I,
      shape: [
        [0, 0, 0, 0],
        [1, 1, 1, 1],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ],
      color: Color(0xFF00FFFF),
    ),
    Tetromino._(
      type: TetrominoType.O,
      shape: [
        [1, 1],
        [1, 1],
      ],
      color: Color(0xFFFFFF00),
    ),
    Tetromino._(
      type: TetrominoType.T,
      shape: [
        [0, 1, 0],
        [1, 1, 1],
        [0, 0, 0],
      ],
      color: Color(0xFFA000F0),
    ),
    Tetromino._(
      type: TetrominoType.S,
      shape: [
        [0, 1, 1],
        [1, 1, 0],
        [0, 0, 0],
      ],
      color: Color(0xFF00FF00),
    ),
    Tetromino._(
      type: TetrominoType.Z,
      shape: [
        [1, 1, 0],
        [0, 1, 1],
        [0, 0, 0],
      ],
      color: Color(0xFFFF0000),
    ),
    Tetromino._(
      type: TetrominoType.J,
      shape: [
        [1, 0, 0],
        [1, 1, 1],
        [0, 0, 0],
      ],
      color: Color(0xFF0000FF),
    ),
    Tetromino._(
      type: TetrominoType.L,
      shape: [
        [0, 0, 1],
        [1, 1, 1],
        [0, 0, 0],
      ],
      color: Color(0xFFFF8800),
    ),
  ];

  List<List<int>> rotate() {
    final n = shape.length;
    final rotated = List.generate(n, (_) => List.filled(n, 0));
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        rotated[j][n - 1 - i] = shape[i][j];
      }
    }
    return rotated;
  }

  Tetromino rotated() {
    return Tetromino._(type: type, shape: rotate(), color: color);
  }

  factory Tetromino.fromShape(List<List<int>> shape, Color color) {
    final matched = all.cast<Tetromino?>().firstWhere(
      (t) => _shapeEqual(t!.shape, shape),
      orElse: () => null,
    );
    return Tetromino._(
      type: matched?.type ?? TetrominoType.I,
      shape: shape,
      color: color,
    );
  }

  static bool _shapeEqual(List<List<int>> a, List<List<int>> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      for (var j = 0; j < a[i].length; j++) {
        if (a[i][j] != b[i][j]) return false;
      }
    }
    return true;
  }
}
