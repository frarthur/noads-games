import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';
import 'package:stats_engine/stats_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../game_loader/game_registry.dart';
import '../../l10n/app_localizations.dart';
import '../game_loader/game_dialog.dart';
import '../game_loader/game_screen.dart';
import '../game_loader/save_manager.dart';
import '../players/player_manager.dart';
import '../stats/stats_screen.dart';
import '../settings/settings_screen.dart';

enum SortMode { category, played, wins, winRate }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _balance = 0;
  SortMode _sortMode = SortMode.category;
  bool _ascending = false;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _balance = Wallet.instance.balance;
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  int _getStat(String gameId, SortMode mode) {
    final stats = StatsEngine.instance.getStats(gameId);
    switch (mode) {
      case SortMode.played: return stats.gamesPlayed;
      case SortMode.wins: return stats.gamesWon;
      case SortMode.winRate: return (stats.winRate * 100).round();
      default: return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    _balance = Wallet.instance.balance;
    final l10n = AppLocalizations.of(context);
    final games = GameRegistry.getAllGames(l10n);
    final favIds = PlayerManager.instance.favorites;
    final favorites = games.where((g) => favIds.contains(g.id)).toList();

    final sortedGames = _sortMode == SortMode.category
        ? games
        : List<GameMetadata>.from(games)
          ..sort((a, b) {
            final va = _getStat(a.id, _sortMode);
            final vb = _getStat(b.id, _sortMode);
            return _ascending ? va.compareTo(vb) : vb.compareTo(va);
          });

    final groupedGames = <GameCategory, List<GameMetadata>>{};
    for (final game in sortedGames) {
      groupedGames.putIfAbsent(game.category, () => []).add(game);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Chip(avatar: const Icon(Icons.monetization_on, size: 18), label: Text('$_balance'))),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Trier',
            onSelected: (v) {
              setState(() {
                switch (v) {
                  case 'cat': _sortMode = SortMode.category; break;
                  case 'played': _sortMode = SortMode.played; break;
                  case 'wins': _sortMode = SortMode.wins; break;
                  case 'rate': _sortMode = SortMode.winRate; break;
                  case 'asc': _ascending = !_ascending; break;
                }
              });
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'cat', child: Text('Par catégorie ${_sortMode == SortMode.category ? '✓' : ''}')),
              PopupMenuItem(value: 'played', child: Text('Parties jouées ${_sortMode == SortMode.played ? '✓' : ''}')),
              PopupMenuItem(value: 'wins', child: Text('Victoires ${_sortMode == SortMode.wins ? '✓' : ''}')),
              PopupMenuItem(value: 'rate', child: Text('Ratio victoire ${_sortMode == SortMode.winRate ? '✓' : ''}')),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'asc', child: Text(_ascending ? '↓ Croissant' : '↑ Décroissant')),
            ],
          ),
          IconButton(icon: const Icon(Icons.bar_chart), tooltip: 'Statistiques', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StatsScreen()))),
          IconButton(icon: const Icon(Icons.settings), tooltip: 'Paramètres', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ListView(
          children: [
            if (favorites.isNotEmpty) _buildCategoryRow(context, 'Favoris', favorites, Icons.star, Colors.amber),
            if (_sortMode == SortMode.category)
              ...groupedGames.entries.map((entry) => _buildCategoryRow(context, gameCategoryLabel(entry.key), entry.value, gameCategoryIcon(entry.key), gameCategoryColor(entry.key, context))),
            if (_sortMode != SortMode.category)
              _buildFlatList(context, sortedGames),
          ],
        ),
      ),
    );
  }

  Widget _buildFlatList(BuildContext context, List<GameMetadata> games) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.75, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          final stats = StatsEngine.instance.getStats(game.id);
          return GestureDetector(
            onTap: () => onGameTap(context, game),
            onLongPress: () { PlayerManager.instance.toggleFavorite(game.id); setState(() {}); },
            child: Card(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(gameCategoryIcon(game.category), size: 32, color: gameCategoryColor(game.category, context)),
                const SizedBox(height: 4),
                Text(game.nameKey, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text('${stats.gamesWon}V / ${stats.gamesPlayed}J', style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context, String label, List<GameMetadata> items, IconData icon, Color iconColor) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Row(children: [
        Icon(icon, size: 24, color: iconColor), const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      ])),
      SizedBox(height: 160, child: ListView.builder(
        scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final game = items[index];
          return Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: SizedBox(width: 140, child: GameCard(
            metadata: game, showCategory: false,
            onTap: () => onGameTap(context, game),
            onLongPress: () { PlayerManager.instance.toggleFavorite(game.id); setState(() {}); },
          )));
        },
      )),
    ]);
  }

  void onGameTap(BuildContext context, GameMetadata game) {
    final savedDiff = SaveManager.instance.getSaveDifficulty(game.id);
    if (savedDiff != null) {
      if (game.category == GameCategory.casino) {
        final diff = GameDifficulty.values.firstWhere((d) => d.name == savedDiff);
        Navigator.of(context).push(MaterialPageRoute(
          builder: (ctx) => GameScreen(gameId: game.id, difficulty: diff, playerId: null, resume: true),
        ));
        return;
      }
      showGameDialog<bool>(
        context: context,
        title: 'Partie sauvegardée',
        content: const Text('Une partie est en cours. Voulez-vous la reprendre ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Nouvelle')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Reprendre')),
        ],
      ).then((resume) {
        if (!context.mounted) return;
        if (resume == true) {
          final diff = GameDifficulty.values.firstWhere((d) => d.name == savedDiff);
          Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => GameScreen(gameId: game.id, difficulty: diff, playerId: PlayerManager.instance.players.isNotEmpty ? PlayerManager.instance.players.first.id : null, resume: true),
          ));
        } else {
          SaveManager.instance.deleteAnySave(game.id);
          _showDifficultyOrLaunch(context, game);
        }
      });
      return;
    }
    _showDifficultyOrLaunch(context, game);
  }

  void _showDifficultyOrLaunch(BuildContext context, GameMetadata game) {
    if (game.difficulties.length == 1) {
      startGame(context, game.id, game.difficulties.first);
    } else {
      showDialog<GameDifficulty>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => GameDifficultyDialog(
          difficulties: game.difficulties,
          labels: game.modeLabels,
          onSelected: (d) => startGame(context, game.id, d),
        ),
      );
    }
  }

  void startGame(BuildContext context, String gameId, GameDifficulty difficulty) {
    final players = PlayerManager.instance.players;
    if (players.isEmpty) {
      _launchGame(context, gameId, difficulty, null);
      return;
    }
    showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => SimpleDialog(
        title: Row(children: [
          IconButton(icon: const Icon(Icons.close), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => Navigator.of(ctx).pop()),
          const SizedBox(width: 8),
          const Text('Qui joue ?'),
        ]),
        children: players.map((p) => SimpleDialogOption(
          onPressed: () => Navigator.of(ctx).pop(p.id),
          child: Row(children: [
            CircleAvatar(radius: 14, child: Text(p.name[0].toUpperCase())),
            const SizedBox(width: 12),
            Text(p.name),
          ]),
        )).toList(),
      ),
    ).then((playerId) {
      if (!context.mounted) return;
      _launchGame(context, gameId, difficulty, playerId);
    });
  }

  void _launchGame(BuildContext context, String gameId, GameDifficulty difficulty, String? playerId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => GameScreen(gameId: gameId, difficulty: difficulty, playerId: playerId),
      ),
    );
  }
}
