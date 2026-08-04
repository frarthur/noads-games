import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SaveManager {
  static const _prefix = 'noads_save_';
  static SaveManager? _instance;
  SharedPreferences? _prefs;

  SaveManager._();

  static Future<SaveManager> init() async {
    _instance = SaveManager._();
    _instance!._prefs = await SharedPreferences.getInstance();
    return _instance!;
  }

  static SaveManager get instance => _instance!;

  String _key(String gameId, String difficulty) =>
      '$_prefix${gameId}_$difficulty';

  Future<void> save(String gameId, String difficulty, Map<String, dynamic> data) async {
    final json = jsonEncode(data);
    await _prefs?.setString(_key(gameId, difficulty), json);
  }

  Map<String, dynamic>? load(String gameId, String difficulty) {
    final json = _prefs?.getString(_key(gameId, difficulty));
    if (json == null) return null;
    return jsonDecode(json) as Map<String, dynamic>;
  }

  Future<void> delete(String gameId, String difficulty) async {
    await _prefs?.remove(_key(gameId, difficulty));
  }

  bool hasSave(String gameId, String difficulty) {
    return _prefs?.containsKey(_key(gameId, difficulty)) ?? false;
  }

  String? getSaveDifficulty(String gameId) {
    final prefix = '${_prefix}${gameId}_';
    for (final key in _prefs?.getKeys() ?? <String>{}) {
      if (key.startsWith(prefix)) {
        return key.substring(prefix.length);
      }
    }
    return null;
  }

  bool hasAnySave(String gameId) => getSaveDifficulty(gameId) != null;

  Future<void> deleteAnySave(String gameId) async {
    final diff = getSaveDifficulty(gameId);
    if (diff != null) await delete(gameId, diff);
  }
}
