import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_slitherlink/src/slitherlink_game.dart';
import 'package:game_slitherlink/src/slitherlink_generator.dart';

void main() {
  group('SlitherlinkGenerator', () {
    test('generates puzzle with correct dimensions', () {
      final generator = SlitherlinkGenerator();
      final puzzle = generator.generatePuzzle(5);
      expect(puzzle.horizontalEdges.length, 6);
      expect(puzzle.verticalEdges.length, 5);
      expect(puzzle.clues.length, 5);
      for (final row in puzzle.clues) {
        expect(row.length, 5);
      }
    });

    test('generates some non-negative clues', () {
      final generator = SlitherlinkGenerator();
      final puzzle = generator.generatePuzzle(5);
      var clueCount = 0;
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          if (puzzle.clues[r][c] >= 0) clueCount++;
        }
      }
      expect(clueCount, greaterThan(0));
    });

    test('clue values are between 0 and 3', () {
      final generator = SlitherlinkGenerator();
      final puzzle = generator.generatePuzzle(5);
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          final clue = puzzle.clues[r][c];
          if (clue >= 0) {
            expect(clue, greaterThanOrEqualTo(0));
            expect(clue, lessThanOrEqualTo(3));
          }
        }
      }
    });
  });

  group('SlitherlinkGame', () {
    late SlitherlinkGame game;

    setUp(() {
      game = SlitherlinkGame(size: 5);
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('start generates grid with correct dimensions', () {
      game.start();
      expect(game.state.horizontalEdges.length, 6);
      expect(game.state.verticalEdges.length, 5);
      expect(game.state.clues.length, 5);
    });

    test('start resets all edges to false', () {
      game.start();
      for (var r = 0; r <= 5; r++) {
        for (var c = 0; c < 5; c++) {
          expect(game.state.horizontalEdges[r][c], isFalse);
        }
      }
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c <= 5; c++) {
          expect(game.state.verticalEdges[r][c], isFalse);
        }
      }
    });

    test('tapHorizontalEdge toggles edge', () {
      game.start();
      expect(game.state.horizontalEdges[0][0], isFalse);
      game.tapHorizontalEdge(0, 0);
      expect(game.state.horizontalEdges[0][0], isTrue);
      game.tapHorizontalEdge(0, 0);
      expect(game.state.horizontalEdges[0][0], isFalse);
    });

    test('tapVerticalEdge toggles edge', () {
      game.start();
      expect(game.state.verticalEdges[0][0], isFalse);
      game.tapVerticalEdge(0, 0);
      expect(game.state.verticalEdges[0][0], isTrue);
      game.tapVerticalEdge(0, 0);
      expect(game.state.verticalEdges[0][0], isFalse);
    });

    test('pause sets paused state', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
    });

    test('resume sets playing state', () {
      game.start();
      game.pause();
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('save and load preserves clues', () async {
      game.start();
      final save = await game.save();
      final newGame = SlitherlinkGame(size: 5);
      newGame.init();
      await newGame.load(save);
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          expect(newGame.state.clues[r][c], game.state.clues[r][c]);
        }
      }
      newGame.dispose();
    });

    test('save and load preserves edges', () async {
      game.start();
      game.tapHorizontalEdge(0, 0);
      game.tapVerticalEdge(1, 1);
      final save = await game.save();
      final newGame = SlitherlinkGame(size: 5);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.horizontalEdges[0][0], isTrue);
      expect(newGame.state.verticalEdges[1][1], isTrue);
      newGame.dispose();
    });

    test('boundary edges are safe', () {
      game.start();
      game.tapHorizontalEdge(0, 0);
      expect(game.state.horizontalEdges[0][0], isTrue);
      game.tapHorizontalEdge(5, 4);
      expect(game.state.horizontalEdges[5][4], isTrue);
      game.tapVerticalEdge(0, 0);
      expect(game.state.verticalEdges[0][0], isTrue);
      game.tapVerticalEdge(4, 5);
      expect(game.state.verticalEdges[4][5], isTrue);
    });
  });
}
