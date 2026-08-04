import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wave_generator.dart';

class SoundManager {
  static const _soundKey = 'noads_sound_enabled';
  static SoundManager? _instance;
  static bool _enabled = true;
  final Map<String, AudioPlayer> _players = {};
  final Map<String, Uint8List> _cache = {};

  SoundManager._();

  static Future<SoundManager> init() async {
    _instance = SoundManager._();
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_soundKey) ?? true;
    _instance!._generateSounds();
    return _instance!;
  }

  static SoundManager get instance => _instance!;
  static bool get enabled => _enabled;

  static Future<void> setEnabled(bool v) async {
    _enabled = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, v);
  }

  void _generateSounds() {
    _cache['click'] = WaveGenerator.generate(800, 50, volume: 0.2);
    _cache['eat'] = WaveGenerator.generateChirp(400, 1200, 100, volume: 0.25);
    _cache['die'] = WaveGenerator.generateChord([200, 150], 400, volume: 0.3);
    _cache['drop'] = WaveGenerator.generate(120, 150, volume: 0.2);
    _cache['clear'] = WaveGenerator.generateChirp(400, 1200, 200, volume: 0.25);
    _cache['merge'] = WaveGenerator.generateChirp(600, 1600, 150, volume: 0.15);
    _cache['card'] = WaveGenerator.generate(1000, 30, volume: 0.15);
    _cache['chip'] = WaveGenerator.generate(2000, 40, volume: 0.2);
    _cache['win'] = WaveGenerator.generateChord([523, 659, 784], 500, volume: 0.2);
    _cache['lose'] = WaveGenerator.generateChord([300, 250], 600, volume: 0.25);
    _cache['spin'] = WaveGenerator.generateChirp(100, 800, 300, volume: 0.15);
    _cache['line'] = WaveGenerator.generateChirp(400, 1600, 300, volume: 0.2);
    _cache['rotate'] = WaveGenerator.generate(500, 30, volume: 0.15);
  }

  void _play(String key) {
    if (!_enabled) return;
    final data = _cache[key];
    if (data == null) return;
    final player = _players[key] ?? AudioPlayer();
    _players[key] = player;
    player.play(BytesSource(data));
    HapticFeedback.lightImpact();
  }

  void click() => _play('click');
  void eat() { _play('eat'); HapticFeedback.mediumImpact(); }
  void die() => _play('die');
  void drop() => _play('drop');
  void clear() => _play('clear');
  void merge() { _play('merge'); HapticFeedback.lightImpact(); }
  void card() => _play('card');
  void chip() => _play('chip');
  void winSound() => _play('win');
  void loseSound() => _play('lose');
  void spin() => _play('spin');
  void lineClear() { _play('line'); HapticFeedback.heavyImpact(); }
  void rotate() => _play('rotate');
}
