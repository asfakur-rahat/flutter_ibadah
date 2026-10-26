import 'dart:ui';

/// Widths at or above this lay the widget out in two panes — header and
/// countdown beside the prayers — rather than stacked. The Material "medium"
/// window class starts here.
const double kIbadahTwoPaneBreakpoint = 600;

/// Neither side of a hinge split may be narrower than this; below it the
/// widget ignores the hinge rather than squeeze a pane unreadably.
const double kIbadahMinPaneWidth = 160;

/// Sizes for the prayer columns, derived from the width the prayer row is
/// actually given rather than from the screen.
///
/// Logical pixels are already density-independent, so nothing here reads
/// `devicePixelRatio` — a 390dp row looks the same on a 1x tablet and a 3.5x
/// phone.
class IbadahDimensions {
  /// The row width the default sizes were designed against.
  static const double referenceWidth = 390;

  final double scale;

  const IbadahDimensions._(this.scale);

  /// The reference sizes, for widgets built outside a measured row.
  const IbadahDimensions.regular() : scale = 1;

  /// Scales gently with [rowWidth], clamped so a cover screen stays legible
  /// and a tablet does not balloon.
  factory IbadahDimensions.forWidth(double rowWidth) {
    if (!rowWidth.isFinite) return const IbadahDimensions.regular();
    return IbadahDimensions._(
      (rowWidth / referenceWidth).clamp(0.85, 1.25).toDouble(),
    );
  }

  double get iconSize => 30 * scale;
  double get iconPadding => 10 * scale;
  double get prayerFontSize => 12 * scale;
  double get labelGap => 8 * scale;

  @override
  bool operator ==(Object other) =>
      other is IbadahDimensions && other.scale == scale;

  @override
  int get hashCode => scale.hashCode;
}

/// The part of a vertical hinge or half-open fold that runs through
/// [widgetGlobalRect], in the widget's local coordinates, or `null` if none
/// does.
///
/// A feature separates the screen under the same rule Flutter's
/// `DisplayFeatureSubScreen` uses: it has a physical width (a hinge) or the
/// device is half open. A flat fold with zero-width bounds does not, and a
/// camera cutout never does. Horizontal (tabletop) features are ignored — the
/// widget is short and in practice does not straddle one.
Rect? separatingVerticalFeature(
  Rect widgetGlobalRect,
  List<DisplayFeature> features,
) {
  for (final feature in features) {
    if (feature.type == DisplayFeatureType.cutout) continue;
    final bounds = feature.bounds;
    final separating = bounds.shortestSide > 0 ||
        feature.state == DisplayFeatureState.postureHalfOpened;
    if (!separating || bounds.height < bounds.width) continue;
    // A zero-width fold still has to sit strictly inside the widget.
    if (bounds.right <= widgetGlobalRect.left ||
        bounds.left >= widgetGlobalRect.right ||
        bounds.bottom <= widgetGlobalRect.top ||
        bounds.top >= widgetGlobalRect.bottom) {
      continue;
    }
    return Rect.fromLTRB(
      bounds.left - widgetGlobalRect.left,
      0,
      bounds.right - widgetGlobalRect.left,
      widgetGlobalRect.height,
    );
  }
  return null;
}
