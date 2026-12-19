import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lalim/models.dart';
import 'package:lalim/screens/level_complete_screen.dart';
import 'package:lalim/screens/mode_select_screen.dart';
import 'package:lalim/screens/play_screen.dart';
import 'package:lalim/widgets/card_face.dart';
import 'package:lalim/widgets/level_pill.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('mode select fits at 2x text on 320x568', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, const ModeSelectScreen(), state: state, textScale: 2);
    expect(tester.takeException(), isNull);

    final last = find.text(PlayMode.values.last.label);
    // Build it lazily first, then bring it fully on screen.
    await tester.scrollUntilVisible(last, 100);
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
  });

  testWidgets('level complete buttons reachable at 2x text', (tester) async {
    final state = await loadState(tester);
    await pumpApp(
      tester,
      const Scaffold(body: Text('home')),
      state: state,
      textScale: 2,
    );
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(
            builder: (_) => LevelCompleteScreen(
              level: levels.first,
              cardsPlayed: 12,
              saved: 3,
            ),
          ),
        );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final takeBreak = find.text('Take a break');
    await tester.ensureVisible(takeBreak);
    await tester.pumpAndSettle();
    await tester.tap(takeBreak);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('card face scrolls a long question at 2x text', (tester) async {
    final state = await loadState(tester);
    final question = List.filled(60, 'malalim').join(' ');
    await pumpApp(
      tester,
      Scaffold(
        body: SizedBox(
          height: 300,
          child: CardFace(
            background: Colors.white,
            foreground: Colors.black,
            child: Text(question, style: const TextStyle(fontSize: 24)),
          ),
        ),
      ),
      state: state,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);

    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(CardFace),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('play footer has no overflow at 2x text', (tester) async {
    final state = await loadState(tester);
    await pumpApp(
      tester,
      PlayScreen(level: levels.first),
      state: state,
      textScale: 2,
    );
    expect(find.text('Tap to flip'), findsOneWidget);

    await tester.tap(find.byType(CardFace));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Save'), findsOneWidget);

    // Whether or not the buttons stack, Next stays at the right edge
    // (320 wide minus 20 padding).
    final next = tester.getRect(find.widgetWithText(TextButton, 'Next'));
    expect(next.right, closeTo(300, 1));

    // The scrollable face must not swallow the horizontal swipe.
    await tester.fling(
      find.byType(Dismissible),
      const Offset(-400, 0),
      1500,
    );
    await tester.pumpAndSettle();
    expect(find.text('2 / 12'), findsOneWidget);
  });

  testWidgets('level pill stays one line at 2x text', (tester) async {
    final state = await loadState(tester);
    const label = 'Level 3 · Getting deep, and then some more';
    await pumpApp(
      tester,
      const Scaffold(
        body: Center(
          child: SizedBox(
            width: 200,
            child: LevelPill(
              label: label,
              background: Colors.black,
              foreground: Colors.white,
            ),
          ),
        ),
      ),
      state: state,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);

    final text = tester.widget<Text>(find.text(label));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
  });
}
