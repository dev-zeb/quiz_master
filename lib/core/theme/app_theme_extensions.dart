import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_colors.dart';

/// Application-specific semantic colors that do not map cleanly to Material's
/// [ColorScheme]. Raw palette shades remain private to theme composition.
@immutable
final class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.mutedText,
    required this.surfaceRaised,
    required this.surfaceStrong,
    required this.onDecorative,
    required this.onDecorativeMuted,
    required this.decorativeSurface,
    required this.decorativeBorder,
    required this.shadow,
    required this.accentPink,
    required this.accentPurple,
    required this.homeGradientStart,
    required this.homeGradientEnd,
    required this.hubGradient,
    required this.detailGradient,
    required this.ambientBlue,
    required this.ambientPink,
    required this.backgroundGrid,
    required this.quizCorrect,
    required this.quizIncorrect,
    required this.quizSelected,
    required this.quizUnanswered,
    required this.roadmapLockedTop,
    required this.roadmapLockedBottom,
    required this.roadmapLockedBorder,
    required this.roadmapLockedIcon,
    required this.roadmapCurrentTop,
    required this.roadmapCurrentBottom,
    required this.roadmapQuizTop,
    required this.roadmapQuizBottom,
    required this.roadmapCompletedTop,
    required this.roadmapCompletedBottom,
    required this.roadmapCompletedBorder,
    required this.roadmapCompletedIcon,
    required this.roadmapConnectorLocked,
    required this.roadmapConnectorLockedEnd,
    required this.learningSurface,
    required this.learningBorder,
    required this.learningText,
    required this.codeSurface,
    required this.codeBorder,
    required this.codeText,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color mutedText;
  final Color surfaceRaised;
  final Color surfaceStrong;
  final Color onDecorative;
  final Color onDecorativeMuted;
  final Color decorativeSurface;
  final Color decorativeBorder;
  final Color shadow;
  final Color accentPink;
  final Color accentPurple;
  final Color homeGradientStart;
  final Color homeGradientEnd;
  final List<Color> hubGradient;
  final List<Color> detailGradient;
  final Color ambientBlue;
  final Color ambientPink;
  final Color backgroundGrid;
  final Color quizCorrect;
  final Color quizIncorrect;
  final Color quizSelected;
  final Color quizUnanswered;
  final Color roadmapLockedTop;
  final Color roadmapLockedBottom;
  final Color roadmapLockedBorder;
  final Color roadmapLockedIcon;
  final Color roadmapCurrentTop;
  final Color roadmapCurrentBottom;
  final Color roadmapQuizTop;
  final Color roadmapQuizBottom;
  final Color roadmapCompletedTop;
  final Color roadmapCompletedBottom;
  final Color roadmapCompletedBorder;
  final Color roadmapCompletedIcon;
  final Color roadmapConnectorLocked;
  final Color roadmapConnectorLockedEnd;
  final Color learningSurface;
  final Color learningBorder;
  final Color learningText;
  final Color codeSurface;
  final Color codeBorder;
  final Color codeText;

  static const AppSemanticColors dark = AppSemanticColors(
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
    mutedText: AppColors.textMuted,
    surfaceRaised: AppColors.surfaceRaised,
    surfaceStrong: AppColors.surfaceStrong,
    onDecorative: AppColors.white,
    onDecorativeMuted: AppColors.textSecondary,
    decorativeSurface: Color(0x1FFFFFFF),
    decorativeBorder: Color(0x26FFFFFF),
    shadow: AppColors.black,
    accentPink: AppColors.pink,
    accentPurple: AppColors.purple,
    homeGradientStart: AppColors.royalBlue,
    homeGradientEnd: AppColors.royalPurple,
    hubGradient: <Color>[
      AppColors.background,
      AppColors.backgroundMiddle,
      AppColors.backgroundEnd,
    ],
    detailGradient: <Color>[
      AppColors.backgroundAlt,
      AppColors.detailMiddle,
      AppColors.detailEnd,
    ],
    ambientBlue: AppColors.primary,
    ambientPink: AppColors.pink,
    backgroundGrid: AppColors.white,
    quizCorrect: AppColors.success,
    quizIncorrect: AppColors.danger,
    quizSelected: AppColors.info,
    quizUnanswered: AppColors.warning,
    roadmapLockedTop: AppColors.roadmapLockedTop,
    roadmapLockedBottom: AppColors.roadmapLockedBottom,
    roadmapLockedBorder: AppColors.roadmapLockedBorder,
    roadmapLockedIcon: AppColors.roadmapLockedIcon,
    roadmapCurrentTop: AppColors.roadmapCurrentTop,
    roadmapCurrentBottom: AppColors.roadmapCurrentBottom,
    roadmapQuizTop: AppColors.roadmapQuizTop,
    roadmapQuizBottom: AppColors.roadmapQuizBottom,
    roadmapCompletedTop: AppColors.gold,
    roadmapCompletedBottom: AppColors.success,
    roadmapCompletedBorder: AppColors.roadmapCompleteBorder,
    roadmapCompletedIcon: AppColors.roadmapCompleteIcon,
    roadmapConnectorLocked: AppColors.connectorLocked,
    roadmapConnectorLockedEnd: AppColors.connectorLockedEnd,
    learningSurface: AppColors.lightSurface,
    learningBorder: AppColors.lightContentBorder,
    learningText: AppColors.lightTextPrimary,
    codeSurface: AppColors.codeSurface,
    codeBorder: AppColors.codeBorder,
    codeText: AppColors.codeText,
  );

  static const AppSemanticColors light = AppSemanticColors(
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    info: AppColors.lightInfo,
    mutedText: AppColors.lightTextMuted,
    surfaceRaised: AppColors.lightSurfaceRaised,
    surfaceStrong: AppColors.lightSurfaceStrong,
    onDecorative: AppColors.white,
    onDecorativeMuted: Color(0xB3FFFFFF),
    decorativeSurface: Color(0x1FFFFFFF),
    decorativeBorder: Color(0x26FFFFFF),
    shadow: AppColors.black,
    accentPink: AppColors.lightPink,
    accentPurple: AppColors.lightPurple,
    homeGradientStart: AppColors.royalBlue,
    homeGradientEnd: AppColors.royalPurple,
    hubGradient: <Color>[
      AppColors.lightBackground,
      AppColors.lightBackgroundMiddle,
      AppColors.lightBackgroundEnd,
    ],
    detailGradient: <Color>[
      AppColors.lightBackgroundAlt,
      AppColors.lightBackgroundMiddle,
      AppColors.lightBackgroundEnd,
    ],
    ambientBlue: AppColors.lightPrimary,
    ambientPink: AppColors.lightPink,
    backgroundGrid: AppColors.gridLight,
    quizCorrect: AppColors.lightSuccess,
    quizIncorrect: AppColors.lightDanger,
    quizSelected: AppColors.lightInfo,
    quizUnanswered: AppColors.lightWarning,
    roadmapLockedTop: AppColors.roadmapLockedTop,
    roadmapLockedBottom: AppColors.roadmapLockedBottom,
    roadmapLockedBorder: AppColors.roadmapLockedBorder,
    roadmapLockedIcon: AppColors.roadmapLockedIcon,
    roadmapCurrentTop: AppColors.roadmapCurrentTop,
    roadmapCurrentBottom: AppColors.roadmapCurrentBottom,
    roadmapQuizTop: AppColors.roadmapQuizTop,
    roadmapQuizBottom: AppColors.roadmapQuizBottom,
    roadmapCompletedTop: AppColors.gold,
    roadmapCompletedBottom: AppColors.success,
    roadmapCompletedBorder: AppColors.roadmapCompleteBorder,
    roadmapCompletedIcon: AppColors.roadmapCompleteIcon,
    roadmapConnectorLocked: AppColors.connectorLocked,
    roadmapConnectorLockedEnd: AppColors.connectorLockedEnd,
    learningSurface: AppColors.lightSurface,
    learningBorder: AppColors.lightContentBorder,
    learningText: AppColors.lightTextPrimary,
    codeSurface: AppColors.codeSurface,
    codeBorder: AppColors.codeBorder,
    codeText: AppColors.codeText,
  );

  @override
  AppSemanticColors copyWith() => this;

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;
    Color blend(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> blendList(List<Color> a, List<Color> b) => <Color>[
      for (var index = 0; index < a.length; index++) blend(a[index], b[index]),
    ];

    return AppSemanticColors(
      success: blend(success, other.success),
      warning: blend(warning, other.warning),
      info: blend(info, other.info),
      mutedText: blend(mutedText, other.mutedText),
      surfaceRaised: blend(surfaceRaised, other.surfaceRaised),
      surfaceStrong: blend(surfaceStrong, other.surfaceStrong),
      onDecorative: blend(onDecorative, other.onDecorative),
      onDecorativeMuted: blend(onDecorativeMuted, other.onDecorativeMuted),
      decorativeSurface: blend(decorativeSurface, other.decorativeSurface),
      decorativeBorder: blend(decorativeBorder, other.decorativeBorder),
      shadow: blend(shadow, other.shadow),
      accentPink: blend(accentPink, other.accentPink),
      accentPurple: blend(accentPurple, other.accentPurple),
      homeGradientStart: blend(homeGradientStart, other.homeGradientStart),
      homeGradientEnd: blend(homeGradientEnd, other.homeGradientEnd),
      hubGradient: blendList(hubGradient, other.hubGradient),
      detailGradient: blendList(detailGradient, other.detailGradient),
      ambientBlue: blend(ambientBlue, other.ambientBlue),
      ambientPink: blend(ambientPink, other.ambientPink),
      backgroundGrid: blend(backgroundGrid, other.backgroundGrid),
      quizCorrect: blend(quizCorrect, other.quizCorrect),
      quizIncorrect: blend(quizIncorrect, other.quizIncorrect),
      quizSelected: blend(quizSelected, other.quizSelected),
      quizUnanswered: blend(quizUnanswered, other.quizUnanswered),
      roadmapLockedTop: blend(roadmapLockedTop, other.roadmapLockedTop),
      roadmapLockedBottom: blend(
        roadmapLockedBottom,
        other.roadmapLockedBottom,
      ),
      roadmapLockedBorder: blend(
        roadmapLockedBorder,
        other.roadmapLockedBorder,
      ),
      roadmapLockedIcon: blend(roadmapLockedIcon, other.roadmapLockedIcon),
      roadmapCurrentTop: blend(roadmapCurrentTop, other.roadmapCurrentTop),
      roadmapCurrentBottom: blend(
        roadmapCurrentBottom,
        other.roadmapCurrentBottom,
      ),
      roadmapQuizTop: blend(roadmapQuizTop, other.roadmapQuizTop),
      roadmapQuizBottom: blend(roadmapQuizBottom, other.roadmapQuizBottom),
      roadmapCompletedTop: blend(
        roadmapCompletedTop,
        other.roadmapCompletedTop,
      ),
      roadmapCompletedBottom: blend(
        roadmapCompletedBottom,
        other.roadmapCompletedBottom,
      ),
      roadmapCompletedBorder: blend(
        roadmapCompletedBorder,
        other.roadmapCompletedBorder,
      ),
      roadmapCompletedIcon: blend(
        roadmapCompletedIcon,
        other.roadmapCompletedIcon,
      ),
      roadmapConnectorLocked: blend(
        roadmapConnectorLocked,
        other.roadmapConnectorLocked,
      ),
      roadmapConnectorLockedEnd: blend(
        roadmapConnectorLockedEnd,
        other.roadmapConnectorLockedEnd,
      ),
      learningSurface: blend(learningSurface, other.learningSurface),
      learningBorder: blend(learningBorder, other.learningBorder),
      learningText: blend(learningText, other.learningText),
      codeSurface: blend(codeSurface, other.codeSurface),
      codeBorder: blend(codeBorder, other.codeBorder),
      codeText: blend(codeText, other.codeText),
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  AppSemanticColors get appColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppSemanticColors.dark
          : AppSemanticColors.light);
}
