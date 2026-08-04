class GameRewardInfo {
  final int score;
  const GameRewardInfo({this.score = 0});
}

/// Récompenses en pièces pour chaque jeu.
///
/// Gains dynamiques :
///   snake → nombre de pommes mangées (score)
///   tetris → score / 100 (approx 1 pièce par ligne)
///   2048 → score / 2048 * 100 pièces
class Rewards {
  static int forGame(String gameId, bool won, {String difficulty = 'easy', GameRewardInfo? info}) {
    if (!won) return 0;

    if (info != null) {
      final s = info.score;
      switch (gameId) {
        case 'snake': return s.clamp(0, 1000);
        case 'tetris': return (s / 100).round().clamp(1, 1000);
        case '2048': return (s / 2048 * 100).round().clamp(1, 1000);
      }
    }

    final game = _rewards[gameId] ?? _rewards['default']!;
    final diff = game[difficulty] ?? game['any'] ?? {'win': 5};
    return diff['win'] ?? 5;
  }

  static const _rewards = <String, Map<String, Map<String, int>>>{
    'default': {
      'any': {'win': 5},
    },

    // ──────────────── ARCADE ────────────────
    // Gain de piece en fonction de la longueur du serpent, 1 pomme = 1 piece
    'snake': {
      'any': {'win': 0},
    },
    // Gain de piece en fonction du nombre de ligne brisé, 1 ligne = 1 piece
    'tetris': {
      'easy': {'win': 0},   // Normal
      'medium': {'win': 0}, // Super Tetris
    },
    // Gain de piece en fonction du score, 2048 = 100 piece, donc 1 pts donne   0.05 piece
    '2048': {
      'any': {'win': 0},
    },

    // ──────────────── RÉFLEXION ────────────────
    'sudoku': {
      'easy': {'win': 5},
      'medium': {'win': 10},
      'hard': {'win': 15},
      'expert': {'win': 20},
    },
    'binary_puzzle': {
      'easy': {'win': 5},
      'medium': {'win': 10},
      'hard': {'win': 15},
      'expert': {'win': 20},
    },
    'minesweeper': {
      'easy': {'win': 8},
      'medium': {'win': 12},
      'hard': {'win': 18},
      'expert': {'win': 25},
    },
    'hitori': {
      'any': {'win': 5},
    },
    'futoshiki': {
      'any': {'win': 6},
    },
    'numberlink': {
      'any': {'win': 5},
    },
    'skyscrapers': {
      'any': {'win': 6},
    },
    'nonogram': {
      'easy': {'win': 8},
      'medium': {'win': 15},
      'hard': {'win': 22},
      'expert': {'win': 30},
    },
    'hidato': {
      'any': {'win': 5},
    },
    'fillomino': {
      'any': {'win': 5},
    },
    'hashi': {
      'any': {'win': 6},
    },
    'slitherlink': {
      'any': {'win': 7},
    },
    'kakuro': {
      'any': {'win': 6},
    },

    // ──────────────── PLATEAU ────────────────
    'tictactoe': {
      'any': {'win': 1},
    },
    'connect4': {
      'any': {'win': 3},
    },
    'peg_solitaire': {
      'easy': {'win': 5},
      'medium': {'win': 8},
      'hard': {'win': 12},
    },
    'battleship': {
      'any': {'win': 10},
    },
    'othello': {
      'any': {'win': 5},
    },
    'checkers': {
      'any': {'win': 1},
    },
    'dominoes': {
      'any': {'win': 4},
    },
    'mancala': {
      'any': {'win': 4},
    },
    'mahjong': {
      'any': {'win': 10},
    },
    'chess': {
      'any': {'win': 10},
    },

    // ──────────────── MÉMOIRE ────────────────
    'memory': {
      'any': {'win': 3},
    },

    // ──────────────── CARTES ────────────────
    'solitaire': {
      'any': {'win': 8},
    },
    'freecell': {
      'any': {'win': 10},
    },
    'pyramid_solitaire': {
      'any': {'win': 6},
    },
    'golf_solitaire': {
      'any': {'win': 5},
    },

    // ──────────────── DÉS ────────────────
    'yams': {
      'any': {'win': 5},
    },
    '421': {
      'any': {'win': 4},
    },
    'twelve_thirty': {
      'any': {'win': 6},
    },

    // ──────────────── CASINO (pas de récompense, l'argent est dans le wallet) ────────────────
    'blackjack': {
      'any': {'win': 0},
    },
    'roulette': {
      'any': {'win': 0},
    },
    'slot_machine': {
      'any': {'win': 0},
    },
    'pinguin': {
      'any': {'win': 0},
    },
    'bomber': {
      'any': {'win': 0},
    },
  };
}
