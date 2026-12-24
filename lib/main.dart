import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'screens/level_select_screen.dart';
import 'screens/mode_select_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final state = AppState();
  await state.load();
  runApp(LalimApp(state: state));
}

class LalimApp extends StatelessWidget {
  const LalimApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Lalim',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        // No splash: the native launch screen covers loading. Returning
        // players open on the level list, with the mode picker underneath
        // so the back arrow changes mode.
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(builder: (_) => const ModeSelectScreen()),
          if (state.hasChosenMode)
            MaterialPageRoute<void>(builder: (_) => const LevelSelectScreen()),
        ],
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const ModeSelectScreen()),
      ),
    );
  }
}
