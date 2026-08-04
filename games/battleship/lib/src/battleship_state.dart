import 'package:game_engine/game_engine.dart';

enum BattleshipPhase { placement, battle, gameover }

class BattleshipState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> playerBoard;
  final List<List<int>> enemyBoard;
  final List<List<bool>> playerHits;
  final List<List<bool>> enemyHits;
  final BattleshipPhase phase;
  final int boardSize;

  final int placingIndex;
  final bool placingHorizontal;

  BattleshipState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.playerBoard,
    required this.enemyBoard,
    required this.playerHits,
    required this.enemyHits,
    required this.phase,
    required this.boardSize,
    this.placingIndex = 0,
    this.placingHorizontal = true,
  });

  BattleshipState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? playerBoard,
    List<List<int>>? enemyBoard,
    List<List<bool>>? playerHits,
    List<List<bool>>? enemyHits,
    BattleshipPhase? phase,
    int? boardSize,
  }) {
    return BattleshipState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      playerBoard: playerBoard ?? this.playerBoard,
      enemyBoard: enemyBoard ?? this.enemyBoard,
      playerHits: playerHits ?? this.playerHits,
      enemyHits: enemyHits ?? this.enemyHits,
      phase: phase ?? this.phase,
      boardSize: boardSize ?? this.boardSize,
    );
  }

  bool isShipSunkAt(
    int row,
    int col,
    List<List<int>> board,
    List<List<bool>> hits,
  ) {
    if (board[row][col] != 1) return false;
    final visited = List.generate(
      boardSize,
      (_) => List.filled(boardSize, false),
    );
    final queue = <(int, int)>[(row, col)];
    visited[row][col] = true;
    var allHit = true;
    const directions = [(0, 1), (0, -1), (1, 0), (-1, 0)];
    while (queue.isNotEmpty) {
      final cur = queue.removeAt(0);
      if (!hits[cur.$1][cur.$2]) allHit = false;
      for (final d in directions) {
        final nr = cur.$1 + d.$1;
        final nc = cur.$2 + d.$2;
        if (nr >= 0 &&
            nr < boardSize &&
            nc >= 0 &&
            nc < boardSize &&
            !visited[nr][nc] &&
            board[nr][nc] == 1) {
          visited[nr][nc] = true;
          queue.add((nr, nc));
        }
      }
    }
    return allHit;
  }
}
