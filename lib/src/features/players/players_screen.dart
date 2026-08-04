import 'package:flutter/material.dart';

import '../game_loader/game_dialog.dart';
import 'player_manager.dart';

class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key});
  @override State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final _nameController = TextEditingController();

  @override void dispose() { _nameController.dispose(); super.dispose(); }

  Future<void> _addPlayer() async {
    final name = await showGameDialog<String>(
      context: context,
      title: 'Nouveau joueur',
      content: TextField(
        controller: _nameController..clear(),
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Nom du joueur'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.of(context).pop(_nameController.text.trim()), child: const Text('Ajouter')),
      ],
    );
    if (name != null && name.isNotEmpty) {
      PlayerManager.instance.add(name);
      setState(() {});
    }
  }

  Future<void> _renamePlayer(String id, String currentName) async {
    _nameController.text = currentName;
    final newName = await showGameDialog<String>(
      context: context,
      title: 'Renommer',
      content: TextField(controller: _nameController, autofocus: true, decoration: const InputDecoration(hintText: 'Nouveau nom')),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.of(context).pop(_nameController.text.trim()), child: const Text('Renommer')),
      ],
    );
    if (newName != null && newName.isNotEmpty) {
      await PlayerManager.instance.rename(id, newName);
      setState(() {});
    }
  }

  Future<void> _deletePlayer(String id) async {
    final confirm = await showGameDialog<bool>(
      context: context,
      title: 'Supprimer le joueur',
      content: const Text('Cette action est irréversible.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error), child: const Text('Supprimer')),
      ],
    );
    if (confirm == true) {
      await PlayerManager.instance.remove(id);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final players = PlayerManager.instance.players;
    return Scaffold(
      appBar: AppBar(title: const Text('Joueurs')),
      floatingActionButton: FloatingActionButton(onPressed: _addPlayer, child: const Icon(Icons.add)),
      body: ListView.builder(
        itemCount: players.length,
        itemBuilder: (context, index) {
          final p = players[index];
          final wins = PlayerManager.instance.getPlayerTotalWins(p.id)['wins'] ?? 0;
          return ListTile(
            leading: CircleAvatar(child: Text(p.name[0].toUpperCase())),
            title: Text(p.name),
            subtitle: Text('$wins victoires'),
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'rename') {
                  _renamePlayer(p.id, p.name);
                } else {
                  _deletePlayer(p.id);
                }
              },
              itemBuilder: (_) => [const PopupMenuItem(value: 'rename', child: Text('Renommer')), const PopupMenuItem(value: 'delete', child: Text('Supprimer'))],
            ),
          );
        },
      ),
    );
  }
}
