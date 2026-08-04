import 'dart:math';

class TwelveThirtyGenerator {
  final Random _random;

  TwelveThirtyGenerator({Random? random}) : _random = random ?? Random();

  List<int> rollDice(int count) {
    return List<int>.generate(count, (_) => _random.nextInt(6) + 1);
  }

  double randomDouble() => _random.nextDouble();

  int randomInt(int max) => _random.nextInt(max);
}
