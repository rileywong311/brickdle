import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legodle_app/backend/key_value_store.dart';
import 'package:legodle_app/backend/storage_manager.dart';
import 'package:legodle_app/models/guess.dart';
import 'package:legodle_app/models/lego_set.dart';
import 'package:legodle_app/providers/game_provider.dart';
import 'package:legodle_app/styles.dart';
import 'package:provider/provider.dart';

List<LegoSet> loadCsv() {
  // Same naive parse as GameProvider.getAndSetLegoSets.
  final rows = File('assets/data/filtered_data.csv').readAsStringSync().split('\n');
  rows.removeAt(0);
  rows.removeLast();
  return rows.map((e) => LegoSet.fromList(e.split(','))).toList();
}

void main() {
  group('CSV', () {
    final sets = loadCsv();
    test('every row parses and has sane values', () {
      expect(sets, isNotEmpty);
      for (final s in sets) {
        expect(s.pieces, greaterThan(0), reason: s.number);
        expect(s.price, greaterThanOrEqualTo(0), reason: s.number);
        expect(s.name, isNotEmpty);
      }
    });
    test('first row is the first puzzle', () {
      expect(sets.first.number, isNotEmpty);
    });
    test('a whole-number pieces value parses to int', () {
      final s = LegoSet.fromList(['1-1', 'T', '', 'N', '250.0', '19.99', '2020']);
      expect(s.pieces, 250);
      expect(s.price, 19.99);
      expect(s.hasSubtheme, isFalse);
    });
  });

  group('Guess colours and arrows', () {
    // value, correct, colour, icon
    final cases = <List<Object>>[
      [500, 500, Styles.green, Icons.check],
      [499, 500, Styles.yellow, Icons.arrow_upward],
      [451, 500, Styles.yellow, Icons.arrow_upward],
      [450, 500, Styles.orange, Icons.arrow_upward], // 10% is not under 10%
      [376, 500, Styles.orange, Icons.arrow_upward],
      [375, 500, Styles.red, Icons.arrow_upward], // 25% is not under 25%
      [1, 500, Styles.red, Icons.arrow_upward],
      [501, 500, Styles.yellow, Icons.arrow_downward],
      [549, 500, Styles.yellow, Icons.arrow_downward],
      [550, 500, Styles.orange, Icons.arrow_downward],
      [624, 500, Styles.orange, Icons.arrow_downward],
      [625, 500, Styles.red, Icons.arrow_downward],
      [5000, 500, Styles.red, Icons.arrow_downward],
    ];
    for (final c in cases) {
      test('guess ${c[0]} of ${c[1]}', () {
        final g = Guess(value: c[0] as int, correctValue: c[1] as int);
        expect(g.color, c[2]);
        expect(g.icon, c[3]);
      });
    }
    test('emoji and distance', () {
      final g = Guess(value: 400, correctValue: 500);
      expect(g.colorEmoji, '🟧');
      expect(g.directionEmoji, '⬆️');
      expect(g.difference, 100);
      expect(g.distance, 100);
      expect(Guess(value: 9, correctValue: 9).directionEmoji, '✅');
    });
  });

  group('win threshold', () {
    test('small sets win within 3', () {
      expect(GameProvider.isWinningGuess(97, 100), isTrue);
      expect(GameProvider.isWinningGuess(96, 100), isFalse);
      expect(GameProvider.isWinningGuess(103, 100), isTrue);
      expect(GameProvider.isWinningGuess(104, 100), isFalse);
    });
    test('mid sets win within 1%', () {
      expect(GameProvider.isWinningGuess(1980, 2000), isTrue);
      expect(GameProvider.isWinningGuess(1979, 2000), isFalse);
    });
    test('large sets cap at 25', () {
      expect(GameProvider.isWinningGuess(9975, 10000), isTrue);
      expect(GameProvider.isWinningGuess(9974, 10000), isFalse);
      expect(GameProvider.isWinningGuess(10025, 10000), isTrue);
    });
  });

  group('daily index', () {
    final n = loadCsv().length;
    test('epoch is the first row', () {
      expect(GameProvider.daysAway(DateTime(2024, 3, 11)) % n, 0);
    });
    test('2026-12-19 is day 1013, CSV row 1014 (1-based)', () {
      final d = GameProvider.daysAway(DateTime(2026, 12, 19, 12));
      expect(d, 1013);
      expect(d % n + 1, 1014);
    });
    test('wraps at the last row', () {
      expect((n - 1) % n, n - 1);
      expect(n % n, 0);
    });
    test('the next day is the next row', () {
      expect(GameProvider.daysAway(DateTime(2026, 12, 20, 12)), 1014);
    });
  });

  group('saved state', () {
    setUp(() => StorageManager.store = MemoryStore());
    test('missing mode does not crash', () {
      expect(StorageManager.getLastMode(), 0);
    });
    test('scalar values round trip', () {
      StorageManager.saveLastMode(1);
      StorageManager.saveCurrentLegoSetIndex(42);
      StorageManager.saveNumOfGuesses(3);
      StorageManager.saveLastPlayedDate(DateTime(2026, 12, 19));
      expect(StorageManager.getLastMode(), 1);
      expect(StorageManager.getCurrentLegoSetIndex(), 42);
      expect(StorageManager.getNumOfGuesses(), 3);
      expect(StorageManager.getLastPlayedDate(), DateTime(2026, 12, 19));
    });
    test('no date saved gives null', () {
      expect(StorageManager.getLastPlayedDate(), isNull);
    });
    test('storage keys are unchanged', () {
      StorageManager.saveLastMode(0);
      StorageManager.saveNumOfGuesses(2);
      StorageManager.saveLastPlayedDate(DateTime(2026, 1, 2));
      expect(StorageManager.store.get('mode'), '0');
      expect(StorageManager.store.get('num'), '2');
      expect(StorageManager.store.get('date'), '1 2 2026');
    });
    test('reset clears guesses and count', () {
      StorageManager.saveNumOfGuesses(5);
      StorageManager.reset();
      expect(StorageManager.getNumOfGuesses(), 0);
      expect(StorageManager.store.get('guesses'), '');
    });
    testWidgets('guesses save as space-separated values', (tester) async {
      final provider = GameProvider();
      await tester.runAsync(() async {
        provider.legoSets.add(LegoSet(
            number: '1-1', theme: 'T', subtheme: '', name: 'N',
            pieces: 500, price: 10, year: 2020));
      });
      late BuildContext ctx;
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: provider,
        child: Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        }),
      ));
      expect(StorageManager.getGuesses(ctx), isEmpty);
      StorageManager.saveGuesses([
        Guess(value: 300, correctValue: 500),
        Guess(value: 450, correctValue: 500),
      ]);
      expect(StorageManager.store.get('guesses'), '300 450');
    });
  });
}
