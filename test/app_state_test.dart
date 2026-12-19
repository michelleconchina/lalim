import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lalim/app_state.dart';
import 'package:lalim/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('load skips corrupt completed levels instead of throwing', () async {
    SharedPreferences.setMockInitialValues({
      'completed_levels': ['1', 'oops', '2'],
    });
    final state = AppState();
    await state.load();

    expect(state.isCompleted(1), isTrue);
    expect(state.isCompleted(2), isTrue);
    expect(state.isUnlocked(3), isTrue);
  });

  test('load falls back to defaults when stored types are wrong', () async {
    SharedPreferences.setMockInitialValues({
      'mode': 42,
      'completed_levels': 'not a list',
    });
    final state = AppState();
    await state.load();

    expect(state.mode, PlayMode.couples);
    expect(state.isCompleted(1), isFalse);
  });

  test('one corrupt key does not wipe the others', () async {
    SharedPreferences.setMockInitialValues({
      'mode': 'barkada',
      'completed_levels': ['1', '2'],
      'saved_cards': 'not a list',
    });
    final state = AppState();
    await state.load();

    expect(state.mode, PlayMode.barkada);
    expect(state.isCompleted(1), isTrue);
    expect(state.isCompleted(2), isTrue);
    expect(state.savedCards, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('saved_cards'), isFalse);
    expect(prefs.getStringList('completed_levels'), ['1', '2']);
  });

  test('hasChosenMode tracks whether a mode was ever picked', () async {
    SharedPreferences.setMockInitialValues({});
    final fresh = AppState();
    await fresh.load();
    expect(fresh.hasChosenMode, isFalse);
    fresh.setMode(PlayMode.family);
    expect(fresh.hasChosenMode, isTrue);

    SharedPreferences.setMockInitialValues({'mode': 'family'});
    final returning = AppState();
    await returning.load();
    expect(returning.hasChosenMode, isTrue);
  });
}
