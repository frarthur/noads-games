import 'package:flutter_test/flutter_test.dart';
import 'package:game_binary_puzzle/src/binary_generator.dart';

void main() {
  group('BinaryGenerator.generateSolution', () {
    for (final size in [6, 8, 10, 12]) {
      test('generates a valid solution of size $size', () {
        final generator = BinaryGenerator();
        final solution = generator.generateSolution(size);
        expect(solution.length, size);
        expect(generator.isValidSolution(solution), isTrue);
      });
    }
  });

  group('BinaryGenerator.generatePuzzle', () {
    test('keeps a unique solution with at least minClues clues', () {
      final generator = BinaryGenerator();
      final size = 8;
      final solution = generator.generateSolution(size);
      const minClues = 18;
      final puzzle = generator.generatePuzzle(solution, minClues: minClues);

      final clues = [
        for (final row in puzzle)
          for (final cell in row)
            if (cell != null) 1,
      ].length;
      expect(clues, greaterThanOrEqualTo(minClues));
      expect(generator.countSolutions(puzzle, limit: 2), 1);
    });

    test('removes at least one cell while staying unique', () {
      final generator = BinaryGenerator();
      final solution = generator.generateSolution(6);
      final puzzle = generator.generatePuzzle(solution, minClues: 0);

      final clues = [
        for (final row in puzzle)
          for (final cell in row)
            if (cell != null) 1,
      ].length;
      expect(clues, lessThan(36));
      expect(generator.countSolutions(puzzle, limit: 2), 1);
    });
  });
}
