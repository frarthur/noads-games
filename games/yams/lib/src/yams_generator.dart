import 'dart:math';

class DiceGenerator {
  final Random _random;

  DiceGenerator({Random? random}) : _random = random ?? Random();

  int roll() => _random.nextInt(6) + 1;

  int rollWithSeed(int seed) => Random(seed).nextInt(6) + 1;
}
