# NoAds Games

An offline game library — no ads, no account, no data collection.

## Philosophy

- ✅ No advertisements
- ✅ No internet connection required
- ✅ No account needed
- ✅ No data collection
- ✅ No microtransactions
- ✅ 100% local saves
- ✅ All games instantly accessible
- ✅ Lightweight and fast

## Games (39)

### Arcade
Snake, Tetris (Normal + Super), 2048

### Puzzle
Sudoku, Binary Puzzle, Minesweeper, Numberlink, Hitori, Futoshiki, Skyscrapers, Nonogram, Hidato, Fillomino, Hashi (Bridges), Slitherlink, Kakuro

### Dice
Yams, 421, 12-30 (solo / 2-player / real dice modes)

### Memory
Memory

### Board
Peg Solitaire, Mahjong Solitaire, Mancala, Dominoes

### Cards
Solitaire (4 modes), FreeCell, Pyramid Solitaire, Golf Solitaire

### Casino
Blackjack, Roulette, Slot Machine, Pinguin, Bomber

### AI / Bot
Tic Tac Toe, Connect 4, Battleship, Othello, Checkers, Chess

## Features

- 💰 **Wallet** — earn coins by playing, spend in casino games
- 🏆 **Achievements** — 6 trophies per game + global achievements
- 💾 **Auto-save** — every action saved, resume any game anytime
- 👤 **Players** — multiple player profiles with per-player stats
- ⭐ **Favorites** — long-press any game to pin it to the top
- 🔔 **Sounds** — procedural sound effects + haptic feedback
- 🎬 **Animations** — tile pop-ins, card deals, line clears
- 🌓 **Dark mode** — system, light, dark
- 🌍 **5 languages** — English, French, Spanish, German, Italian
- 📖 **Rules** — built-in rules for every game
- 📊 **Stats** — games played, win rate, streaks per player
- 🔀 **Sorting** — by category, games played, wins, win rate

## Architecture

Flutter monorepo with Melos.

```
noads_games/
├── lib/                    # Main app
├── packages/
│   ├── game_engine/        # Game engine core (interfaces)
│   ├── game_ui/            # Shared UI components
│   ├── sound_engine/       # Procedural audio engine
│   ├── stats_engine/       # Statistics & achievements
│   ├── storage_engine/     # Local save/load engine
│   └── wallet_engine/      # Currency & rewards
└── games/
    ├── snake/              ├── futoshiki/       ├── checkers/
    ├── tetris/             ├── skyscrapers/     ├── chess/
    ├── twenty_forty_eight/ ├── nonogram/        ├── dominoes/
    ├── sudoku/             ├── hidato/          ├── mancala/
    ├── binary_puzzle/      ├── fillomino/       ├── mahjong/
    ├── minesweeper/        ├── hashi/           ├── memory/
    ├── numberlink/         ├── slitherlink/     ├── solitaire/
    ├── hitori/             ├── kakuro/          ├── freecell/
    ├── peg_solitaire/      ├── yams/            ├── pyramid_solitaire/
    ├── tictactoe/          ├── four_two_one/    ├── golf_solitaire/
    ├── connect4/           ├── twelve_thirty/   ├── blackjack/
    ├── battleship/         ├── roulette/        ├── slot_machine/
    ├── othello/            ├── pinguin/         └── bomber/
```

Each game is an independent package implementing the `GamePlugin` interface.

## Development

```bash
# Install dependencies
flutter pub get

# Run analysis
dart analyze lib/

# Format code
dart format .

# Run tests
flutter test

# Generate localizations
flutter gen-l10n

# Build APK
flutter build apk --release
```

## License

MIT — See [LICENSE](LICENSE)
