# Contributing to NoAds Games

Merci de votre interet pour contribuer a NoAds Games !

## Philosophie

- Aucune publicite
- Aucune connexion Internet requise
- Aucun compte
- Aucune collecte de donnees
- Sauvegarde 100 % locale
- Tous les jeux accessibles immediatement

## Architecture

Le projet utilise un monorepo gere avec Melos :

```
noads_games/
├── packages/          # Packages partages
│   ├── game_engine/   # Interfaces du moteur de jeu
│   ├── storage_engine/ # Sauvegarde locale
│   ├── stats_engine/  # Statistiques et succes
│   └── game_ui/       # Composants UI partages
├── games/             # Chaque jeu est un package independant
│   ├── snake/
│   ├── tetris/
│   └── ...
└── lib/               # Application principale
```

## Ajouter un nouveau jeu

1. Creer un dossier dans `games/` avec le nom du jeu
2. Implementer `GamePlugin` et `GameInstance` depuis `game_engine`
3. Enregistrer le plugin dans `lib/src/features/game_loader/game_registry.dart`
4. Ajouter les traductions dans `assets/l10n/`
5. Ecrire les tests unitaires

### Exemple minimal

```dart
class MonJeuPlugin extends GamePlugin<MonJeu> {
  @override
  GameMetadata get metadata => const GameMetadata(
    id: 'mon_jeu',
    nameKey: 'Mon Jeu',
    descriptionKey: 'Description du jeu',
    category: GameCategory.arcade,
    difficulties: [GameDifficulty.easy],
  );

  @override
  MonJeu createGame(GameDifficulty difficulty) => MonJeu();
}

class MonJeu extends GameInstance {
  // Implements GameInstance
}
```

## Conventions de code

- `dart analyze` doit passer sans erreur
- `dart format` doit etre applique
- Tests unitaires obligatoires pour la logique metier
- Documentation des classes publiques

## Commit messages

Format : `<type>(<scope>): <subject>`

Types : feat, fix, refactor, style, test, docs, chore, perf, ci, revert

## Pull Request

1. Forker le projet
2. Creer une branche
3. Faire vos modifications
4. Verifier que les tests passent
5. Soumettre une Pull Request
