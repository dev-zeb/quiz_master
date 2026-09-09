import 'package:flutter/material.dart';

abstract final class AppColors {
  /// Raw palette values for theme composition only. Presentation code should
  /// consume [ColorScheme] or [AppSemanticColors], never this class directly.
  // Brand colors. These come from the AppHubBackground visual identity.
  static const Color primary = Color(0xFF65D6FF);
  static const Color secondary = Color(0xFF73FBD3);
  static const Color pink = Color(0xFFFF6B9D);
  static const Color purple = Color(0xFF9B5DE5);
  static const Color gold = Color(0xFFFFD166);

  // Dark palette.
  static const Color background = Color(0xFF070A18);
  static const Color backgroundAlt = Color(0xFF080B18);
  static const Color backgroundMiddle = Color(0xFF111B3D);
  static const Color backgroundEnd = Color(0xFF150C28);
  static const Color detailMiddle = Color(0xFF10183A);
  static const Color detailEnd = Color(0xFF160D2D);

  static const Color surface = Color(0xFF11172D);
  static const Color surfaceRaised = Color(0xFF141B34);
  static const Color surfaceStrong = Color(0xFF1A275F);
  static const Color surfacePurple = Color(0xFF28154A);
  static const Color surfaceBorder = Color(0xFF2A3558);

  static const Color textPrimary = Color(0xFFF5F7FF);
  static const Color textSecondary = Color(0xFFB6BED4);
  static const Color textMuted = Color(0xFF7F879A);
  static const Color textDark = Color(0xFF071021);

  // Light palette. It remains derived from the same blue/pink brand identity.
  static const Color lightBackground = Color(0xFFF5F7FF);
  static const Color lightBackgroundAlt = Color(0xFFF8FAFF);
  static const Color lightBackgroundMiddle = Color(0xFFEAF1FF);
  static const Color lightBackgroundEnd = Color(0xFFFFF1F7);

  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceRaised = Color(0xFFF1F4FB);
  static const Color lightSurfaceStrong = Color(0xFFE4EAF7);
  static const Color lightSurfaceBorder = Color(0xFFD7DFEF);

  static const Color lightTextPrimary = Color(0xFF11182A);
  static const Color lightTextSecondary = Color(0xFF46516A);
  static const Color lightTextMuted = Color(0xFF748099);

  // Darker brand variants keep sufficient contrast on light surfaces.
  static const Color lightPrimary = Color(0xFF177EA5);
  static const Color lightSecondary = Color(0xFF168A77);
  static const Color lightPink = Color(0xFFC94E79);
  static const Color lightPurple = Color(0xFF7446B3);
  static const Color lightGold = Color(0xFFA66C00);

  // Semantic colors.
  static const Color success = Color(0xFF3CE7B2);
  static const Color warning = Color(0xFFFFD166);
  static const Color danger = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF65D6FF);

  static const Color lightSuccess = Color(0xFF157F68);
  static const Color lightWarning = Color(0xFF9A6700);
  static const Color lightDanger = Color(0xFFB43D4E);
  static const Color lightInfo = Color(0xFF177EA5);

  // Decorative and feature palette values used to compose semantic roles.
  static const Color royalBlue = Color(0xFF2767C8);
  static const Color royalPurple = Color(0xFF5837A7);
  static const Color violetBlue = Color(0xFF667EEA);
  static const Color violet = Color(0xFF764BA2);
  static const Color deepBlue = Color(0xFF172452);
  static const Color deepPurple = Color(0xFF35165F);
  static const Color deepTeal = Color(0xFF06313F);
  static const Color ink = Color(0xFF111827);
  static const Color warmInk = Color(0xFF17101F);
  static const Color lightContent = Color(0xFFF6F7FB);
  static const Color lightContentBorder = Color(0xFFE7EAF3);
  static const Color codeSurface = Color(0xFF101735);
  static const Color codeBorder = Color(0xFF26345E);
  static const Color codeText = Color(0xFFE9F1FF);
  static const Color gridLight = Color(0xFF27375C);
  static const Color roadmapLockedTop = Color(0xFF202536);
  static const Color roadmapLockedBottom = Color(0xFF111522);
  static const Color roadmapLockedBorder = Color(0xFF536078);
  static const Color roadmapLockedIcon = Color(0xFF7E879B);
  static const Color roadmapCurrentTop = Color(0xFF1D5C9F);
  static const Color roadmapCurrentBottom = Color(0xFF213B8F);
  static const Color roadmapQuizTop = Color(0xFF8B4D18);
  static const Color roadmapQuizBottom = Color(0xFF71315F);
  static const Color roadmapCompleteIcon = Color(0xFF102018);
  static const Color roadmapCompleteBorder = Color(0xFFFFF3B0);
  static const Color connectorLocked = Color(0xFF64718F);
  static const Color connectorLockedEnd = Color(0xFF3B4358);

  static const Color transparent = Colors.transparent;
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  const AppColors._();
}
