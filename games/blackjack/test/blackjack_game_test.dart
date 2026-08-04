import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_blackjack/src/blackjack_game.dart';
import 'package:game_blackjack/src/blackjack_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_engine/wallet_engine.dart';

void main() {
  group('BlackjackGame', () {
    late BlackjackGame game;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'noads_wallet_balance': 100,
        'noads_wallet_total_earned': 0,
      });
      await Wallet.instance.initialize();
      game = BlackjackGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state and betting phase', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      final state = game.state as BlackjackState;
      expect(state.phase, BlackjackPhase.betting);
      expect(state.playerHand, isEmpty);
      expect(state.bet, 0);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('bet enters player turn', () async {
      game.start();
      await game.placeBet(10);
      final state = game.state as BlackjackState;
      expect(
        state.phase,
        anyOf(
          BlackjackPhase.playerTurn,
          BlackjackPhase.dealerTurn,
          BlackjackPhase.roundOver,
        ),
      );
    });

    test('cannot hit in betting phase', () {
      game.start();
      game.hit();
      final state = game.state as BlackjackState;
      expect(state.playerHand, isEmpty);
    });

    test('save and load', () async {
      game.start();
      await game.placeBet(10);
      final save = await game.save();
      final newGame = BlackjackGame();
      newGame.init();
      await newGame.load(save);
      expect((newGame.state as BlackjackState).bet, save.data['bet']);
      newGame.dispose();
    });

    test('hand score calculation', () {
      final hand = [
        const BlackjackCard(suit: '♠', rank: 'K', value: 10),
        const BlackjackCard(suit: '♥', rank: 'A', value: 11),
      ];
      expect(BlackjackState.handScore(hand), 21);
    });

    test('hand score with multiple aces adjust', () {
      final hand = [
        const BlackjackCard(suit: '♠', rank: 'A', value: 11),
        const BlackjackCard(suit: '♥', rank: 'A', value: 11),
        const BlackjackCard(suit: '♦', rank: '9', value: 9),
      ];
      expect(BlackjackState.handScore(hand), 21);
    });
  });
}
