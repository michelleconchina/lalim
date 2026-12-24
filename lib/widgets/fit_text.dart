import 'package:flutter/material.dart';

import 'card_face.dart';

/// Centered text that shrinks from [style]'s font size down to [minFontSize]
/// until it fits the space it's given. If it still doesn't fit at
/// [minFontSize] (very long text or a large system text size), it scrolls.
///
/// Inside a [CardFace], which already scrolls, the height to fit comes from
/// [CardContentHeight] and the face does the scrolling.
///
/// The user's text scale setting is respected: sizes are measured after
/// scaling, so text only shrinks as far as it has to.
class FitText extends StatelessWidget {
  const FitText(
    this.text, {
    super.key,
    required this.style,
    this.minFontSize = 15,
    this.step = 1,
  });

  final String text;
  final TextStyle style;
  final double minFontSize;
  final double step;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final maxSize = base.fontSize ?? 24;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = CardContentHeight.maybeOf(context);
        final insideScroller = !constraints.maxHeight.isFinite;
        final maxHeight = insideScroller
            ? (cardHeight ?? double.infinity)
            : constraints.maxHeight;
        final size = fittingFontSize(
          text: text,
          style: base,
          maxWidth: constraints.maxWidth,
          maxHeight: maxHeight,
          maxFontSize: maxSize,
          minFontSize: minFontSize,
          step: step,
          textScaler: scaler,
          textDirection: direction,
        );
        final fits = size != null;
        final child = Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(fontSize: size ?? minFontSize),
        );
        if (fits || insideScroller) return child;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
              maxWidth: constraints.maxWidth,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// The largest font size between [maxFontSize] and [minFontSize] (in [step]s)
/// at which [text] fits in the box, or null if it doesn't fit even at
/// [minFontSize].
double? fittingFontSize({
  required String text,
  required TextStyle style,
  required double maxWidth,
  required double maxHeight,
  required double maxFontSize,
  required double minFontSize,
  double step = 1,
  TextScaler textScaler = TextScaler.noScaling,
  TextDirection textDirection = TextDirection.ltr,
}) {
  if (!maxWidth.isFinite) return maxFontSize;
  final painter = TextPainter(
    textAlign: TextAlign.center,
    textDirection: textDirection,
    textScaler: textScaler,
  );
  try {
    for (var size = maxFontSize; size >= minFontSize; size -= step) {
      painter
        ..text = TextSpan(text: text, style: style.copyWith(fontSize: size))
        ..layout(maxWidth: maxWidth);
      if (painter.height <= maxHeight) return size;
    }
    return null;
  } finally {
    painter.dispose();
  }
}
