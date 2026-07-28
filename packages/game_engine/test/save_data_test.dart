import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('SaveData', () {
    test('toJson and fromJson should be inverses', () {
      final original = SaveData(
        gameId: 'snake',
        version: 1,
        savedAt: DateTime(2026, 7, 28),
        data: {'score': 42, 'level': 3},
      );

      final json = original.toJson();
      final restored = SaveData.fromJson(json);

      expect(restored.gameId, original.gameId);
      expect(restored.version, original.version);
      expect(restored.data['score'], 42);
      expect(restored.data['level'], 3);
    });

    test('copyWith should override specified fields', () {
      final original = SaveData(
        gameId: 'snake',
        version: 1,
        savedAt: DateTime(2026),
        data: {},
      );

      final copy = original.copyWith(version: 2);
      expect(copy.version, 2);
      expect(copy.gameId, 'snake');
    });
  });
}
