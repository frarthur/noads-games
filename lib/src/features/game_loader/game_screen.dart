import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';

import 'game_registry.dart';

class GameScreen extends StatefulWidget {
  final String gameId;
  final GameDifficulty difficulty;

  const GameScreen({
    super.key,
    required this.gameId,
    required this.difficulty,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameInstance _game;

  @override
  void initState() {
    super.initState();
    final plugin = GameRegistry.createPlugin(widget.gameId);
    _game = plugin.createGame(widget.difficulty);
  }

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameRegistry.createGameScreen(context, _game, widget.gameId);
  }
}
