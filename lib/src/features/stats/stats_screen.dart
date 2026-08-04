import 'package:flutter/material.dart';
import 'package:stats_engine/stats_engine.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late final StatsEngine _engine = StatsEngine.instance;
  late List<GameStats> _stats;
  late List<Achievement> _achievements;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _stats = _engine.getAllStats();
    _achievements = _engine.getAchievements();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final grouped = _groupByGameId(_achievements);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Mes jeux', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (_stats.isEmpty)
            const Center(child: Text('Aucune statistique pour le moment.'))
          else
            ..._stats.map((s) => _buildStatCard(context, s, scheme)),

          const SizedBox(height: 24),
          Text('Succès', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (grouped.isEmpty) const Center(child: Text('Aucun succès.')),
          for (final entry in grouped.entries)
            _buildAchievementGroup(context, entry.key, entry.value, scheme),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, GameStats s, ColorScheme scheme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.gameId, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Parties jouées : ${s.gamesPlayed}'),
            Text('Victoires : ${s.gamesWon}'),
            Text('Ratio : ${(s.winRate * 100).toStringAsFixed(1)} %'),
            Text('Meilleure série : ${s.bestStreak}'),
            Text('Meilleur score : ${s.bestScore}'),
          ],
        ),
      ),
    );
  }

  Map<String, List<Achievement>> _groupByGameId(
    List<Achievement> achievements,
  ) {
    final map = <String, List<Achievement>>{};
    for (final a in achievements) {
      final parts = a.id.split('_');
      final key = parts.length > 1 && parts[0] == 'global'
          ? 'Global'
          : parts[0].replaceFirst('binary', 'binary_');
      map.putIfAbsent(key, () => []).add(a);
    }
    return map;
  }

  Widget _buildAchievementGroup(
    BuildContext context,
    String gameId,
    List<Achievement> achievements,
    ColorScheme scheme,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(gameId, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            ...achievements.map(
              (a) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  a.unlocked ? Icons.emoji_events : Icons.lock_outline,
                  color: a.unlocked ? Colors.amber : scheme.onSurfaceVariant,
                ),
                title: Text(
                  a.titleKey,
                  style: TextStyle(
                    color: a.unlocked ? null : scheme.onSurfaceVariant,
                    fontWeight: a.unlocked
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(a.descriptionKey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
