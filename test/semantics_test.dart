import 'package:flutter_test/flutter_test.dart';

import 'package:lalim/models.dart';
import 'package:lalim/screens/level_select_screen.dart';
import 'package:lalim/screens/mode_select_screen.dart';
import 'package:lalim/screens/play_screen.dart';
import 'package:lalim/widgets/card_face.dart';
import 'package:lalim/widgets/fit_text.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('next button advances without swiping', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    expect(find.bySemanticsLabel('Level 1 card'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.byType(CardFace));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 12'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tapping the right side of a face-up card goes to the next card',
      (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    await tester.tap(find.byType(CardFace));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);

    final card = tester.getRect(find.byType(CardFace));
    await tester.tapAt(card.centerLeft + const Offset(24, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 / 12'), findsOneWidget,
        reason: 'on the first card a tap on the left half does nothing');

    await tester.tapAt(card.centerRight - const Offset(24, 0));
    await tester.pumpAndSettle();

    expect(find.text('2 / 12'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget,
        reason: 'the next question shows straight away, face up');
    expect(find.text('Tap to flip'), findsNothing);
  });

  testWidgets(
      'tapping the left side goes back, and forward returns the same card',
      (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);
    String question() => tester.widget<FitText>(find.byType(FitText)).text;

    await tester.tap(find.byType(CardFace));
    await tester.pumpAndSettle();
    final first = question();

    final card = tester.getRect(find.byType(CardFace));
    final left = card.centerLeft + const Offset(24, 0);
    final right = card.centerRight - const Offset(24, 0);

    await tester.tapAt(right);
    await tester.pumpAndSettle();
    final second = question();
    expect(second, isNot(first));

    await tester.tapAt(left);
    await tester.pumpAndSettle();
    expect(find.text('1 / 12'), findsOneWidget);
    expect(find.text('Level 1 · Ice breakers'), findsOneWidget);
    expect(question(), first, reason: 'back shows the previous card, face up');

    await tester.tapAt(right);
    await tester.pumpAndSettle();
    expect(find.text('2 / 12'), findsOneWidget);
    expect(question(), second, reason: 'forward returns the card seen before');
    expect(find.text('Level 1 · Ice breakers'), findsNothing,
        reason: 'the level name shows on the first card only');

    await tester.tapAt(right);
    await tester.pumpAndSettle();
    expect(find.text('3 / 12'), findsOneWidget);
  });

  testWidgets('play screen meets tap target and label guidelines',
      (tester) async {
    final handle = tester.ensureSemantics();
    final state = await loadState(tester);
    await pumpApp(tester, PlayScreen(level: levels.first), state: state);

    // Front of the card.
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    // Back of the card, with Save and Next showing.
    await tester.tap(find.byType(CardFace));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('locked level is announced as locked', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await loadState(tester);
    await pumpApp(tester, const LevelSelectScreen(), state: state);

    expect(find.bySemanticsLabel(RegExp(r'^Level 2, .*, locked$')),
        findsOneWidget);
    expect(
        find.bySemanticsLabel(RegExp(r'^Level 1, .*cards$')), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('completed level is announced as completed', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await loadState(tester, prefs: {
      'completed_levels': ['1'],
    });
    await pumpApp(tester, const LevelSelectScreen(), state: state);

    expect(find.bySemanticsLabel(RegExp(r'^Level 1, .*, completed$')),
        findsOneWidget);
    handle.dispose();
  });

  testWidgets('selected mode is marked selected', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await loadState(tester);
    await pumpApp(tester, const ModeSelectScreen(), state: state);

    expect(
      tester.getSemantics(find.bySemanticsLabel(PlayMode.couples.label)),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(PlayMode.work.label)),
      isSemantics(isSelected: false, hint: 'Coming soon'),
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
