# NoAds Games

Une bibliotheque de jeux entierement hors ligne, sans publicite, sans compte et sans collecte de donnees.

## Philosophie

- Aucune publicite
- Aucune connexion Internet requise
- Aucun compte
- Aucune collecte de donnees
- Aucune microtransaction
- Sauvegarde 100 % locale
- Tous les jeux accessibles immediatement
- Application legere et rapide

## Jeux disponibles (Phase 1)

### Arcade
- Snake
- Tetris
- 2048

### Reflexion
- Sudoku

### Memoire
- Memory

## Architecture

Monorepo Flutter avec Melos.

```
noads_games/
├── lib/                    # Application principale
├── packages/
│   ├── game_engine/        # Moteur de jeu (interfaces)
│   ├── storage_engine/     # Sauvegarde locale
│   ├── stats_engine/       # Statistiques et succes
│   └── game_ui/            # Composants UI partages
└── games/
    ├── snake/
    ├── tetris/
    ├── twenty_forty_eight/
    ├── sudoku/
    └── memory/
```

Chaque jeu est un package independant implementant l'interface `GamePlugin`. Ajouter un nouveau jeu se fait en 3 etapes :

1. Implementer `GamePlugin` et `GameInstance`
2. Enregistrer dans `GameRegistry`
3. Ajouter les traductions

## Internationalisation

Langues supportees : Francais, English, Espanol, Deutsch, Italiano

## CI/CD

- GitHub Actions : analyse, tests, format
- Build APK automatique
- Release automatique sur les tags

## Licence

MIT - Voir [LICENSE](LICENSE)

## Developpement

```bash
# Installer les dependances
flutter pub get

# Analyser le code
dart analyze lib/

# Formater le code
dart format .

# Lancer les tests
flutter test

# Generer les localisations
flutter gen-l10n
```
