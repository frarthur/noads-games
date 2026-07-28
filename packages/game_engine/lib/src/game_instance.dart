import 'game_state.dart';
import 'save_data.dart';

abstract class GameInstance {
  GameState get state;

  Stream<GameState> get stateStream;

  void init();

  void start();

  void pause();

  void resume();

  void dispose();

  Future<SaveData> save();

  Future<void> load(SaveData data);
}
