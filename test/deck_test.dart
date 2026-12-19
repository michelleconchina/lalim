import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lalim/models.dart';

void main() {
  late Deck deck;

  setUpAll(() {
    final raw = File('assets/decks/core.json').readAsStringSync();
    deck = Deck.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  });

  test('card ids are unique', () {
    final ids = [...deck.cards.map((c) => c.id), ...deck.wildcards.map((w) => w.id)];
    expect(ids.toSet().length, ids.length);
  });

  test('every level has enough cards for a round in every mode', () {
    for (final mode in PlayMode.values.where((m) => !m.locked)) {
      for (final level in levels) {
        expect(deck.forLevel(level.number, mode).length,
            greaterThanOrEqualTo(12),
            reason: '${mode.name} level ${level.number}');
      }
    }
  });

  test('mode-tagged cards only show in their modes', () {
    final couplesOnly = deck.byId('l1-16')!;
    expect(couplesOnly.fits(PlayMode.couples), isTrue);
    expect(couplesOnly.fits(PlayMode.family), isFalse);
  });
}
