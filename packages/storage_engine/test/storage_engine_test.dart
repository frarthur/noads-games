import 'package:storage_engine/storage_engine.dart';
import 'package:test/test.dart';

void main() {
  group('StorageEngine', () {
    test('create should not throw', () async {
      final engine = await StorageEngine.create();
      expect(engine, isNotNull);
    });
  });
}
