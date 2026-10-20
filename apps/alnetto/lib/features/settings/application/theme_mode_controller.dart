import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_controller.g.dart';

/// Notifier managing the active application [ThemeMode].
@Riverpod(keepAlive: true)
class AppThemeModeController extends _$AppThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Updates the active theme mode.
  void setThemeMode(ThemeMode mode) {
    if (state != mode) {
      state = mode;
    }
  }
}
