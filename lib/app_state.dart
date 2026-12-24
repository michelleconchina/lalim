import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  static const _modeKey = 'mode';
  static const _completedKey = 'completed_levels';
  static const _savedKey = 'saved_cards';

  late final SharedPreferences _prefs;
  late final Deck deck;

  PlayMode _mode = PlayMode.couples;
  bool _hasChosenMode = false;
  final Set<int> _completed = {};
  final List<String> _saved = [];

  PlayMode get mode => _mode;

  /// Whether the player has ever picked a mode. Returning players skip the
  /// mode picker and open straight on the level list.
  bool get hasChosenMode => _hasChosenMode;
  List<GameCard> get savedCards =>
      _saved.map(deck.byId).whereType<GameCard>().toList();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = await rootBundle.loadString('assets/decks/core.json');
    deck = Deck.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    // Stored values may be corrupt or of an unexpected type; never let that
    // stop the app from starting. Each key is restored on its own, so one bad
    // value resets (and removes) only that key, never the others.
    _restore(_modeKey, () {
      final modeName = _prefs.getString(_modeKey);
      final stored = PlayMode.values.asNameMap()[modeName];
      if (stored != null) {
        _mode = stored;
        _hasChosenMode = true;
      }
    }, onError: () => _mode = PlayMode.couples);
    _restore(_completedKey, () {
      _completed.addAll(
        (_prefs.getStringList(_completedKey) ?? const [])
            .map(int.tryParse)
            .whereType<int>(),
      );
    }, onError: _completed.clear);
    _restore(_savedKey, () {
      _saved.addAll(_prefs.getStringList(_savedKey) ?? const []);
    }, onError: _saved.clear);
  }

  void _restore(String key, void Function() read,
      {required void Function() onError}) {
    try {
      read();
    } catch (_) {
      onError();
      _prefs.remove(key);
    }
  }

  void setMode(PlayMode mode) {
    _mode = mode;
    _hasChosenMode = true;
    _prefs.setString(_modeKey, mode.name);
    notifyListeners();
  }

  bool isUnlocked(int level) => level == 1 || _completed.contains(level - 1);
  bool isCompleted(int level) => _completed.contains(level);

  void completeLevel(int level) {
    if (_completed.add(level)) {
      _prefs.setStringList(
        _completedKey,
        _completed.map((l) => '$l').toList(),
      );
      notifyListeners();
    }
  }

  bool isSaved(String id) => _saved.contains(id);

  /// Returns true if the card is now saved.
  bool toggleSaved(String id) {
    final nowSaved = !_saved.remove(id);
    if (nowSaved) {
      _saved.insert(0, id);
    }
    _prefs.setStringList(_savedKey, _saved);
    notifyListeners();
    return nowSaved;
  }

  void resetProgress() {
    _completed.clear();
    _prefs.remove(_completedKey);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// Use in build methods; rebuilds when state changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Use in initState and callbacks; no rebuild dependency.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
