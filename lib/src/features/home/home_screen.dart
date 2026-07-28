import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../game_loader/game_registry.dart';
import '../../l10n/app_localizations.dart';
import '../game_loader/game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final games = GameRegistry.getAllGames(l10n);

    final groupedGames = <GameCategory, List<GameMetadata>>{};
    for (final game in games) {
      groupedGames.putIfAbsent(game.category, () => []).add(game);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
      ),
      body: ListView(
        children: groupedGames.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Icon(
                      gameCategoryIcon(entry.key),
                      size: 24,
                      color: gameCategoryColor(entry.key, context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      gameCategoryLabel(entry.key),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: entry.value.length,
                  itemBuilder: (context, index) {
                    final game = entry.value[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: SizedBox(
                        width: 140,
                        child: GameCard(
                          metadata: game,
                          showCategory: false,
                          onTap: () => _onGameTap(context, game),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _onGameTap(BuildContext context, GameMetadata game) {
    if (game.difficulties.length == 1) {
      _startGame(context, game.id, game.difficulties.first);
    } else {
      showDialog<GameDifficulty>(
        context: context,
        builder: (ctx) => GameDifficultyDialog(
          difficulties: game.difficulties,
          onSelected: (d) => _startGame(context, game.id, d),
        ),
      );
    }
  }

  void _startGame(BuildContext context, String gameId, GameDifficulty difficulty) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => GameScreen(
          gameId: gameId,
          difficulty: difficulty,
        ),
      ),
    );
  }
}
