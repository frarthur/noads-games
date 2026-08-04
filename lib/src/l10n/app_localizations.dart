import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('en'),
    Locale('es'),
    Locale('de'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'NoAds Games'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Jeux hors ligne, sans publicité'**
  String get appSubtitle;

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jeux disponibles'**
  String get homeTitle;

  /// No description provided for @category_arcade.
  ///
  /// In fr, this message translates to:
  /// **'Arcade'**
  String get category_arcade;

  /// No description provided for @category_reflexion.
  ///
  /// In fr, this message translates to:
  /// **'Réflexion'**
  String get category_reflexion;

  /// No description provided for @category_memoire.
  ///
  /// In fr, this message translates to:
  /// **'Mémoire'**
  String get category_memoire;

  /// No description provided for @category_cartes.
  ///
  /// In fr, this message translates to:
  /// **'Cartes'**
  String get category_cartes;

  /// No description provided for @category_plateau.
  ///
  /// In fr, this message translates to:
  /// **'Plateau'**
  String get category_plateau;

  /// No description provided for @category_des.
  ///
  /// In fr, this message translates to:
  /// **'Dés'**
  String get category_des;

  /// No description provided for @category_casino.
  ///
  /// In fr, this message translates to:
  /// **'Casino'**
  String get category_casino;

  /// No description provided for @game_snake_name.
  ///
  /// In fr, this message translates to:
  /// **'Snake'**
  String get game_snake_name;

  /// No description provided for @game_snake_desc.
  ///
  /// In fr, this message translates to:
  /// **'Le classique jeu du serpent. Mangez pour grandir !'**
  String get game_snake_desc;

  /// No description provided for @game_tetris_name.
  ///
  /// In fr, this message translates to:
  /// **'Tetris'**
  String get game_tetris_name;

  /// No description provided for @game_tetris_desc.
  ///
  /// In fr, this message translates to:
  /// **'Le classique jeu de blocs.'**
  String get game_tetris_desc;

  /// No description provided for @game_2048_name.
  ///
  /// In fr, this message translates to:
  /// **'2048'**
  String get game_2048_name;

  /// No description provided for @game_2048_desc.
  ///
  /// In fr, this message translates to:
  /// **'Fusionnez les tuiles pour atteindre 2048 !'**
  String get game_2048_desc;

  /// No description provided for @game_sudoku_name.
  ///
  /// In fr, this message translates to:
  /// **'Sudoku'**
  String get game_sudoku_name;

  /// No description provided for @game_sudoku_desc.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez la grille de chiffres.'**
  String get game_sudoku_desc;

  /// No description provided for @game_memory_name.
  ///
  /// In fr, this message translates to:
  /// **'Memory'**
  String get game_memory_name;

  /// No description provided for @game_memory_desc.
  ///
  /// In fr, this message translates to:
  /// **'Retrouvez les paires de cartes identiques.'**
  String get game_memory_desc;

  /// No description provided for @game_binary_puzzle_name.
  ///
  /// In fr, this message translates to:
  /// **'Binary Puzzle'**
  String get game_binary_puzzle_name;

  /// No description provided for @game_binary_puzzle_desc.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez la grille de 0 et de 1.'**
  String get game_binary_puzzle_desc;

  /// No description provided for @game_minesweeper_name.
  ///
  /// In fr, this message translates to:
  /// **'Démineur'**
  String get game_minesweeper_name;

  /// No description provided for @game_minesweeper_desc.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez toutes les cases sans toucher une mine.'**
  String get game_minesweeper_desc;

  /// No description provided for @game_hitori_name.
  ///
  /// In fr, this message translates to:
  /// **'Hitori'**
  String get game_hitori_name;

  /// No description provided for @game_hitori_desc.
  ///
  /// In fr, this message translates to:
  /// **'Noircissez les cases pour éliminer les doublons.'**
  String get game_hitori_desc;

  /// No description provided for @game_futoshiki_name.
  ///
  /// In fr, this message translates to:
  /// **'Futoshiki'**
  String get game_futoshiki_name;

  /// No description provided for @game_futoshiki_desc.
  ///
  /// In fr, this message translates to:
  /// **'Complétez la grille en respectant les inégalités.'**
  String get game_futoshiki_desc;

  /// No description provided for @game_numberlink_name.
  ///
  /// In fr, this message translates to:
  /// **'Numberlink'**
  String get game_numberlink_name;

  /// No description provided for @game_numberlink_desc.
  ///
  /// In fr, this message translates to:
  /// **'Reliez les paires de chiffres sans croiser les chemins.'**
  String get game_numberlink_desc;

  /// No description provided for @game_skyscrapers_name.
  ///
  /// In fr, this message translates to:
  /// **'Skyscrapers'**
  String get game_skyscrapers_name;

  /// No description provided for @game_skyscrapers_desc.
  ///
  /// In fr, this message translates to:
  /// **'Placez les gratte-ciel selon les indices de visibilité.'**
  String get game_skyscrapers_desc;

  /// No description provided for @play.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get play;

  /// No description provided for @resume.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In fr, this message translates to:
  /// **'Recommencer'**
  String get restart;

  /// No description provided for @quit.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get quit;

  /// No description provided for @pause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @victory.
  ///
  /// In fr, this message translates to:
  /// **'Victoire !'**
  String get victory;

  /// No description provided for @gameOver.
  ///
  /// In fr, this message translates to:
  /// **'Partie terminée'**
  String get gameOver;

  /// No description provided for @score.
  ///
  /// In fr, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @selectDifficulty.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la difficulté'**
  String get selectDifficulty;

  /// No description provided for @difficulty_easy.
  ///
  /// In fr, this message translates to:
  /// **'Facile'**
  String get difficulty_easy;

  /// No description provided for @difficulty_medium.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get difficulty_medium;

  /// No description provided for @difficulty_hard.
  ///
  /// In fr, this message translates to:
  /// **'Difficile'**
  String get difficulty_hard;

  /// No description provided for @difficulty_expert.
  ///
  /// In fr, this message translates to:
  /// **'Expert'**
  String get difficulty_expert;

  /// No description provided for @no_saved_games.
  ///
  /// In fr, this message translates to:
  /// **'Aucune partie sauvegardée'**
  String get no_saved_games;

  /// No description provided for @errors.
  ///
  /// In fr, this message translates to:
  /// **'Erreurs'**
  String get errors;

  /// No description provided for @erase.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get erase;

  /// No description provided for @pairs.
  ///
  /// In fr, this message translates to:
  /// **'Paires'**
  String get pairs;

  /// No description provided for @attempts.
  ///
  /// In fr, this message translates to:
  /// **'Tentatives'**
  String get attempts;

  /// No description provided for @game_421_name.
  ///
  /// In fr, this message translates to:
  /// **'421'**
  String get game_421_name;

  /// No description provided for @game_421_desc.
  ///
  /// In fr, this message translates to:
  /// **'Lancez les dés pour obtenir la meilleure combinaison !'**
  String get game_421_desc;

  /// No description provided for @game_yams_name.
  ///
  /// In fr, this message translates to:
  /// **'Yams'**
  String get game_yams_name;

  /// No description provided for @game_yams_desc.
  ///
  /// In fr, this message translates to:
  /// **'Le classique jeu de dés. Réalisez les meilleures combinaisons !'**
  String get game_yams_desc;

  /// No description provided for @game_twelve_thirty_name.
  ///
  /// In fr, this message translates to:
  /// **'12 30'**
  String get game_twelve_thirty_name;

  /// No description provided for @game_twelve_thirty_desc.
  ///
  /// In fr, this message translates to:
  /// **'Faites 12 ou moins, ou 30 ou plus et infligez des dégâts !'**
  String get game_twelve_thirty_desc;

  /// No description provided for @game_nonogram_name.
  ///
  /// In fr, this message translates to:
  /// **'Nonogram'**
  String get game_nonogram_name;

  /// No description provided for @game_nonogram_desc.
  ///
  /// In fr, this message translates to:
  /// **'Révélez l\'image cachée grâce aux indices.'**
  String get game_nonogram_desc;

  /// No description provided for @game_hidato_name.
  ///
  /// In fr, this message translates to:
  /// **'Hidato'**
  String get game_hidato_name;

  /// No description provided for @game_hidato_desc.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez la grille de nombres consécutifs.'**
  String get game_hidato_desc;

  /// No description provided for @game_fillomino_name.
  ///
  /// In fr, this message translates to:
  /// **'Fillomino'**
  String get game_fillomino_name;

  /// No description provided for @game_fillomino_desc.
  ///
  /// In fr, this message translates to:
  /// **'Divisez la grille en régions de même taille.'**
  String get game_fillomino_desc;

  /// No description provided for @game_hashi_name.
  ///
  /// In fr, this message translates to:
  /// **'Hashi'**
  String get game_hashi_name;

  /// No description provided for @game_hashi_desc.
  ///
  /// In fr, this message translates to:
  /// **'Reliez les îles par des ponts.'**
  String get game_hashi_desc;

  /// No description provided for @game_slitherlink_name.
  ///
  /// In fr, this message translates to:
  /// **'Slitherlink'**
  String get game_slitherlink_name;

  /// No description provided for @game_slitherlink_desc.
  ///
  /// In fr, this message translates to:
  /// **'Tracez une boucle fermée unique.'**
  String get game_slitherlink_desc;

  /// No description provided for @game_kakuro_name.
  ///
  /// In fr, this message translates to:
  /// **'Kakuro'**
  String get game_kakuro_name;

  /// No description provided for @game_kakuro_desc.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez la grille comme des mots croisés numériques.'**
  String get game_kakuro_desc;

  /// No description provided for @game_tictactoe_name.
  ///
  /// In fr, this message translates to:
  /// **'Tic Tac Toe'**
  String get game_tictactoe_name;

  /// No description provided for @game_tictactoe_desc.
  ///
  /// In fr, this message translates to:
  /// **'Alignez 3 symboles pour gagner contre le bot.'**
  String get game_tictactoe_desc;

  /// No description provided for @game_connect4_name.
  ///
  /// In fr, this message translates to:
  /// **'Puissance 4'**
  String get game_connect4_name;

  /// No description provided for @game_connect4_desc.
  ///
  /// In fr, this message translates to:
  /// **'Alignez 4 pions contre le bot.'**
  String get game_connect4_desc;

  /// No description provided for @game_peg_solitaire_name.
  ///
  /// In fr, this message translates to:
  /// **'Solitaire à billes'**
  String get game_peg_solitaire_name;

  /// No description provided for @game_peg_solitaire_desc.
  ///
  /// In fr, this message translates to:
  /// **'Éliminez les billes une par une par sauts.'**
  String get game_peg_solitaire_desc;

  /// No description provided for @game_solitaire_name.
  ///
  /// In fr, this message translates to:
  /// **'Solitaire'**
  String get game_solitaire_name;

  /// No description provided for @game_solitaire_desc.
  ///
  /// In fr, this message translates to:
  /// **'Le classique jeu de cartes Klondike.'**
  String get game_solitaire_desc;

  /// No description provided for @game_freecell_name.
  ///
  /// In fr, this message translates to:
  /// **'FreeCell'**
  String get game_freecell_name;

  /// No description provided for @game_freecell_desc.
  ///
  /// In fr, this message translates to:
  /// **'Libérez les cellules pour trier les cartes.'**
  String get game_freecell_desc;

  /// No description provided for @game_pyramid_solitaire_name.
  ///
  /// In fr, this message translates to:
  /// **'Pyramide'**
  String get game_pyramid_solitaire_name;

  /// No description provided for @game_pyramid_solitaire_desc.
  ///
  /// In fr, this message translates to:
  /// **'Supprimez les paires qui font 13 dans la pyramide.'**
  String get game_pyramid_solitaire_desc;

  /// No description provided for @game_golf_solitaire_name.
  ///
  /// In fr, this message translates to:
  /// **'Golf Solitaire'**
  String get game_golf_solitaire_name;

  /// No description provided for @game_golf_solitaire_desc.
  ///
  /// In fr, this message translates to:
  /// **'Retirez les cartes ±1 de la carte visible.'**
  String get game_golf_solitaire_desc;

  /// No description provided for @game_blackjack_name.
  ///
  /// In fr, this message translates to:
  /// **'Black Jack'**
  String get game_blackjack_name;

  /// No description provided for @game_blackjack_desc.
  ///
  /// In fr, this message translates to:
  /// **'Battez le croupier sans dépasser 21.'**
  String get game_blackjack_desc;

  /// No description provided for @game_roulette_name.
  ///
  /// In fr, this message translates to:
  /// **'Roulette'**
  String get game_roulette_name;

  /// No description provided for @game_roulette_desc.
  ///
  /// In fr, this message translates to:
  /// **'Placez vos mises et faites tourner la roue.'**
  String get game_roulette_desc;

  /// No description provided for @game_slot_machine_name.
  ///
  /// In fr, this message translates to:
  /// **'Machine à sous'**
  String get game_slot_machine_name;

  /// No description provided for @game_slot_machine_desc.
  ///
  /// In fr, this message translates to:
  /// **'Tentez votre chance sur les rouleaux.'**
  String get game_slot_machine_desc;

  /// No description provided for @game_pinguin_name.
  ///
  /// In fr, this message translates to:
  /// **'Pinguin'**
  String get game_pinguin_name;

  /// No description provided for @game_pinguin_desc.
  ///
  /// In fr, this message translates to:
  /// **'Faites avancer le pingouin et encaissez au bon moment.'**
  String get game_pinguin_desc;

  /// No description provided for @game_bomber_name.
  ///
  /// In fr, this message translates to:
  /// **'Bomber'**
  String get game_bomber_name;

  /// No description provided for @game_bomber_desc.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez les cases sans toucher une bombe.'**
  String get game_bomber_desc;

  /// No description provided for @game_battleship_name.
  ///
  /// In fr, this message translates to:
  /// **'Bataille Navale'**
  String get game_battleship_name;

  /// No description provided for @game_battleship_desc.
  ///
  /// In fr, this message translates to:
  /// **'Coupez les navires ennemis avant qu\'ils ne coulent les vôtres.'**
  String get game_battleship_desc;

  /// No description provided for @game_othello_name.
  ///
  /// In fr, this message translates to:
  /// **'Othello'**
  String get game_othello_name;

  /// No description provided for @game_othello_desc.
  ///
  /// In fr, this message translates to:
  /// **'Retournez les pions adverses pour dominer le plateau.'**
  String get game_othello_desc;

  /// No description provided for @game_checkers_name.
  ///
  /// In fr, this message translates to:
  /// **'Dames'**
  String get game_checkers_name;

  /// No description provided for @game_checkers_desc.
  ///
  /// In fr, this message translates to:
  /// **'Capturez tous les pions adverses.'**
  String get game_checkers_desc;

  /// No description provided for @game_dominoes_name.
  ///
  /// In fr, this message translates to:
  /// **'Dominos'**
  String get game_dominoes_name;

  /// No description provided for @game_dominoes_desc.
  ///
  /// In fr, this message translates to:
  /// **'Placez vos dominos en faisant correspondre les nombres.'**
  String get game_dominoes_desc;

  /// No description provided for @game_mancala_name.
  ///
  /// In fr, this message translates to:
  /// **'Mancala'**
  String get game_mancala_name;

  /// No description provided for @game_mancala_desc.
  ///
  /// In fr, this message translates to:
  /// **'Récoltez le plus de pierres dans votre grenier.'**
  String get game_mancala_desc;

  /// No description provided for @game_mahjong_name.
  ///
  /// In fr, this message translates to:
  /// **'Mahjong Solitaire'**
  String get game_mahjong_name;

  /// No description provided for @game_mahjong_desc.
  ///
  /// In fr, this message translates to:
  /// **'Retirez les paires de tuiles identiques.'**
  String get game_mahjong_desc;

  /// No description provided for @game_chess_name.
  ///
  /// In fr, this message translates to:
  /// **'Échecs'**
  String get game_chess_name;

  /// No description provided for @game_chess_desc.
  ///
  /// In fr, this message translates to:
  /// **'Le classique jeu d\'échecs contre l\'IA.'**
  String get game_chess_desc;

  /// No description provided for @modeSelection.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le mode'**
  String get modeSelection;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @roll.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get roll;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @hold.
  ///
  /// In fr, this message translates to:
  /// **'Réserve'**
  String get hold;

  /// No description provided for @wallet.
  ///
  /// In fr, this message translates to:
  /// **'Portefeuille'**
  String get wallet;

  /// No description provided for @coins.
  ///
  /// In fr, this message translates to:
  /// **'pièces'**
  String get coins;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @stats.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get stats;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get system;

  /// No description provided for @rules.
  ///
  /// In fr, this message translates to:
  /// **'Règles'**
  String get rules;

  /// No description provided for @mines.
  ///
  /// In fr, this message translates to:
  /// **'Mines'**
  String get mines;

  /// No description provided for @flagMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode drapeau'**
  String get flagMode;

  /// No description provided for @moves.
  ///
  /// In fr, this message translates to:
  /// **'Coups'**
  String get moves;

  /// No description provided for @player.
  ///
  /// In fr, this message translates to:
  /// **'Joueur'**
  String get player;

  /// No description provided for @ai.
  ///
  /// In fr, this message translates to:
  /// **'IA'**
  String get ai;

  /// No description provided for @yourTurn.
  ///
  /// In fr, this message translates to:
  /// **'À vous'**
  String get yourTurn;

  /// No description provided for @draw.
  ///
  /// In fr, this message translates to:
  /// **'Égalité'**
  String get draw;

  /// No description provided for @youStart.
  ///
  /// In fr, this message translates to:
  /// **'Vous commencez'**
  String get youStart;

  /// No description provided for @aiStarts.
  ///
  /// In fr, this message translates to:
  /// **'L\'IA commence'**
  String get aiStarts;

  /// No description provided for @bet.
  ///
  /// In fr, this message translates to:
  /// **'Miser'**
  String get bet;

  /// No description provided for @cashout.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser'**
  String get cashout;

  /// No description provided for @advance.
  ///
  /// In fr, this message translates to:
  /// **'Avancer'**
  String get advance;

  /// No description provided for @newRound.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle manche'**
  String get newRound;

  /// No description provided for @placeBet.
  ///
  /// In fr, this message translates to:
  /// **'Placez votre mise'**
  String get placeBet;

  /// No description provided for @reveal.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir'**
  String get reveal;

  /// No description provided for @bombs.
  ///
  /// In fr, this message translates to:
  /// **'Bombes'**
  String get bombs;

  /// No description provided for @spin.
  ///
  /// In fr, this message translates to:
  /// **'Tourner'**
  String get spin;

  /// No description provided for @hit.
  ///
  /// In fr, this message translates to:
  /// **'Tirer'**
  String get hit;

  /// No description provided for @stand.
  ///
  /// In fr, this message translates to:
  /// **'Rester'**
  String get stand;

  /// No description provided for @doubleDown.
  ///
  /// In fr, this message translates to:
  /// **'Doubler'**
  String get doubleDown;

  /// No description provided for @replay.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer'**
  String get replay;

  /// No description provided for @rotate.
  ///
  /// In fr, this message translates to:
  /// **'Pivoter'**
  String get rotate;

  /// No description provided for @shipPlacement.
  ///
  /// In fr, this message translates to:
  /// **'Placez vos bateaux'**
  String get shipPlacement;

  /// No description provided for @rotation.
  ///
  /// In fr, this message translates to:
  /// **'Rotation'**
  String get rotation;

  /// No description provided for @fire.
  ///
  /// In fr, this message translates to:
  /// **'Tirer'**
  String get fire;

  /// No description provided for @miss.
  ///
  /// In fr, this message translates to:
  /// **'Manqué'**
  String get miss;

  /// No description provided for @touched.
  ///
  /// In fr, this message translates to:
  /// **'Touché'**
  String get touched;

  /// No description provided for @sunk.
  ///
  /// In fr, this message translates to:
  /// **'Coulé'**
  String get sunk;

  /// No description provided for @guard.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get guard;

  /// No description provided for @stop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get stop;

  /// No description provided for @flag.
  ///
  /// In fr, this message translates to:
  /// **'Drapeau'**
  String get flag;

  /// No description provided for @columns.
  ///
  /// In fr, this message translates to:
  /// **'Colonnes'**
  String get columns;

  /// No description provided for @lines.
  ///
  /// In fr, this message translates to:
  /// **'Lignes'**
  String get lines;

  /// No description provided for @region.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get region;

  /// No description provided for @islands.
  ///
  /// In fr, this message translates to:
  /// **'Îles'**
  String get islands;

  /// No description provided for @bridges.
  ///
  /// In fr, this message translates to:
  /// **'Ponts'**
  String get bridges;

  /// No description provided for @loop.
  ///
  /// In fr, this message translates to:
  /// **'Boucle'**
  String get loop;

  /// No description provided for @cell.
  ///
  /// In fr, this message translates to:
  /// **'Case'**
  String get cell;

  /// No description provided for @cells.
  ///
  /// In fr, this message translates to:
  /// **'Cases'**
  String get cells;

  /// No description provided for @number.
  ///
  /// In fr, this message translates to:
  /// **'Nombre'**
  String get number;

  /// No description provided for @clues.
  ///
  /// In fr, this message translates to:
  /// **'Indices'**
  String get clues;

  /// No description provided for @visibility.
  ///
  /// In fr, this message translates to:
  /// **'Visibilité'**
  String get visibility;

  /// No description provided for @sum.
  ///
  /// In fr, this message translates to:
  /// **'Somme'**
  String get sum;

  /// No description provided for @difference.
  ///
  /// In fr, this message translates to:
  /// **'Différence'**
  String get difference;

  /// No description provided for @target.
  ///
  /// In fr, this message translates to:
  /// **'Cible'**
  String get target;

  /// No description provided for @penalty.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité'**
  String get penalty;

  /// No description provided for @low.
  ///
  /// In fr, this message translates to:
  /// **'Bas'**
  String get low;

  /// No description provided for @high.
  ///
  /// In fr, this message translates to:
  /// **'Haut'**
  String get high;

  /// No description provided for @total.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @bonus.
  ///
  /// In fr, this message translates to:
  /// **'Bonus'**
  String get bonus;

  /// No description provided for @results.
  ///
  /// In fr, this message translates to:
  /// **'Résultats'**
  String get results;

  /// No description provided for @history.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get history;

  /// No description provided for @bestCombo.
  ///
  /// In fr, this message translates to:
  /// **'Meilleure combinaison'**
  String get bestCombo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
