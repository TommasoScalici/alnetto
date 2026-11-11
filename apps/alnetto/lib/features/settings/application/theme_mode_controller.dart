import 'package:alnetto/app/providers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_controller.g.dart';

/// Notifier managing the active application [ThemeMode], synced with the [UserProfile].
@Riverpod(keepAlive: true)
class AppThemeModeController extends _$AppThemeModeController {
  @override
  ThemeMode build() {
    final profileAsync = ref.watch(currentProfileProvider);
    final profile = profileAsync.asData?.value;
    if (profile != null) {
      return switch (profile.themeMode) {
        ProfileThemeMode.system => ThemeMode.system,
        ProfileThemeMode.light => ThemeMode.light,
        ProfileThemeMode.dark => ThemeMode.dark,
      };
    }
    return ThemeMode.system;
  }

  /// Updates the active theme mode and persists it to persistence.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final repo = ref.read(userProfileRepositoryProvider);
    final profile = await repo.getProfile();
    if (profile != null) {
      final domainMode = switch (mode) {
        ThemeMode.system => ProfileThemeMode.system,
        ThemeMode.light => ProfileThemeMode.light,
        ThemeMode.dark => ProfileThemeMode.dark,
      };
      if (profile.themeMode != domainMode) {
        final clock = ref.read(clockProvider);
        await repo.saveProfile(profile.copyWith(themeMode: domainMode, updatedAt: clock.now()));
      }
    }
  }
}
