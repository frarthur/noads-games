import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_2048/game_2048.dart';
import 'package:game_battleship/game_battleship.dart';
import 'package:game_binary_puzzle/game_binary.dart';
import 'package:game_blackjack/game_blackjack.dart';
import 'package:game_bomber/game_bomber.dart';
import 'package:game_checkers/game_checkers.dart';
import 'package:game_chess/game_chess.dart';
import 'package:game_connect4/game_connect4.dart';
import 'package:game_dominoes/game_dominoes.dart';
import 'package:game_fillomino/game_fillomino.dart';
import 'package:game_four_two_one/game_four_two_one.dart';
import 'package:game_freecell/game_freecell.dart';
import 'package:game_futoshiki/game_futoshiki.dart';
import 'package:game_golf_solitaire/game_golf_solitaire.dart';
import 'package:game_hashi/game_hashi.dart';
import 'package:game_hidato/game_hidato.dart';
import 'package:game_hitori/game_hitori.dart';
import 'package:game_kakuro/game_kakuro.dart';
import 'package:game_mahjong/game_mahjong.dart';
import 'package:game_mancala/game_mancala.dart';
import 'package:game_memory/game_memory.dart';
import 'package:game_minesweeper/game_minesweeper.dart';
import 'package:game_nonogram/game_nonogram.dart';
import 'package:game_numberlink/game_numberlink.dart';
import 'package:game_othello/game_othello.dart';
import 'package:game_peg_solitaire/game_peg_solitaire.dart';
import 'package:game_pinguin/game_pinguin.dart';
import 'package:game_pyramid_solitaire/game_pyramid_solitaire.dart';
import 'package:game_roulette/game_roulette.dart';
import 'package:game_skyscrapers/game_skyscrapers.dart';
import 'package:game_slitherlink/game_slitherlink.dart';
import 'package:game_slot_machine/game_slot_machine.dart';
import 'package:game_snake/game_snake.dart';
import 'package:game_solitaire/game_solitaire.dart';
import 'package:game_sudoku/game_sudoku.dart';
import 'package:game_tetris/game_tetris.dart';
import 'package:game_tictactoe/game_tictactoe.dart';
import 'package:game_twelve_thirty/game_twelve_thirty.dart';
import 'package:game_yams/game_yams.dart';

import '../../l10n/app_localizations.dart';

