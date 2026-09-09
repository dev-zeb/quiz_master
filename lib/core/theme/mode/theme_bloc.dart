import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/core/theme/app_themes.dart';
import 'package:quiz_master/core/theme/mode/theme_state.dart';
import 'package:quiz_master/core/theme/theme_prefs.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc(this._prefs) : super(const ThemeState.dark()) {
    on<ThemeBootstrapped>(_onBootstrapped);
    on<ThemeToggled>(_onToggled);
  }

  final ThemePrefs _prefs;

  Future<void> _onBootstrapped(
    ThemeBootstrapped event,
    Emitter<ThemeState> emit,
  ) async {
    emit(ThemeState(theme: _prefs.getTheme()));
  }

  Future<void> _onToggled(ThemeToggled event, Emitter<ThemeState> emit) async {
    final nextTheme = event.isDark ? AppTheme.dark : AppTheme.light;

    if (nextTheme == state.theme) {
      return;
    }

    emit(ThemeState(theme: nextTheme));

    try {
      await _prefs.setTheme(nextTheme);
    } catch (_) {
      // The visual change should not fail because persistence failed.
      // Storage errors will be centralized in the storage batch.
    }
  }
}
