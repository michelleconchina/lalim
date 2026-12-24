import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import 'play_screen.dart';
import 'saved_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(state.mode.label),
        actions: [
          IconButton(
            tooltip: 'Saved cards',
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SavedScreen()),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (_) => state.resetProgress(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'reset', child: Text('Reset progress')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Pick a level',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          for (final level in levels)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _LevelTile(
                level: level,
                unlocked: state.isUnlocked(level.number),
                completed: state.isCompleted(level.number),
                cardCount: state.deck.forLevel(level.number, state.mode).length,
                onTap: () => _open(context, state, level),
              ),
            ),
        ],
      ),
    );
  }

  void _open(BuildContext context, AppState state, Level level) {
    if (!state.isUnlocked(level.number)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Finish Level ${level.number - 1} first.')),
        );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlayScreen(level: level)),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.unlocked,
    required this.completed,
    required this.cardCount,
    required this.onTap,
  });

  final Level level;
  final bool unlocked;
  final bool completed;
  final int cardCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = level.foreground;
    final IconData icon;
    if (!unlocked) {
      icon = Icons.lock_outline;
    } else if (completed) {
      icon = Icons.check_circle_outline;
    } else {
      icon = Icons.play_arrow_rounded;
    }
    final status = !unlocked
        ? ', locked'
        : completed
            ? ', completed'
            : '';
    // Opacity and the icon carry locked/completed visually; say it too.
    return Semantics(
      container: true,
      button: true,
      label: '${level.label}, ${level.title}, $cardCount cards$status',
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: unlocked ? 1 : 0.55,
        child: Material(
          color: level.background,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(level.label,
                            style: TextStyle(color: fg, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(
                          level.title,
                          style: TextStyle(
                            color: fg,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('$cardCount cards',
                            style: TextStyle(color: fg, fontSize: 12)),
                      ],
                    ),
                  ),
                  Icon(icon, color: fg, size: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
