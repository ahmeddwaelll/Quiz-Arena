import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';

/// Phone size (narrower than the 600 breakpoint).
const phoneSize = Size(400, 800);

/// Tablet / landscape size (wide layout).
const wideSize = Size(1100, 800);

/// Pumps [page] inside a MaterialApp at [size] with [theme], then settles.
///
/// [providers] are put above the app, e.g. fakes your page reads:
/// `providers: [Provider<AuthRepository>.value(value: FakeAuthRepository())]`.
/// The screen size is reset after the test.
Future<void> pumpPage(
  WidgetTester tester,
  Widget page, {
  Size size = phoneSize,
  ThemeData? theme,
  List<SingleChildWidget> providers = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final app = MaterialApp(theme: theme ?? AppTheme.light, home: page);
  await tester.pumpWidget(
    // MultiProvider needs at least one provider.
    providers.isEmpty ? app : MultiProvider(providers: providers, child: app),
  );
  await tester.pumpAndSettle();
}
