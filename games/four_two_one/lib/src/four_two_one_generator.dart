import 'dart:math';

class FourTwoOneGenerator {
  final Random _random;

  FourTwoOneGenerator({Random? random}) : _random = random ?? Random();

  List<int> rollDice(List<int> currentValues, List<bool> locked) {
    return List<int>.generate(currentValues.length, (i) {
      if (locked[i]) return currentValues[i];
      return _random.nextInt(6) + 1;
    });
  }
}
