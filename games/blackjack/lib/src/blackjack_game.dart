import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';
import 'package:sound_engine/sound_engine.dart';

import 'blackjack_state.dart';

class BlackjackGame extends GameInstance {
  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  final List<BlackjackCard> _playerHand = [];
  final List<BlackjackCard> _dealerHand = [];
  List<BlackjackCard> _deck = [];
  int _bet = 0;
  BlackjackPhase _phase = BlackjackPhase.betting;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  static const _suits = ['♠', '♥', '♦', '♣'];
  static const _ranks = [
    'A',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    'J',
    'Q',
    'K',
  ];

  @override
  late BlackjackState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initDeck() {
    _deck = [];
    for (final suit in _suits) {
      for (final rank in _ranks) {
        var value = int.tryParse(rank) ?? 10;
        if (rank == 'A') value = 11;
        _deck.add(BlackjackCard(suit: suit, rank: rank, value: value));
      }
    }
    _deck.shuffle(_random);
  }

  BlackjackCard _drawCard() => _deck.removeAt(0);

  @override
  void init() {
    _playerHand.clear();
    _dealerHand.clear();
    _deck = [];
    _bet = 0;
    _phase = BlackjackPhase.betting;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    init();
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
  }

  @override
  void pause() {
    _tickElapsed();
    _pauseTime = DateTime.now();
    _updateState(GameStatus.paused);
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    _updateState(GameStatus.playing);
  }

  @override
  void dispose() {
    _stateController.close();
  }

  Future<bool> placeBet(int amount) async {
    if (_phase != BlackjackPhase.betting) return false;
    final newBalance = await Wallet.instance.spend(amount);
    if (newBalance < 0) return false;
    _bet = amount;
    _initDeck();
    _playerHand.clear();
    _dealerHand.clear();
    _playerHand.add(_drawCard());
    _dealerHand.add(_drawCard());
    _playerHand.add(_drawCard());
    _dealerHand.add(_drawCard());
    SoundManager.instance.card();
    _phase = BlackjackPhase.playerTurn;

    if (BlackjackState.handScore(_playerHand) == 21) {
      _resolveDealer();
    } else {
      _updateState(GameStatus.playing);
    }
    return true;
  }

  void hit() {
    if (_phase != BlackjackPhase.playerTurn) return;
    _playerHand.add(_drawCard());
    if (BlackjackState.handScore(_playerHand) > 21) {
      _resolveLoss();
    } else {
      _updateState(GameStatus.playing);
    }
  }

  void stand() {
    if (_phase != BlackjackPhase.playerTurn) return;
    _resolveDealer();
  }

  Future<void> doubleDown() async {
    if (_phase != BlackjackPhase.playerTurn) return;
    if (_playerHand.length != 2) return;
    final currentBalance = Wallet.instance.balance;
    if (currentBalance < _bet) return;
    final newBalance = await Wallet.instance.spend(_bet);
    if (newBalance < 0) return;
    _bet *= 2;
    _playerHand.add(_drawCard());
    if (BlackjackState.handScore(_playerHand) > 21) {
      _resolveLoss();
    } else {
      _resolveDealer();
    }
  }

  void _resolveDealer() {
    _phase = BlackjackPhase.dealerTurn;
    _updateState(GameStatus.playing);
    Future.delayed(const Duration(milliseconds: 500), () {
      while (BlackjackState.handScore(_dealerHand) < 17) {
        _dealerHand.add(_drawCard());
      }
      final pScore = BlackjackState.handScore(_playerHand);
      final dScore = BlackjackState.handScore(_dealerHand);
      final isBlackjack = pScore == 21 && _playerHand.length == 2;

      if (dScore > 21) {
        _resolveWin(isBlackjack);
      } else if (pScore > dScore) {
        _resolveWin(isBlackjack);
      } else if (pScore < dScore) {
        _resolveLoss();
      } else {
        _resolvePush();
      }
    });
  }

  void _resolveWin(bool isBlackjack) {
    SoundManager.instance.winSound();
    final winnings = isBlackjack ? (_bet * 2.5).round() : _bet * 2;
    Wallet.instance.earn(winnings);
    _phase = BlackjackPhase.roundOver;
    _updateState(
      GameStatus.playing,
      message: isBlackjack ? 'Blackjack ! +$winnings' : 'Victoire ! +$winnings',
    );
  }

  void _resolveLoss() {
    SoundManager.instance.loseSound();
    _phase = BlackjackPhase.roundOver;
    _updateState(GameStatus.playing, message: 'Perdu ! -$_bet');
  }

  void _resolvePush() {
    Wallet.instance.earn(_bet);
    _phase = BlackjackPhase.roundOver;
    _updateState(GameStatus.playing, message: 'Égalité. Mise remboursée.');
  }

  void newRound() {
    _bet = 0;
    _phase = BlackjackPhase.betting;
    _updateState(GameStatus.playing);
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status, {String? message}) {
    _tickElapsed();
    state = BlackjackState(
      status: status,
      score: Wallet.instance.balance,
      elapsedTime: _accumulatedTime,
      playerHand: List.from(_playerHand),
      dealerHand: List.from(_dealerHand),
      bet: _bet,
      balance: Wallet.instance.balance,
      phase: _phase,
      dealerSecondCardHidden: _phase == BlackjackPhase.playerTurn,
      resultMessage: message,
    );
    _stateController.add(state);
  }

  int _calculateScore() => Wallet.instance.balance;

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'blackjack',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'playerHand': _playerHand.map((c) => c.toJson()).toList(),
        'dealerHand': _dealerHand.map((c) => c.toJson()).toList(),
        'bet': _bet,
        'balance': Wallet.instance.balance,
        'phase': _phase.index,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _playerHand
      ..clear()
      ..addAll(
        (json['playerHand'] as List).map(
          (c) => BlackjackCard.fromJson(c as Map<String, dynamic>),
        ),
      );
    _dealerHand
      ..clear()
      ..addAll(
        (json['dealerHand'] as List).map(
          (c) => BlackjackCard.fromJson(c as Map<String, dynamic>),
        ),
      );
    _bet = json['bet'] as int;
    _phase = BlackjackPhase.values[json['phase'] as int];
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
