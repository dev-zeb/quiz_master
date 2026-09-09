import 'package:equatable/equatable.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class ThemeBootstrapped extends ThemeEvent {
  const ThemeBootstrapped();
}

final class ThemeToggled extends ThemeEvent {
  final bool isDark;

  const ThemeToggled(this.isDark);

  @override
  List<Object?> get props => <Object?>[isDark];
}
