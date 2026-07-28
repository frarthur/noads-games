import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageEngine {
  static const String _savesDir = 'game_saves';
  static const String _prefsPrefix = 'noads_';

  final SharedPreferences _prefs;
  final Directory _baseDir;

  StorageEngine._({
    required SharedPreferences prefs,
    required Directory baseDir,
  })  : _prefs = prefs,
       _baseDir = baseDir;

  static Future<StorageEngine> create() async {
    final prefs = await SharedPreferences.getInstance();
    final baseDir = await getApplicationDocumentsDirectory();
    final savesDir = Directory(p.join(baseDir.path, _savesDir));
    if (!await savesDir.exists()) {
      await savesDir.create(recursive: true);
    }
    return StorageEngine._(prefs: prefs, baseDir: savesDir);
  }

  Future<Map<String, dynamic>?> loadGameSave(String gameId) async {
    final file = File(p.join(_baseDir.path, '$gameId.json'));
    if (!await file.exists()) {
      return null;
    }
    final content = await file.readAsString();
    final json = jsonDecode(content) as Map<String, dynamic>;
    return json;
  }

  Future<void> saveGameSave(String gameId, Map<String, dynamic> data) async {
    final file = File(p.join(_baseDir.path, '$gameId.json'));
    final json = jsonEncode(data);
    await file.writeAsString(json);
  }

  Future<void> deleteGameSave(String gameId) async {
    final file = File(p.join(_baseDir.path, '$gameId.json'));
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<bool> hasGameSave(String gameId) async {
    final file = File(p.join(_baseDir.path, '$gameId.json'));
    return file.exists();
  }

  Future<List<String>> listSavedGames() async {
    final files = await _baseDir
        .list()
        .where((entity) => entity is File && entity.path.endsWith('.json'))
        .toList();
    return files
        .map((f) => p.basenameWithoutExtension(f.path))
        .toList();
  }

  void setString(String key, String value) {
    _prefs.setString('$_prefsPrefix$key', value);
  }

  String? getString(String key) {
    return _prefs.getString('$_prefsPrefix$key');
  }

  void setInt(String key, int value) {
    _prefs.setInt('$_prefsPrefix$key', value);
  }

  int? getInt(String key) {
    return _prefs.getInt('$_prefsPrefix$key');
  }

  void setBool(String key, bool value) {
    _prefs.setBool('$_prefsPrefix$key', value);
  }

  bool? getBool(String key) {
    return _prefs.getBool('$_prefsPrefix$key');
  }

  void setDouble(String key, double value) {
    _prefs.setDouble('$_prefsPrefix$key', value);
  }

  double? getDouble(String key) {
    return _prefs.getDouble('$_prefsPrefix$key');
  }

  void setStringList(String key, List<String> value) {
    _prefs.setStringList('$_prefsPrefix$key', value);
  }

  List<String>? getStringList(String key) {
    return _prefs.getStringList('$_prefsPrefix$key');
  }

  Future<bool> remove(String key) async {
    return _prefs.remove('$_prefsPrefix$key');
  }

  Future<bool> clear() async {
    return _prefs.clear();
  }
}
