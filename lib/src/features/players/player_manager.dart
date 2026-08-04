import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PlayerProfile {
  final String id;
  String name;

  PlayerProfile({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name,};
  factory PlayerProfile.fromJson(Map<String, dynamic> json) =>
      PlayerProfile(id: json['id'] as String, name: json['name'] as String,);
}

class PlayerManager {
  static const _key = 'noads_players';
  static const _statsKey = 'noads_player_stats';
  static const _favKey = 'noads_favorites';
  static PlayerManager? _instance;
  SharedPreferences? _prefs;
  List<PlayerProfile> _players = [];

  PlayerManager._();

  static Future<PlayerManager> init() async {
    _instance = PlayerManager._();
    _instance!._prefs = await SharedPreferences.getInstance();
    _instance!._load();
    return _instance!;
  }

  static PlayerManager get instance => _instance!;

  void _load() {
    final json = _prefs?.getString(_key);
    if (json != null) {
      _players = (jsonDecode(json) as List)
          .map((e) => PlayerProfile.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (_players.isEmpty) {
      _players.add(PlayerProfile(id: 'p1', name: 'Joueur 1'));
    }
  }

  Future<void> _save() async {
    await _prefs?.setString(_key, jsonEncode(_players.map((p) => p.toJson()).toList()));
  }

  List<PlayerProfile> get players => List.unmodifiable(_players);

  Set<String> get favorites {
    final json = _prefs?.getString(_favKey);
    if (json == null) return {};
    return (jsonDecode(json) as List).cast<String>().toSet();
  }

  Future<void> toggleFavorite(String gameId) async {
    final f = favorites;
    if (f.contains(gameId)) {
      f.remove(gameId);
    } else {
      f.add(gameId);
    }
    await _prefs?.setString(_favKey, jsonEncode(f.toList()));
  }

  bool isFavorite(String gameId) => favorites.contains(gameId);

  PlayerProfile add(String name) {
    final id = 'p${DateTime.now().millisecondsSinceEpoch}';
    final p = PlayerProfile(id: id, name: name);
    _players.add(p);
    _save();
    return p;
  }

  Future<void> remove(String id) async {
    _players.removeWhere((p) => p.id == id);
    if (_players.isEmpty) {
      _players.add(PlayerProfile(id: 'p1', name: 'Joueur 1'));
    }
    await _save();
  }

  Future<void> rename(String id, String newName) async {
    final p = _players.firstWhere((p) => p.id == id);
    p.name = newName;
    await _save();
  }

  PlayerProfile? getById(String id) {
    try { return _players.firstWhere((p) => p.id == id); }
    catch (_) { return null; }
  }

  // Player stats tracking
  Future<void> recordWin(String playerId, String gameId) async {
    final all = _loadStats();
    final key = '${playerId}_$gameId';
    final entry = all[key] ?? {'wins': 0, 'games': 0};
    entry['wins'] = (entry['wins'] as int) + 1;
    entry['games'] = (entry['games'] as int) + 1;
    all[key] = entry;
    await _saveStats(all);
  }

  Future<void> recordLoss(String playerId, String gameId) async {
    final all = _loadStats();
    final key = '${playerId}_$gameId';
    final entry = all[key] ?? {'wins': 0, 'games': 0};
    entry['games'] = (entry['games'] as int) + 1;
    all[key] = entry;
    await _saveStats(all);
  }

  Map<String, int> getPlayerTotalWins(String playerId) {
    final all = _loadStats();
    var total = 0;
    for (final entry in all.entries) {
      if (entry.key.startsWith('${playerId}_')) {
        total += (entry.value['wins'] as int?) ?? 0;
      }
    }
    return {'wins': total};
  }

  Map<String, Map<String, int>> getAllPlayerStats() {
    return _loadStats();
  }

  Map<String, Map<String, int>> _loadStats() {
    final json = _prefs?.getString(_statsKey);
    if (json == null) return {};
    return (jsonDecode(json) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as Map<String, dynamic>).map(
        (k2, v2) => MapEntry(k2, v2 as int),
      )),
    );
  }

  Future<void> _saveStats(Map<String, Map<String, int>> stats) async {
    await _prefs?.setString(_statsKey, jsonEncode(stats));
  }
}
