import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/database/app_database.dart';
import 'core/sync/sync_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_view_model.dart';
import 'features/auth/repositories/auth_repository.dart';

class QuizArenaApp extends StatefulWidget {
  const QuizArenaApp({super.key, required this.router, required this.database});

  final GoRouter router;
  final AppDatabase database;

  @override
  State<QuizArenaApp> createState() => _QuizArenaAppState();
}

class _QuizArenaAppState extends State<QuizArenaApp> {
  late final AppLifecycleListener _lifecycle;
  late final SyncService _sync;
  late final AuthRepository _auth;
  String? _syncingPlayer;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _sync = context.read<SyncService>();
    _auth = context.read<AuthRepository>();
    // Splash and login set currentPlayer before navigating to Home.
    widget.router.routerDelegate.addListener(_updateSync);
    _updateSync();
    _lifecycle = AppLifecycleListener(
      onPause: () {
        _paused = true;
        _updateSync();
        unawaited(_closeDatabase());
      },
      onResume: () {
        _paused = false;
        _updateSync();
      },
    );
  }

  void _updateSync() {
    final player = _auth.currentPlayer;
    final id = _paused || player == null || player.isGuest ? null : player.id;
    if (id == _syncingPlayer) return;
    if (_syncingPlayer != null) _sync.dispose();
    _syncingPlayer = id;
    if (id != null) _sync.start();
  }

  Future<void> _closeDatabase() async {
    try {
      await widget.database.close();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          context: ErrorDescription('closing the database on pause'),
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_updateSync);
    if (_syncingPlayer != null) _sync.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: widget.router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.select((ThemeViewModel theme) => theme.mode),
    );
  }
}
