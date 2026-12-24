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
        builder: (context, constraints) {
          final contentHeight = constraints.maxHeight.isFinite
              ? (constraints.maxHeight - _padding * 2)
                  .clamp(0.0, double.infinity)
              : double.infinity;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(_padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: contentHeight.isFinite ? contentHeight : 0,
              ),
              child: Center(
                child: CardContentHeight(
                  height: contentHeight,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: foreground),
                    textAlign: TextAlign.center,
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The height the content of a [CardFace] has before it starts to scroll.
/// Inside the face's scroll view the content gets unbounded height, so
/// widgets that size themselves to fit (like `FitText`) read it from here.
class CardContentHeight extends InheritedWidget {
  const CardContentHeight({
    super.key,
    required this.height,
    required super.child,
  });

  final double height;

  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CardContentHeight>()
      ?.height;

  @override
  bool updateShouldNotify(CardContentHeight oldWidget) =>
      height != oldWidget.height;
}
