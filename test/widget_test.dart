import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lalim/app_state.dart';
import 'package:lalim/main.dart';
import 'package:lalim/screens/level_select_screen.dart';
import 'package:lalim/screens/mode_select_screen.dart';

Future<void> _boot(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState();
  await tester.runAsync(state.load);
  await tester.pumpWidget(LalimApp(state: state));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch opens straight to mode select', (tester) async {
    await _boot(tester, {});
    expect(find.byType(ModeSelectScreen), findsOneWidget);
    expect(find.byType(LevelSelectScreen), findsNothing);
  });

  testWidgets('returning player opens on levels, back goes to modes',
      (tester) async {
    await _boot(tester, {'mode': 'barkada'});
    expect(find.byType(LevelSelectScreen), findsOneWidget);
    expect(find.text('Barkada'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ModeSelectScreen), findsOneWidget);
  });
}
