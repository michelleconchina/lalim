import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lalim/app_state.dart';
import 'package:lalim/main.dart';
import 'package:lalim/screens/mode_select_screen.dart';

void main() {
  testWidgets('app boots to splash, then moves to mode select', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await tester.runAsync(state.load);

    await tester.pumpWidget(LalimApp(state: state));
    expect(find.text('Lalim'), findsOneWidget);

    // Splash waits 1400 ms, then fades over 400 ms.
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.byType(ModeSelectScreen), findsOneWidget);
  });
}
