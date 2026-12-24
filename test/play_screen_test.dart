import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lalim/models.dart';
import 'package:lalim/screens/play_screen.dart';
import 'package:lalim/widgets/card_face.dart';

import 'helpers/pump_app.dart';

/// Text of the face-up card (only one side is built at a time).
String _faceUpText(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: find.byType(CardFace), matching: find.byType(Text)),
    )
    .data!;

Finder get _undo => find.widgetWithIcon(IconButton, Icons.undo);

bool _undoEnabled(WidgetTester tester) =>
    tester.widget<IconButton>(_undo).onPressed != null;

Future<void> _flip(WidgetTester tester) async {
  await tester.tap(find.byType(CardFace));
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('undo brings back the previous card face up', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);
    expect(_undoEnabled(tester), isFalse);

    await _flip(tester);
    final first = _faceUpText(tester);
    await _next(tester);
    expect(find.text('2 / 12'), findsOneWidget);
    final second = _faceUpText(tester);

    await tester.tap(_undo);
    await tester.pumpAndSettle();
    expect(find.text('1 / 12'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget, reason: 'comes back face up');
    expect(_faceUpText(tester), first);
    expect(_undoEnabled(tester), isFalse, reason: 'already on the first card');

    // The card that was undone comes up next again.
    await _next(tester);
    expect(find.text('2 / 12'), findsOneWidget);
    expect(_faceUpText(tester), second);
  });

  testWidgets('Next shows the next question face up', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    await _flip(tester);
    final first = _faceUpText(tester);
    await _next(tester);
    expect(find.text('2 / 12'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget, reason: 'already face up');
    expect(_faceUpText(tester), isNot(first));
  });

  testWidgets('a swipe also shows the next question face up', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    await _flip(tester);
    await tester.fling(find.byType(Dismissible), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('2 / 12'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget, reason: 'already face up');
  });

  testWidgets('undo goes back more than one card', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    await _flip(tester);
    final first = _faceUpText(tester);
    await _next(tester);
    await _next(tester);
    expect(find.text('3 / 12'), findsOneWidget);

    await tester.tap(_undo);
    await tester.pumpAndSettle();
    expect(find.text('2 / 12'), findsOneWidget);
    expect(_undoEnabled(tester), isTrue);
    await tester.tap(_undo);
    await tester.pumpAndSettle();
    expect(find.text('1 / 12'), findsOneWidget);
    expect(_faceUpText(tester), first);
  });

  testWidgets('undo also works after a swipe', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    await _flip(tester);
    final first = _faceUpText(tester);
    await tester.fling(find.byType(Dismissible), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('2 / 12'), findsOneWidget);

    await tester.tap(_undo);
    await tester.pumpAndSettle();
    expect(_faceUpText(tester), first);
  });
}
