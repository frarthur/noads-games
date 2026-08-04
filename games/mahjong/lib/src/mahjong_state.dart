import 'package:game_engine/game_engine.dart';

class MahjongState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<MahjongTile> tiles;
  final int removedPairs;

  MahjongState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.tiles,
    required this.removedPairs,
  });

  MahjongState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<MahjongTile>? tiles,
    int? removedPairs,
  }) {
    return MahjongState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      tiles: tiles ?? this.tiles,
      removedPairs: removedPairs ?? this.removedPairs,
    );
  }
}

class MahjongTile {
  final int id;
  final int row;
  final int col;
  final int layer;
  final int value;
  final bool removed;

  const MahjongTile({
    required this.id,
    required this.row,
    required this.col,
    required this.layer,
    required this.value,
    this.removed = false,
  });

  MahjongTile copyWith({
    int? id,
    int? row,
    int? col,
    int? layer,
    int? value,
    bool? removed,
  }) {
    return MahjongTile(
      id: id ?? this.id,
      row: row ?? this.row,
      col: col ?? this.col,
      layer: layer ?? this.layer,
      value: value ?? this.value,
      removed: removed ?? this.removed,
    );
  }
}
