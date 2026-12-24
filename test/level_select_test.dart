import 'package:flutter_test/flutter_test.dart';

import 'package:lalim/screens/level_select_screen.dart';
import 'package:lalim/screens/play_screen.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('locked level asks before skipping ahead', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, const LevelSelectScreen(), state: state);

    await tester.tap(find.text('Confessions'));
    await tester.pumpAndSettle();
    expect(find.text('Skip ahead to Level 2?'), findsOneWidget);

    await tester.tap(find.text('Not yet'));
    await tester.pumpAndSettle();
    expect(find.text('Skip ahead to Level 2?'), findsNothing);
    expect(find.byType(PlayScreen), findsNothing);

    await tester.tap(find.text('Confessions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip ahead'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayScreen), findsOneWidget);
    expect(find.text('Level 2 · Confessions'), findsOneWidget);
  });

  testWidgets('unlocked level opens without asking', (tester) async {
    final state = await loadState(tester);
    await pumpApp(tester, const LevelSelectScreen(), state: state);

    await tester.tap(find.text('Ice breakers'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayScreen), findsOneWidget);
  });
}
