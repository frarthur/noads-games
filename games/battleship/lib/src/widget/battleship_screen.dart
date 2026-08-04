import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../battleship_game.dart';
import '../battleship_state.dart';

class BattleshipScreen extends StatefulWidget {
  final BattleshipGame game;

  const BattleshipScreen({super.key, required this.game});

  @override
  State<BattleshipScreen> createState() => _BattleshipScreenState();
}

class _BattleshipScreenState extends State<BattleshipScreen> {
  StreamSubscription<GameState>? _subscription;
  late BattleshipState _currentState;
  bool _showPause = false;
  (int, int)? _hoverCell;

  @override
  void initState() {
    super.initState();
    _currentState = BattleshipState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      playerBoard: [],
      enemyBoard: [],
      playerHits: [],
      enemyHits: [],
      phase: BattleshipPhase.placement,
      boardSize: widget.game.boardSize,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as BattleshipState;
          _showPause = false;
          _hoverCell = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = _currentState.boardSize;
    final isPlacement = _currentState.phase == BattleshipPhase.placement;

    return GameScreenWrapper(
      title: 'Bataille Navale',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              if (isPlacement) ...[
                _buildShipList(cs),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Placez vos navires', style: TextStyle(color: cs.primary)),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.rotate_90_degrees_ccw),
                        onPressed: () => widget.game.toggleShipOrientation(),
                      ),
                      Text(
                        _currentState.placingHorizontal ? 'Horizontal' : 'Vertical',
                        style: TextStyle(color: cs.onSurface),
                      ),
                    ],
                  ),
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Au combat !',
                    style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildGrid('Vos navires', true, size, cs, isPlacement),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildGrid('Ennemi', false, size, cs, false),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_showPause)
            GamePauseOverlay(
              onResume: () {
                widget.game.resume();
                setState(() => _showPause = false);
              },
              onRestart: () {
                widget.game.start();
                setState(() => _showPause = false);
              },
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
          if (_currentState.status == GameStatus.won ||
              _currentState.status == GameStatus.lost)
            GameOverOverlay(
              won: _currentState.status == GameStatus.won,
              score: _currentState.score,
              onRestart: () => widget.game.start(),
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildShipList(ColorScheme cs) {
    final ships = _getShipsForBoardSize(_currentState.boardSize);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Wrap(
        spacing: 8,
        alignment: WrapAlignment.center,
        children: List.generate(ships.length, (i) {
          final placed = i < _currentState.placingIndex;
          final current = i == _currentState.placingIndex;
          return Chip(
            avatar: Icon(
              placed
                  ? Icons.check_circle
                  : current
                  ? Icons.add_circle
                  : Icons.circle_outlined,
              size: 20,
              color: placed
                  ? Colors.green
                  : current
                  ? cs.primary
                  : cs.onSurface.withAlpha(100),
            ),
            label: Text(
              '${ships[i]}',
              style: TextStyle(
                fontWeight: current ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            backgroundColor: current ? cs.primaryContainer : null,
          );
        }),
      ),
    );
  }

  List<int> _getShipsForBoardSize(int boardSize) {
    if (boardSize == 7) return const [3, 2, 2];
    return const [5, 4, 3, 3, 2];
  }

  Widget _buildGrid(
    String label,
    bool player,
    int size,
    ColorScheme cs,
    bool placement,
  ) {
    final ships = _getShipsForBoardSize(size);
    final currentShipSize = _currentState.placingIndex < ships.length
        ? ships[_currentState.placingIndex]
        : -1;

    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.bold, color: cs.onSurface),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellSize = (constraints.maxWidth - size) / size;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(size, (r) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(size, (c) {
                      final preview = placement &&
                          player &&
                          currentShipSize > 0 &&
                          _previewShipAt(r, c, currentShipSize,
                              _currentState.placingHorizontal, size);

                      return GestureDetector(
                        onTap: () {
                          if (placement && player) {
                            widget.game.placeShip(r, c);
                          } else if (!placement &&
                              !player &&
                              _currentState.phase == BattleshipPhase.battle) {
                            widget.game.fireAtEnemy(r, c);
                          }
                        },
                        onTapDown: (_) {
                          if (placement && player) setState(() => _hoverCell = (r, c));
                        },
                        child: _buildCell(
                          r,
                          c,
                          player,
                          cellSize,
                          cs,
                          placement,
                          preview: preview,
                        ),
                      );
                    }),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  bool _previewShipAt(int r, int c, int size, bool horizontal, int boardSize) {
    if (_hoverCell == null) return false;
    for (var i = 0; i < size; i++) {
      final pr = horizontal ? _hoverCell!.$1 : _hoverCell!.$1 + i;
      final pc = horizontal ? _hoverCell!.$2 + i : _hoverCell!.$2;
      if (pr >= boardSize || pc >= boardSize) return false;
      if (r == pr && c == pc) return true;
    }
    return false;
  }

  Widget _buildCell(
    int r,
    int c,
    bool isPlayerBoard,
    double cellSize,
    ColorScheme cs,
    bool placement, {
    bool preview = false,
  }) {
    final board = isPlayerBoard
        ? _currentState.playerBoard
        : _currentState.enemyBoard;
    final hits = isPlayerBoard
        ? _currentState.playerHits
        : _currentState.enemyHits;

    if (board.isEmpty) {
      return _cellContainer(cellSize, cs.surfaceContainerHighest, cs);
    }

    final hasShip = board[r][c] == 1;
    final isHit = hits.isNotEmpty && hits[r][c];

    Color bg;
    Widget? icon;

    if (preview) {
      bg = Colors.blue.shade100;
    } else if (!isPlayerBoard && isHit) {
      bg = hasShip ? Colors.red.shade300 : Colors.blue.shade200;
      icon = Icon(
        hasShip ? Icons.close : Icons.circle_outlined,
        size: cellSize * 0.5,
        color: hasShip ? Colors.red : Colors.blue,
      );
    } else if (isPlayerBoard && hasShip) {
      if (isHit) {
        bg = Colors.red.shade200;
        icon = Icon(Icons.close, size: cellSize * 0.5, color: Colors.red);
      } else {
        if (_currentState.phase == BattleshipPhase.gameover ||
            _currentState.phase == BattleshipPhase.battle) {
          bg = Colors.grey.shade300;
        } else {
          bg = Colors.blue.shade200;
        }
      }
    } else if (isPlayerBoard && isHit && !hasShip) {
      bg = Colors.blue.shade100;
      icon = Icon(
        Icons.circle_outlined,
        size: cellSize * 0.5,
        color: Colors.blue,
      );
    } else {
      bg = cs.surfaceContainerHighest;
    }

    return _cellContainer(cellSize, bg, cs, child: icon);
  }

  Widget _cellContainer(
    double size,
    Color bg,
    ColorScheme cs, {
    Widget? child,
  }) {
    return Container(
      width: size,
      height: size,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: cs.outlineVariant, width: 0.5),
      ),
      child: Center(child: child),
    );
  }
}
