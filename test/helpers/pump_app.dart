import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lalim/app_state.dart';
import 'package:lalim/theme.dart';

/// Small phone (iPhone SE 1st gen) in logical pixels: the worst case.
const smallPhone = Size(320, 568);

/// Loads a real [AppState] backed by mock prefs and the bundled deck.
Future<AppState> loadState(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState();
  await tester.runAsync(state.load);
  return state;
}

/// Pumps [home] inside [AppScope] and [MaterialApp] on a [size] surface
/// with the given text scale.
Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  required AppState state,
  double textScale = 1,
  Size size = smallPhone,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AppScope(
      state: state,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
}
