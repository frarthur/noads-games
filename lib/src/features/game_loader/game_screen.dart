import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:stats_engine/stats_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';
import 'package:sound_engine/sound_engine.dart';

import 'game_registry.dart';
import 'game_dialog.dart';
import 'save_manager.dart';
import '../players/player_manager.dart';
class GameScreen extends StatefulWidget {
  final String gameId;
  final GameDifficulty difficulty;
  final String? playerId;
  final bool resume;

  const GameScreen({super.key, required this.gameId, required this.difficulty, this.playerId, this.resume = false});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late GameInstance _game;
  late String? _rules;
  StreamSubscription<GameState>? _statsSubscription;
  bool _hasRecorded = false;
  Timer? _saveDebounce;
  late final AnimationController _achievementController;
  late final Animation<Offset> _achievementSlide;
  List<Achievement> _newAchievements = [];
  Timer? _achievementDismissTimer;

  @override
  void initState() {
    super.initState();
    final plugin = GameRegistry.createPlugin(widget.gameId);
    _rules = plugin.metadata.rules;
    _game = plugin.createGame(widget.difficulty);
    _statsSubscription = _game.stateStream.listen(_onStateChanged);
    _achievementController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _achievementSlide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(CurvedAnimation(parent: _achievementController, curve: Curves.easeOut));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.resume) {
        _loadAndResume();
      } else {
        _game.start();
      }
    });
  }

  Future<void> _loadAndResume() async {
    final diffName = widget.difficulty.name;
    final saved = SaveManager.instance.load(widget.gameId, diffName);
    if (saved != null) {
      await _game.load(SaveData.fromJson(saved));
      _game.resume();
    } else {
      _game.start();
    }
  }

  void _onStateChanged(GameState state) {
    if (_hasRecorded) return;
    final won = state.status == GameStatus.won;
    final lost = state.status == GameStatus.lost;
    if (won || lost) {
      _hasRecorded = true;
      _handleGameOver(state, won);
      SaveManager.instance.delete(widget.gameId, widget.difficulty.name);
      return;
    }
    _doSave();
  }

  void _doSave() {
    try {
      _game.save().then((save) =>
        SaveManager.instance.save(widget.gameId, widget.difficulty.name, save.toJson()),
      );
    } catch (_) {}
  }

  void _handleGameOver(GameState state, bool won) {
    if (won) {
      SoundManager.instance.winSound();
    } else {
      SoundManager.instance.loseSound();
    }
    final result = GameResult(
      gameId: widget.gameId,
      difficulty: GameDifficultyEnum.values.byName(widget.difficulty.name),
      won: won,
      score: state.score,
      playTime: state.elapsedTime,
    );
    StatsEngine.instance.recordGamePlayed(result);
    StatsEngine.instance.checkAndUnlockAchievements(widget.gameId).then((unlocked) {
      if (!mounted) return;
      final coins = Rewards.forGame(widget.gameId, won, difficulty: widget.difficulty.name,
      info: GameRewardInfo(score: state.score),
    );
      Wallet.instance.earn(coins);
      if (widget.playerId != null) {
        if (won) {
          PlayerManager.instance.recordWin(widget.playerId!, widget.gameId);
        } else {
          PlayerManager.instance.recordLoss(widget.playerId!, widget.gameId);
        }
      }
      SaveManager.instance.delete(widget.gameId, widget.difficulty.name);
      if (unlocked.isNotEmpty) {
        setState(() {
          _newAchievements = unlocked;
          _achievementController.forward();
          _achievementDismissTimer?.cancel();
          _achievementDismissTimer = Timer(const Duration(seconds: 3), () {
            if (mounted) {
              _achievementController.reverse();
            }
          });
        });
      }
    });
  }

  void _showRules() {
    if (_rules == null) return;
    _game.pause();
    showGameDialog(
      context: context,
      title: 'Règles du jeu',
      content: SingleChildScrollView(child: Text(_rules!, style: const TextStyle(height: 1.5))),
      actions: [TextButton(onPressed: () { Navigator.of(context).pop(); _game.resume(); }, child: const Text('Fermer'))],
    );
  }

  @override
  void dispose() {
    _statsSubscription?.cancel();
    _game.dispose();
    _achievementController.dispose();
    _achievementDismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GameRegistry.createGameScreen(context, _game, widget.gameId),
        if (_rules != null)
          Positioned(bottom: 8, right: 8, child: FloatingActionButton.small(heroTag: 'rules', tooltip: 'Règles', onPressed: _showRules, child: const Icon(Icons.menu_book))),
        if (_newAchievements.isNotEmpty)
          Positioned(
            top: 0, left: 0, right: 0,
            child: SlideTransition(
              position: _achievementSlide,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(children: [
                        const Icon(Icons.emoji_events, color: Colors.amber),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Succès débloqué !', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          ..._newAchievements.map((a) => Text(a.titleKey, style: const TextStyle(fontSize: 13))),
                        ])),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
