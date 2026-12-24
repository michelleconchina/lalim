import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lalim/models.dart';
import 'package:lalim/widgets/card_face.dart';
import 'package:lalim/widgets/fit_text.dart';

const _style = TextStyle(fontSize: 24, height: 1.35, fontWeight: FontWeight.w500);

Widget _card(String text, {double textScale = 1, Size size = const Size(320, 420)}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Center(child: FitText(text, style: _style)),
            ),
          ),
        ),
      ),
    ),
  );
}

double _fontSizeOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.fontSize!;

void main() {
  late List<String> allTexts;

  setUpAll(() {
    final raw = File('assets/decks/core.json').readAsStringSync();
    final deck = Deck.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    allTexts = [
      ...deck.cards.map((c) => c.text),
      ...deck.wildcards.map((w) => w.text),
    ];
  });

  testWidgets('short text keeps its full size', (tester) async {
    await tester.pumpWidget(_card('Kape or tsaa?'));
    expect(_fontSizeOf(tester, 'Kape or tsaa?'), 24);
    expect(find.byType(SingleChildScrollView), findsNothing);
  });

  testWidgets('long text shrinks to fit instead of overflowing',
      (tester) async {
    final longest = allTexts.reduce((a, b) => a.length >= b.length ? a : b);
    await tester.pumpWidget(_card(longest, size: const Size(300, 260)));
    expect(tester.takeException(), isNull);
    expect(_fontSizeOf(tester, longest), lessThan(24));
  });

  testWidgets('every card fits a small phone card at 2x text size',
      (tester) async {
    for (final text in allTexts) {
      await tester.pumpWidget(
          _card(text, textScale: 2, size: const Size(320, 420)));
      expect(tester.takeException(), isNull, reason: text);
    }
  });

  testWidgets('text that cannot fit at the minimum size scrolls',
      (tester) async {
    final huge = List.filled(60, 'Kumusta ka talaga?').join(' ');
    await tester.pumpWidget(_card(huge, size: const Size(300, 260)));
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(_fontSizeOf(tester, huge), 15);
  });

  testWidgets('inside a CardFace, long text shrinks before the face scrolls',
      (tester) async {
    final longest = allTexts.reduce((a, b) => a.length >= b.length ? a : b);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            height: 260,
            child: CardFace(
              background: Colors.white,
              foreground: Colors.black,
              child: FitText(longest, style: _style),
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(_fontSizeOf(tester, longest), lessThan(24));
    final textBox = tester.getSize(find.text(longest));
    expect(textBox.height, lessThanOrEqualTo(260 - 28 * 2));
  });
}
