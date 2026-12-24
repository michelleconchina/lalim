import 'package:flutter/material.dart';

/// One face of a game card. The content is centred, and scrolls vertically
/// when it doesn't fit (long questions at large text sizes).
class CardFace extends StatelessWidget {
  const CardFace({
    super.key,
    required this.background,
    required this.foreground,
    required this.child,
    this.border,
  });

  static const _padding = 28.0;

  final Color background;
  final Color foreground;
  final Color? border;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
        border: border == null ? null : Border.all(color: border!, width: 0.5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite
                  ? (constraints.maxHeight - _padding * 2)
                      .clamp(0, double.infinity)
                  : 0,
            ),
            child: Center(
              child: DefaultTextStyle.merge(
                style: TextStyle(color: foreground),
                textAlign: TextAlign.center,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
