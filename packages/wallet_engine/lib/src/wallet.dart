import 'package:shared_preferences/shared_preferences.dart';

class Wallet {
  static Wallet? _instance;
  static const _balanceKey = 'noads_wallet_balance';
  static const _totalEarnedKey = 'noads_wallet_total_earned';

  static Wallet get instance {
    _instance ??= Wallet._();
    return _instance!;
  }

  SharedPreferences? _prefs;
  int _balance = 0;
  int _totalEarned = 0;

  Wallet._();

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _balance = _prefs!.getInt(_balanceKey) ?? 100;
    _totalEarned = _prefs!.getInt(_totalEarnedKey) ?? 0;
  }

  int get balance => _balance;
  int get totalEarned => _totalEarned;

  Future<int> earn(int amount) async {
    _balance += amount;
    _totalEarned += amount;
    await _save();
    return _balance;
  }

  Future<int> spend(int amount) async {
    if (amount > _balance) return -1;
    _balance -= amount;
    await _save();
    return _balance;
  }

  Future<void> _save() async {
    await _prefs?.setInt(_balanceKey, _balance);
    await _prefs?.setInt(_totalEarnedKey, _totalEarned);
  }
}