mixin GameRegistry {
  static List<GameMetadata> getAllGames(AppLocalizations l10n) {
    return [
      _meta(SnakePlugin().metadata, l10n),
      _meta(TetrisPlugin().metadata, l10n),
      _meta(TwentyFortyEightPlugin().metadata, l10n),
      _meta(SudokuPlugin().metadata, l10n),
      _meta(HitoriPlugin().metadata, l10n),
      _meta(FutoshikiPlugin().metadata, l10n),
      _meta(NumberlinkPlugin().metadata, l10n),
      _meta(SkyscrapersPlugin().metadata, l10n),
      _meta(NonogramPlugin().metadata, l10n),
      _meta(HidatoPlugin().metadata, l10n),
      _meta(FillominoPlugin().metadata, l10n),
      _meta(HashiPlugin().metadata, l10n),
      _meta(SlitherlinkPlugin().metadata, l10n),
      _meta(KakuroPlugin().metadata, l10n),
      _meta(TicTacToePlugin().metadata, l10n),
      _meta(Connect4Plugin().metadata, l10n),
      _meta(PegSolitairePlugin().metadata, l10n),
      _meta(MemoryPlugin().metadata, l10n),
      _meta(BinaryPlugin().metadata, l10n),
      _meta(MinesweeperPlugin().metadata, l10n),
      _meta(FourTwoOnePlugin().metadata, l10n),
      _meta(YamsPlugin().metadata, l10n),
      _meta(TwelveThirtyPlugin().metadata, l10n),
      _meta(SolitairePlugin().metadata, l10n),
      _meta(FreeCellPlugin().metadata, l10n),
      _meta(PyramidSolitairePlugin().metadata, l10n),
      _meta(GolfSolitairePlugin().metadata, l10n),
      _meta(BlackjackPlugin().metadata, l10n),
      _meta(RoulettePlugin().metadata, l10n),
      _meta(SlotMachinePlugin().metadata, l10n),
      _meta(PinguinPlugin().metadata, l10n),
      _meta(BomberPlugin().metadata, l10n),
      _meta(BattleshipPlugin().metadata, l10n),
      _meta(OthelloPlugin().metadata, l10n),
      _meta(CheckersPlugin().metadata, l10n),
      _meta(DominoesPlugin().metadata, l10n),
      _meta(MancalaPlugin().metadata, l10n),
      _meta(MahjongPlugin().metadata, l10n),
      _meta(ChessPlugin().metadata, l10n),
    ];
  }

  static GameMetadata _meta(GameMetadata m, AppLocalizations l10n) {
    return GameMetadata(
      id: m.id,
      nameKey: _name(m.id, l10n),
      descriptionKey: _desc(m.id, l10n),
      category: m.category,
      difficulties: m.difficulties,
      rules: m.rules,
      modeLabels: m.modeLabels,
    );
  }

  static String _name(String id, AppLocalizations l10n) {
    switch (id) {
      case 'snake':
        return l10n.game_snake_name;
      case 'tetris':
        return l10n.game_tetris_name;
      case '2048':
        return l10n.game_2048_name;
      case 'sudoku':
        return l10n.game_sudoku_name;
      case 'hitori':
        return l10n.game_hitori_name;
      case 'futoshiki':
        return l10n.game_futoshiki_name;
      case 'numberlink':
        return l10n.game_numberlink_name;
      case 'skyscrapers':
        return l10n.game_skyscrapers_name;
      case 'memory':
        return l10n.game_memory_name;
      case 'binary_puzzle':
        return l10n.game_binary_puzzle_name;
      case 'minesweeper':
        return l10n.game_minesweeper_name;
      case '421':
        return l10n.game_421_name;
      case 'yams':
        return l10n.game_yams_name;
      case 'twelve_thirty':
        return l10n.game_twelve_thirty_name;
      case 'nonogram':
        return l10n.game_nonogram_name;
      case 'hidato':
        return l10n.game_hidato_name;
      case 'fillomino':
        return l10n.game_fillomino_name;
      case 'hashi':
        return l10n.game_hashi_name;
      case 'slitherlink':
        return l10n.game_slitherlink_name;
      case 'kakuro':
        return l10n.game_kakuro_name;
      case 'tictactoe':
        return l10n.game_tictactoe_name;
      case 'connect4':
        return l10n.game_connect4_name;
      case 'peg_solitaire':
        return l10n.game_peg_solitaire_name;
      case 'solitaire':
        return l10n.game_solitaire_name;
      case 'freecell':
        return l10n.game_freecell_name;
      case 'pyramid_solitaire':
        return l10n.game_pyramid_solitaire_name;
      case 'golf_solitaire':
        return l10n.game_golf_solitaire_name;
      case 'blackjack':
        return l10n.game_blackjack_name;
      case 'roulette':
        return l10n.game_roulette_name;
      case 'slot_machine':
        return l10n.game_slot_machine_name;
      case 'pinguin':
        return l10n.game_pinguin_name;
      case 'bomber':
        return l10n.game_bomber_name;
      case 'battleship':
        return l10n.game_battleship_name;
      case 'othello':
        return l10n.game_othello_name;
      case 'checkers':
        return l10n.game_checkers_name;
      case 'dominoes':
        return l10n.game_dominoes_name;
      case 'mancala':
        return l10n.game_mancala_name;
      case 'mahjong':
        return l10n.game_mahjong_name;
      case 'chess':
        return l10n.game_chess_name;
      default:
        return id;
    }
  }

  static String _desc(String id, AppLocalizations l10n) {
    switch (id) {
      case 'snake':
        return l10n.game_snake_desc;
      case 'tetris':
        return l10n.game_tetris_desc;
      case '2048':
        return l10n.game_2048_desc;
      case 'sudoku':
        return l10n.game_sudoku_desc;
      case 'hitori':
        return l10n.game_hitori_desc;
      case 'futoshiki':
        return l10n.game_futoshiki_desc;
      case 'numberlink':
        return l10n.game_numberlink_desc;
      case 'skyscrapers':
        return l10n.game_skyscrapers_desc;
      case 'memory':
        return l10n.game_memory_desc;
      case 'binary_puzzle':
        return l10n.game_binary_puzzle_desc;
      case 'minesweeper':
        return l10n.game_minesweeper_desc;
      case '421':
        return l10n.game_421_desc;
      case 'yams':
        return l10n.game_yams_desc;
      case 'twelve_thirty':
        return l10n.game_twelve_thirty_desc;
      case 'nonogram':
        return l10n.game_nonogram_desc;
      case 'hidato':
        return l10n.game_hidato_desc;
      case 'fillomino':
        return l10n.game_fillomino_desc;
      case 'hashi':
        return l10n.game_hashi_desc;
      case 'slitherlink':
        return l10n.game_slitherlink_desc;
      case 'kakuro':
        return l10n.game_kakuro_desc;
      case 'tictactoe':
        return l10n.game_tictactoe_desc;
      case 'connect4':
        return l10n.game_connect4_desc;
      case 'peg_solitaire':
        return l10n.game_peg_solitaire_desc;
      case 'solitaire':
        return l10n.game_solitaire_desc;
      case 'freecell':
        return l10n.game_freecell_desc;
      case 'pyramid_solitaire':
        return l10n.game_pyramid_solitaire_desc;
      case 'golf_solitaire':
        return l10n.game_golf_solitaire_desc;
      case 'blackjack':
        return l10n.game_blackjack_desc;
      case 'roulette':
        return l10n.game_roulette_desc;
      case 'slot_machine':
        return l10n.game_slot_machine_desc;
      case 'pinguin':
        return l10n.game_pinguin_desc;
      case 'bomber':
        return l10n.game_bomber_desc;
      case 'battleship':
        return l10n.game_battleship_desc;
      case 'othello':
        return l10n.game_othello_desc;
      case 'checkers':
        return l10n.game_checkers_desc;
      case 'dominoes':
        return l10n.game_dominoes_desc;
      case 'mancala':
        return l10n.game_mancala_desc;
      case 'mahjong':
        return l10n.game_mahjong_desc;
      case 'chess':
        return l10n.game_chess_desc;
      default:
        return '';
    }
  }

  static GamePlugin<GameInstance> createPlugin(String id) {
    switch (id) {
      case 'snake':
        return SnakePlugin();
      case 'tetris':
        return TetrisPlugin();
      case '2048':
        return TwentyFortyEightPlugin();
      case 'sudoku':
        return SudokuPlugin();
      case 'hitori':
        return HitoriPlugin();
      case 'futoshiki':
        return FutoshikiPlugin();
      case 'numberlink':
        return NumberlinkPlugin();
      case 'skyscrapers':
        return SkyscrapersPlugin();
      case 'nonogram':
        return NonogramPlugin();
      case 'hidato':
        return HidatoPlugin();
      case 'fillomino':
        return FillominoPlugin();
      case 'hashi':
        return HashiPlugin();
      case 'slitherlink':
        return SlitherlinkPlugin();
      case 'kakuro':
        return KakuroPlugin();
      case 'tictactoe':
        return TicTacToePlugin();
      case 'connect4':
        return Connect4Plugin();
      case 'peg_solitaire':
        return PegSolitairePlugin();
      case 'memory':
        return MemoryPlugin();
      case 'binary_puzzle':
        return BinaryPlugin();
      case 'minesweeper':
        return MinesweeperPlugin();
      case '421':
        return FourTwoOnePlugin();
      case 'yams':
        return YamsPlugin();
      case 'twelve_thirty':
        return TwelveThirtyPlugin();
      case 'solitaire':
        return SolitairePlugin();
      case 'freecell':
        return FreeCellPlugin();
      case 'pyramid_solitaire':
        return PyramidSolitairePlugin();
      case 'golf_solitaire':
        return GolfSolitairePlugin();
      case 'blackjack':
        return BlackjackPlugin();
      case 'roulette':
        return RoulettePlugin();
      case 'slot_machine':
        return SlotMachinePlugin();
      case 'pinguin':
        return PinguinPlugin();
      case 'bomber':
        return BomberPlugin();
      case 'battleship':
        return BattleshipPlugin();
      case 'othello':
        return OthelloPlugin();
      case 'checkers':
        return CheckersPlugin();
      case 'dominoes':
        return DominoesPlugin();
      case 'mancala':
        return MancalaPlugin();
      case 'mahjong':
        return MahjongPlugin();
      case 'chess':
        return ChessPlugin();
      default:
        throw ArgumentError('Unknown game: $id');
    }
  }

  static Widget createGameScreen(BuildContext c, GameInstance g, String id) {
    switch (id) {
      case 'snake':
        return SnakeScreen(game: g as SnakeGame);
      case 'tetris':
        return TetrisScreen(game: g as TetrisGame);
      case '2048':
        return TwentyFortyEightScreen(game: g as TwentyFortyEightGame);
      case 'sudoku':
        return SudokuScreen(game: g as SudokuGame);
      case 'hitori':
        return HitoriScreen(game: g as HitoriGame);
      case 'futoshiki':
        return FutoshikiScreen(game: g as FutoshikiGame);
      case 'numberlink':
        return NumberlinkScreen(game: g as NumberlinkGame);
      case 'skyscrapers':
        return SkyscrapersScreen(game: g as SkyscrapersGame);
      case 'nonogram':
        return NonogramScreen(game: g as NonogramGame);
      case 'hidato':
        return HidatoScreen(game: g as HidatoGame);
      case 'fillomino':
        return FillominoScreen(game: g as FillominoGame);
      case 'hashi':
        return HashiScreen(game: g as HashiGame);
      case 'slitherlink':
        return SlitherlinkScreen(game: g as SlitherlinkGame);
      case 'kakuro':
        return KakuroScreen(game: g as KakuroGame);
      case 'tictactoe':
        return TicTacToeScreen(game: g as TicTacToeGame);
      case 'connect4':
        return Connect4Screen(game: g as Connect4Game);
      case 'peg_solitaire':
        return PegSolitaireScreen(game: g as PegSolitaireGame);
      case 'memory':
        return MemoryScreen(game: g as MemoryGame);
      case 'binary_puzzle':
        return BinaryScreen(game: g as BinaryGame);
      case 'minesweeper':
        return MinesweeperScreen(game: g as MinesweeperGame);
      case '421':
        return FourTwoOneScreen(game: g as FourTwoOneGame);
      case 'yams':
        return YamsScreen(game: g as YamsGame);
      case 'twelve_thirty':
        return TwelveThirtyScreen(game: g as TwelveThirtyGame);
      case 'solitaire':
        return SolitaireScreen(game: g as SolitaireGame);
      case 'freecell':
        return FreeCellScreen(game: g as FreeCellGame);
      case 'pyramid_solitaire':
        return PyramidSolitaireScreen(game: g as PyramidSolitaireGame);
      case 'golf_solitaire':
        return GolfSolitaireScreen(game: g as GolfSolitaireGame);
      case 'blackjack':
        return BlackjackScreen(game: g as BlackjackGame);
      case 'roulette':
        return RouletteScreen(game: g as RouletteGame);
      case 'slot_machine':
        return SlotMachineScreen(game: g as SlotMachineGame);
      case 'pinguin':
        return PinguinScreen(game: g as PinguinGame);
      case 'bomber':
        return BomberScreen(game: g as BomberGame);
      case 'battleship':
        return BattleshipScreen(game: g as BattleshipGame);
      case 'othello':
        return OthelloScreen(game: g as OthelloGame);
      case 'checkers':
        return CheckersScreen(game: g as CheckersGame);
      case 'dominoes':
        return DominoesScreen(game: g as DominoesGame);
      case 'mancala':
        return MancalaScreen(game: g as MancalaGame);
      case 'mahjong':
        return MahjongScreen(game: g as MahjongGame);
      case 'chess':
        return ChessScreen(game: g as ChessGame);
      default:
        throw ArgumentError('Unknown game: $id');
    }
  }
}
