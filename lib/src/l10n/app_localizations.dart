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
