import 'package:flutter/material.dart';

/// The one width rule the whole app uses to pick a layout.
abstract final class Breakpoints {
  /// Material Design's line between "compact" (phones) and wider screens.
  /// A phone turned to landscape is usually wider than this, so it also gets
  /// the wide layout.
  static const double wide = 600;
}

/// Shows [phone] on narrow screens and [wide] on tablets / landscape.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({super.key, required this.phone, required this.wide});

  final Widget phone;
  final Widget wide;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder rebuilds whenever the available space changes,
    // which includes rotating the device.
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= Breakpoints.wide ? wide : phone,
    );
  }
}

/// Use this when the screen looks the same on phone and wide, and only one
/// small value changes (a size, a column count, some padding).
/// If things move to a different place, use [ResponsiveLayout] instead.
/// Example: `crossAxisCount: context.isWide ? 2 : 1`
extension ResponsiveContext on BuildContext {
  bool get isWide => MediaQuery.sizeOf(this).width >= Breakpoints.wide;
}
