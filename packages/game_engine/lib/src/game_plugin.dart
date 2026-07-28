import 'game_difficulty.dart';
import 'game_instance.dart';
import 'game_metadata.dart';

abstract class GamePlugin<T extends GameInstance> {
  GameMetadata get metadata;

  T createGame(GameDifficulty difficulty);
}
