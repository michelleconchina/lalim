import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import 'level_select_screen.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(
              "Who's playing?",
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              'Pass the phone around. No sign-up needed.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            for (final mode in PlayMode.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ModeTile(
                  mode: mode,
                  selected: state.mode == mode,
                  onTap: () => _select(context, state, mode),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _select(BuildContext context, AppState state, PlayMode mode) {
    if (mode.locked) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${mode.label} is coming soon.')),
        );
      return;
    }
    state.setMode(mode);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LevelSelectScreen()),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final PlayMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = mode.locked ? scheme.onSurfaceVariant : scheme.onSurface;
    // Selected and locked are otherwise shown only by colour and an icon.
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: mode.label,
      hint: mode.locked ? 'Coming soon' : null,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.surfaceContainerHighest : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Icon(mode.icon, color: fg),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    mode.label,
                    style: TextStyle(
                      color: fg,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  mode.locked ? Icons.lock_outline : Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
