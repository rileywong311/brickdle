import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legodle_app/backend/key_value_store.dart';
import 'package:legodle_app/backend/storage_manager.dart';
import 'package:legodle_app/models/lego_set.dart';
import 'package:legodle_app/models/price_rules.dart';
import 'package:legodle_app/providers/game_provider.dart';
import 'package:legodle_app/styles.dart';

/// Upstream now logs a game_won event; tests have no Firebase app.
class _NoopAnalytics extends Fake implements FirebaseAnalytics {
  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {}
}

LegoSet setWith(double price) => LegoSet(
    number: '1-1', theme: 'T', subtheme: '', name: 'N',
    pieces: 500, price: price, year: 2020);

void main() {
  group('tolerance table', () {
    // guess, price (cents), wins
    final cases = <List<Object>>[
      [3000, 2999, true], // 30 vs 29.99
      [3150, 2999, false], // 31.50 vs 29.99
      [10150, 9999, true], // 101.50 vs 99.99
      [10250, 9999, false], // 102.50 vs 99.99
      [50900, 49999, true], // 509 vs 499.99
      [51100, 49999, false], // 511 vs 499.99
      [84000, 84999, true], // 840 vs 849.99
      [83900, 84999, false],
      [2999, 2999, true],
      [3099, 2999, true], // exactly $1 away
      [3100, 2999, false],
    ];
    for (final c in cases) {
      test('guess ${c[0]} of ${c[1]} -> ${c[2]}', () {
        expect(isWinningPriceGuess(c[0] as int, c[1] as int), c[2]);
      });
    }
  });

  group('input and display', () {
    test('parse dollars to cents', () {
      expect(parseDollarsToCents('29.99'), 2999);
      expect(parseDollarsToCents('30'), 3000);
      expect(parseDollarsToCents('.5'), 50);
      expect(parseDollarsToCents('0'), isNull);
      expect(parseDollarsToCents(''), isNull);
      expect(parseDollarsToCents('abc'), isNull);
    });
    test('format cents', () {
      expect(formatCents(2999), '\$29.99');
      expect(formatCents(5), '\$0.05');
      expect(formatCents(100000), '\$1000.00');
    });
    test('price tiles reuse the piece bands', () {
      final p = GameProvider()..legoSets.add(setWith(100));
      p.setPriceMode(true);
      p.addPriceGuess(9000); // 10% off exactly -> orange
      p.addPriceGuess(5000); // red
      p.addPriceGuess(9600); // yellow
      expect(p.guesses.map((g) => g.color).toList(),
          [Styles.yellow, Styles.red, Styles.orange]);
    });
  });

  group('state', () {
    setUp(() => StorageManager.store = MemoryStore());

    test('winning replaces the guess with the exact price', () {
      final p = GameProvider()..legoSets.add(setWith(29.99));
      p.setPriceMode(true);
      p.addPriceGuess(3000);
      expect(p.hasWon, isTrue);
      expect(p.guesses.first.value, 2999);
      p.addPriceGuess(1000); // ignored after the win
      expect(p.guesses.length, 1);
    });
    test('price mode saves under its own keys only', () {
      final p = GameProvider()..legoSets.add(setWith(29.99));
      p.setPriceMode(true);
      p.addPriceGuess(1000);
      expect(StorageManager.store.get('price_guesses'), '1000');
      expect(StorageManager.store.get('price_num'), '1');
      expect(StorageManager.store.get('price_date'), isNotNull);
      expect(StorageManager.store.get('guesses'), isNull);
      expect(StorageManager.store.get('num'), isNull);
      expect(StorageManager.store.get('mode'), isNull);
    });
    test('price state survives a reload the same day', () {
      final a = GameProvider()..legoSets.add(setWith(29.99));
      a.setPriceMode(true);
      a.addPriceGuess(1000);
      final b = GameProvider()..legoSets.add(setWith(29.99));
      b.setPriceMode(true);
      expect(b.guesses.map((g) => g.value).toList(), [1000]);
    });
    test('another day starts empty', () {
      StorageManager.savePriceState(
          DateTime.now().subtract(const Duration(days: 2)), []);
      StorageManager.store.set('price_guesses', '500');
      final p = GameProvider()..legoSets.add(setWith(10));
      p.setPriceMode(true);
      expect(p.guesses, isEmpty);
    });
    test('zero-price day: price mode unavailable', () {
      final p = GameProvider()..legoSets.add(setWith(0));
      expect(p.priceAvailable, isFalse);
      p.setPriceMode(true);
      expect(p.priceMode, isFalse);
    });
    testWidgets('switching modes keeps both states', (tester) async {
      final p = GameProvider()..legoSets.add(setWith(29.99));
      late BuildContext ctx;
      await tester.pumpWidget(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }));
      p.startGame(ctx);
      p.addGuess(100);
      p.addGuess(200);
      expect(p.numOfGuesses, 2);
      p.setPriceMode(true);
      expect(p.numOfGuesses, 0);
      p.addPriceGuess(1000);
      expect(p.numOfGuesses, 1);
      p.setPriceMode(false);
      expect(p.numOfGuesses, 2);
      expect(p.guesses.map((g) => g.value).toList(), [200, 100]);
      p.setPriceMode(true);
      expect(p.guesses.map((g) => g.value).toList(), [1000]);
      expect(StorageManager.store.get('guesses'), '200 100');
    });
    testWidgets('daily won shows the button condition', (tester) async {
      GameProvider.analytics = _NoopAnalytics();
      final p = GameProvider()..legoSets.add(setWith(29.99));
      late BuildContext ctx;
      await tester.pumpWidget(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }));
      p.startGame(ctx);
      expect(p.dailyWon, isFalse);
      p.addGuess(500);
      expect(p.dailyWon, isTrue);
      expect(p.canShare, isTrue);
      p.setPriceMode(true);
      expect(p.dailyWon, isFalse);
      expect(p.canShare, isFalse);
    });
  });
}
