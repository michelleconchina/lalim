import 'package:flutter/material.dart';

import '../models.dart';
import 'play_screen.dart';

class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
    super.key,
    required this.level,
    required this.cardsPlayed,
    required this.saved,
  });

  final Level level;
  final int cardsPlayed;
  final int saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = level.number < levels.length ? levels[level.number] : null;
    return Scaffold(
      body: SafeArea(
        // Scrolls at large text sizes; stays centred when everything fits.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(minHeight: constraints.maxHeight - 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.check_circle_outline, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    '${level.label} done',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$cardsPlayed cards · $saved saved',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 36),
                  if (next != null)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: next.background,
                        foregroundColor: next.foreground,
                      ),
                      onPressed: () => _play(context, next),
                      child: Text('Go to ${next.label}: ${next.title}'),
                    )
                  else
                    FilledButton(
                      onPressed: () => _play(context, level),
                      child: const Text('Play another round'),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Take a break'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _play(BuildContext context, Level target) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PlayScreen(level: target)),
    );
  }
}
