// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'NoAds Games';

  @override
  String get appSubtitle => 'Jeux hors ligne, sans publicité';

  @override
  String get homeTitle => 'Jeux disponibles';

  @override
  String get category_arcade => 'Arcade';

  @override
  String get category_reflexion => 'Réflexion';

  @override
  String get category_memoire => 'Mémoire';

  @override
  String get category_cartes => 'Cartes';

  @override
  String get category_plateau => 'Plateau';

  @override
  String get game_snake_name => 'Snake';

  @override
  String get game_snake_desc =>
      'Le classique jeu du serpent. Mangez pour grandir !';

  @override
  String get game_tetris_name => 'Tetris';

  @override
  String get game_tetris_desc => 'Le classique jeu de blocs.';

  @override
  String get game_2048_name => '2048';

  @override
  String get game_2048_desc => 'Fusionnez les tuiles pour atteindre 2048 !';

  @override
  String get game_sudoku_name => 'Sudoku';

  @override
  String get game_sudoku_desc => 'Remplissez la grille de chiffres.';

  @override
  String get game_memory_name => 'Memory';

  @override
  String get game_memory_desc => 'Retrouvez les paires de cartes identiques.';

  @override
  String get play => 'Jouer';

  @override
  String get resume => 'Reprendre';

  @override
  String get restart => 'Recommencer';

  @override
  String get quit => 'Quitter';

  @override
  String get pause => 'Pause';

  @override
  String get victory => 'Victoire !';

  @override
  String get gameOver => 'Partie terminée';

  @override
  String get score => 'Score';

  @override
  String get selectDifficulty => 'Choisir la difficulté';

  @override
  String get difficulty_easy => 'Facile';

  @override
  String get difficulty_medium => 'Moyen';

  @override
  String get difficulty_hard => 'Difficile';

  @override
  String get difficulty_expert => 'Expert';

  @override
  String get no_saved_games => 'Aucune partie sauvegardée';

  @override
  String get errors => 'Erreurs';

  @override
  String get erase => 'Effacer';

  @override
  String get pairs => 'Paires';

  @override
  String get attempts => 'Tentatives';
}
