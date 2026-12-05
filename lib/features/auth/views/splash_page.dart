import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';

/// Splash screen: the logo fades in and grows, then Login opens.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

// The mixin gives `vsync: this`: the controller ticks once per frame,
// and pauses when the screen isn't visible.
class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  // A value that goes from 0 to 1 in 900 ms. Used directly as the opacity.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  // The same 0 → 1, turned into a size from 0.6 to 1.0.
  // easeOutBack goes a little past 1.0, then settles: a small bounce.
  late final Animation<double> _scale = Tween(begin: 0.6, end: 1.0).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward(); // start the animation once
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) context.go(AppRoutes.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // don't navigate if the page is already gone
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
              FadeTransition(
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
