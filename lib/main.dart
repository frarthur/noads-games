import 'package:flutter/material.dart';
import 'package:sound_engine/sound_engine.dart';
import 'package:stats_engine/stats_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';

import 'app.dart';
import 'src/features/game_loader/save_manager.dart';
import 'src/features/players/player_manager.dart';
import 'src/settings/app_settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.init();
  await PlayerManager.init();
  await StatsEngine.initialize();
  await Wallet.instance.initialize();
  await SaveManager.init();
  await SoundManager.init();
  runApp(const NoAdsGamesApp());
}
