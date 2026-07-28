import 'game_status.dart';

abstract class GameState {
  GameStatus get status;
  int get score;
  Duration get elapsedTime;
}
