import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';
import '../models/auth_exception.dart';
import '../models/player.dart';
import '../repositories/auth_repository.dart';

/// Splash screen: the logo fades in and grows, then Home opens if the
/// player is still signed in, or Login if not.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  ); // the ticker goes from 0 to 1 in 900 ms

  // The same 0 → 1, turned into a size from 0.6 to 1.0.
  // easeOutBack goes a little past 1.0, then settles: a small bounce.
  late final Animation<double> _scale = Tween(begin: 0.6, end: 1.0).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward(); // start the animation once
    _openNextPage();
  }

  /// Checks the saved sign-in while the animation plays, then opens
  /// Home (still signed in) or Login (nobody, or it couldn't be loaded).
  Future<void> _openNextPage() async {
    final Future<Player?> session = context
        .read<AuthRepository>()
        .restoreSession(); // starts now, runs during the 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    Player? player;
    try {
      player = await session;
    } on AuthException {
      player = null;
    }
    if (!mounted) return; // the page may be gone after the wait
    context.go(player != null ? AppRoutes.home : AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose(); // stop the ticking, free it
    super.dispose(); // always last
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition( // uses the controller to fade in the logo
                opacity: _controller,
                child: ScaleTransition(
                  scale: _scale,
                  child: AppLogo(size: context.isWide ? 160 : 120),
                ),
              ),
              SizedBox(height: context.spacing.sm),
              FadeTransition(
                opacity: _controller,
                child: Text(
                  AppStrings.tagline,
                  style: context.textStyles.titleMedium,
                ),
              ),
              SizedBox(height: context.spacing.xl),
              // A thin teal loading bar with a limited width.
              SizedBox(
                width: context.spacing.xl * 4,
                child: LinearProgressIndicator(
                  color: context.colors.tertiary,
                  backgroundColor: context.colors.tertiaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
