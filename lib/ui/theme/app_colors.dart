import 'package:flutter/material.dart';

/// Semantic app colors. Access via [Theme.of(context).extension<AppColors>()]
/// or [AppColors.of(context)].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.primaryGradientEnd,
    required this.scaffoldBackground,
    required this.authFlowBackground,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textHint,
    required this.textOnPrimary,
    required this.appBarForeground,
    required this.chipBackground,
    required this.chipBackgroundAlt,
    required this.avatarBackground,
    required this.accentBar,
    required this.tabInactive,
    required this.tabSelected,
    required this.tabSelectedForeground,
    required this.iconMuted,
    required this.link,
    required this.priorityHigh,
    required this.priorityNormal,
    required this.statusApprovedForeground,
    required this.statusApprovedBackground,
    required this.statusRejectedForeground,
    required this.statusRejectedBackground,
    required this.statusPendingForeground,
    required this.statusPendingBackground,
    required this.statusInProgressForeground,
    required this.statusInProgressBackground,
    required this.statusAssignedForeground,
    required this.statusAssignedBackground,
    required this.error,
    required this.errorSurface,
    required this.success,
    required this.warning,
    required this.shadow,
    required this.inputFill,
    required this.inputBorder,
    required this.inputBorderFocused,
    required this.progressFill,
    required this.progressTrack,
    required this.bottomNavBackground,
    required this.bottomNavSelected,
    required this.bottomNavUnselected,
    required this.fabBackground,
    required this.fabForeground,
    required this.overlayScrim,
    required this.googleBrand,
    required this.cardHighlight,
    required this.nextUpBackground,
    required this.leaveMintPanel,
  });

  // Brand
  final Color primary;
  final Color primaryGradientEnd;

  // Layout surfaces
  final Color scaffoldBackground;
  final Color authFlowBackground;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceMuted;

  // Borders & dividers
  final Color border;
  final Color borderStrong;
  final Color divider;

  // Typography
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textHint;
  final Color textOnPrimary;
  final Color appBarForeground;

  // Components
  final Color chipBackground;
  final Color chipBackgroundAlt;
  final Color avatarBackground;
  final Color accentBar;
  final Color tabInactive;
  final Color tabSelected;
  final Color tabSelectedForeground;
  final Color iconMuted;
  final Color link;

  // Priority
  final Color priorityHigh;
  final Color priorityNormal;

  // Task / leave status chips
  final Color statusApprovedForeground;
  final Color statusApprovedBackground;
  final Color statusRejectedForeground;
  final Color statusRejectedBackground;
  final Color statusPendingForeground;
  final Color statusPendingBackground;
  final Color statusInProgressForeground;
  final Color statusInProgressBackground;
  final Color statusAssignedForeground;
  final Color statusAssignedBackground;

  // Feedback
  final Color error;
  final Color errorSurface;
  final Color success;
  final Color warning;

  final Color shadow;

  // Forms
  final Color inputFill;
  final Color inputBorder;
  final Color inputBorderFocused;

  // Progress
  final Color progressFill;
  final Color progressTrack;

  // Navigation
  final Color bottomNavBackground;
  final Color bottomNavSelected;
  final Color bottomNavUnselected;
  final Color fabBackground;
  final Color fabForeground;

  final Color overlayScrim;
  final Color googleBrand;

  // Feature-specific
  final Color cardHighlight;
  final Color nextUpBackground;
  final Color leaveMintPanel;

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? light;
  }

  /// Current light theme palette (matches existing UI).
  static const AppColors light = AppColors(
    primary: Color(0xFF173559),
    primaryGradientEnd: Color(0xFF3757D8),
    scaffoldBackground: Color(0xFFFCFFFF),
    authFlowBackground: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF7FAFF),
    surfaceMuted: Color(0xFFFAFBFC),
    border: Color(0xFFEEF4F2),
    borderStrong: Color(0xFFEEEEEE),
    divider: Color(0xFFEEF4F2),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF6A778B),
    textTertiary: Color(0xFF4C4C4C),
    textHint: Color(0xFF6E6E6E),
    textOnPrimary: Color(0xFFFFFFFF),
    appBarForeground: Color(0xFF000000),
    chipBackground: Color(0xFFE5F1FE),
    chipBackgroundAlt: Color(0xFFE4F1FE),
    avatarBackground: Color(0xFFE8F0FE),
    accentBar: Color(0xFFD8E9FF),
    tabInactive: Color(0xFFD7DEEA),
    tabSelected: Color(0xFF55957F),
    tabSelectedForeground: Color(0xFFFFFFFF),
    iconMuted: Color(0xFF6E778B),
    link: Color(0xFF2B68B1),
    priorityHigh: Color(0xFFFF2222),
    priorityNormal: Color(0xFF2B68B1),
    statusApprovedForeground: Color(0xFF40705F),
    statusApprovedBackground: Color(0xFFD9FCF0),
    statusRejectedForeground: Color(0xFF8B1D18),
    statusRejectedBackground: Color(0xFFFCE3E1),
    statusPendingForeground: Color(0xFF173559),
    statusPendingBackground: Color(0xFFE4F1FE),
    statusInProgressForeground: Color(0xFF173559),
    statusInProgressBackground: Color(0xFFE4F1FE),
    statusAssignedForeground: Color(0xFF173559),
    statusAssignedBackground: Color(0xFFDCE7FF),
    error: Color(0xFFC62828),
    errorSurface: Color(0xFFFFEBEE),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFEF6C00),
    shadow: Color(0x0D000000),
    inputFill: Color(0xFFFFFFFF),
    inputBorder: Color(0xFFE0E0E0),
    inputBorderFocused: Color(0xFF173559),
    progressFill: Color(0xFF2B68B1),
    progressTrack: Color(0xFFE4F1FE),
    bottomNavBackground: Color(0xFFFFFFFF),
    bottomNavSelected: Color(0xFF173559),
    bottomNavUnselected: Color(0xFF6A778B),
    fabBackground: Color(0xFF173559),
    fabForeground: Color(0xFFFFFFFF),
    overlayScrim: Color(0x80000000),
    googleBrand: Color(0xFF4285F4),
    cardHighlight: Color(0xFFF0F7FF),
    nextUpBackground: Color(0xFFF0FFFA),
    leaveMintPanel: Color(0xFFF0FAF8),
  );

  /// Dark theme palette (semantic mirrors of [light]).
  static const AppColors dark = AppColors(
    primary: Color(0xFF8EB4FF),
    primaryGradientEnd: Color(0xFF6B8AFF),
    scaffoldBackground: Color(0xFF0B1220),
    authFlowBackground: Color(0xFF0F172A),
    surface: Color(0xFF151D2E),
    surfaceVariant: Color(0xFF1A2438),
    surfaceMuted: Color(0xFF121A28),
    border: Color(0xFF2A3548),
    borderStrong: Color(0xFF374151),
    divider: Color(0xFF2A3548),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textTertiary: Color(0xFFCBD5E1),
    textHint: Color(0xFF64748B),
    textOnPrimary: Color(0xFF0B1220),
    appBarForeground: Color(0xFFF1F5F9),
    chipBackground: Color(0xFF1E3A5F),
    chipBackgroundAlt: Color(0xFF1A3352),
    avatarBackground: Color(0xFF1E3A5F),
    accentBar: Color(0xFF2563EB),
    tabInactive: Color(0xFF334155),
    tabSelected: Color(0xFF55957F),
    tabSelectedForeground: Color(0xFFFFFFFF),
    iconMuted: Color(0xFF94A3B8),
    link: Color(0xFF7CB3FF),
    priorityHigh: Color(0xFFFF6B6B),
    priorityNormal: Color(0xFF7CB3FF),
    statusApprovedForeground: Color(0xFF86EFAC),
    statusApprovedBackground: Color(0xFF14532D),
    statusRejectedForeground: Color(0xFFFCA5A5),
    statusRejectedBackground: Color(0xFF7F1D1D),
    statusPendingForeground: Color(0xFFBFDBFE),
    statusPendingBackground: Color(0xFF1E3A5F),
    statusInProgressForeground: Color(0xFFBFDBFE),
    statusInProgressBackground: Color(0xFF1E3A5F),
    statusAssignedForeground: Color(0xFFBFDBFE),
    statusAssignedBackground: Color(0xFF1E3A5F),
    error: Color(0xFFF87171),
    errorSurface: Color(0xFF450A0A),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    shadow: Color(0x66000000),
    inputFill: Color(0xFF1A2438),
    inputBorder: Color(0xFF374151),
    inputBorderFocused: Color(0xFF8EB4FF),
    progressFill: Color(0xFF7CB3FF),
    progressTrack: Color(0xFF1E3A5F),
    bottomNavBackground: Color(0xFF151D2E),
    bottomNavSelected: Color(0xFF8EB4FF),
    bottomNavUnselected: Color(0xFF64748B),
    fabBackground: Color(0xFF3757D8),
    fabForeground: Color(0xFFFFFFFF),
    overlayScrim: Color(0xB3000000),
    googleBrand: Color(0xFF8AB4F8),
    cardHighlight: Color(0xFF1A3352),
    nextUpBackground: Color(0xFF142A24),
    leaveMintPanel: Color(0xFF142822),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryGradientEnd,
    Color? scaffoldBackground,
    Color? authFlowBackground,
    Color? surface,
    Color? surfaceVariant,
    Color? surfaceMuted,
    Color? border,
    Color? borderStrong,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textHint,
    Color? textOnPrimary,
    Color? appBarForeground,
    Color? chipBackground,
    Color? chipBackgroundAlt,
    Color? avatarBackground,
    Color? accentBar,
    Color? tabInactive,
    Color? tabSelected,
    Color? tabSelectedForeground,
    Color? iconMuted,
    Color? link,
    Color? priorityHigh,
    Color? priorityNormal,
    Color? statusApprovedForeground,
    Color? statusApprovedBackground,
    Color? statusRejectedForeground,
    Color? statusRejectedBackground,
    Color? statusPendingForeground,
    Color? statusPendingBackground,
    Color? statusInProgressForeground,
    Color? statusInProgressBackground,
    Color? statusAssignedForeground,
    Color? statusAssignedBackground,
    Color? error,
    Color? errorSurface,
    Color? success,
    Color? warning,
    Color? shadow,
    Color? inputFill,
    Color? inputBorder,
    Color? inputBorderFocused,
    Color? progressFill,
    Color? progressTrack,
    Color? bottomNavBackground,
    Color? bottomNavSelected,
    Color? bottomNavUnselected,
    Color? fabBackground,
    Color? fabForeground,
    Color? overlayScrim,
    Color? googleBrand,
    Color? cardHighlight,
    Color? nextUpBackground,
    Color? leaveMintPanel,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primaryGradientEnd: primaryGradientEnd ?? this.primaryGradientEnd,
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      authFlowBackground: authFlowBackground ?? this.authFlowBackground,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textHint: textHint ?? this.textHint,
      textOnPrimary: textOnPrimary ?? this.textOnPrimary,
      appBarForeground: appBarForeground ?? this.appBarForeground,
      chipBackground: chipBackground ?? this.chipBackground,
      chipBackgroundAlt: chipBackgroundAlt ?? this.chipBackgroundAlt,
      avatarBackground: avatarBackground ?? this.avatarBackground,
      accentBar: accentBar ?? this.accentBar,
      tabInactive: tabInactive ?? this.tabInactive,
      tabSelected: tabSelected ?? this.tabSelected,
      tabSelectedForeground: tabSelectedForeground ?? this.tabSelectedForeground,
      iconMuted: iconMuted ?? this.iconMuted,
      link: link ?? this.link,
      priorityHigh: priorityHigh ?? this.priorityHigh,
      priorityNormal: priorityNormal ?? this.priorityNormal,
      statusApprovedForeground: statusApprovedForeground ?? this.statusApprovedForeground,
      statusApprovedBackground: statusApprovedBackground ?? this.statusApprovedBackground,
      statusRejectedForeground: statusRejectedForeground ?? this.statusRejectedForeground,
      statusRejectedBackground: statusRejectedBackground ?? this.statusRejectedBackground,
      statusPendingForeground: statusPendingForeground ?? this.statusPendingForeground,
      statusPendingBackground: statusPendingBackground ?? this.statusPendingBackground,
      statusInProgressForeground: statusInProgressForeground ?? this.statusInProgressForeground,
      statusInProgressBackground: statusInProgressBackground ?? this.statusInProgressBackground,
      statusAssignedForeground: statusAssignedForeground ?? this.statusAssignedForeground,
      statusAssignedBackground: statusAssignedBackground ?? this.statusAssignedBackground,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      shadow: shadow ?? this.shadow,
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      inputBorderFocused: inputBorderFocused ?? this.inputBorderFocused,
      progressFill: progressFill ?? this.progressFill,
      progressTrack: progressTrack ?? this.progressTrack,
      bottomNavBackground: bottomNavBackground ?? this.bottomNavBackground,
      bottomNavSelected: bottomNavSelected ?? this.bottomNavSelected,
      bottomNavUnselected: bottomNavUnselected ?? this.bottomNavUnselected,
      fabBackground: fabBackground ?? this.fabBackground,
      fabForeground: fabForeground ?? this.fabForeground,
      overlayScrim: overlayScrim ?? this.overlayScrim,
      googleBrand: googleBrand ?? this.googleBrand,
      cardHighlight: cardHighlight ?? this.cardHighlight,
      nextUpBackground: nextUpBackground ?? this.nextUpBackground,
      leaveMintPanel: leaveMintPanel ?? this.leaveMintPanel,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: l(primary, other.primary),
      primaryGradientEnd: l(primaryGradientEnd, other.primaryGradientEnd),
      scaffoldBackground: l(scaffoldBackground, other.scaffoldBackground),
      authFlowBackground: l(authFlowBackground, other.authFlowBackground),
      surface: l(surface, other.surface),
      surfaceVariant: l(surfaceVariant, other.surfaceVariant),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      divider: l(divider, other.divider),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      textHint: l(textHint, other.textHint),
      textOnPrimary: l(textOnPrimary, other.textOnPrimary),
      appBarForeground: l(appBarForeground, other.appBarForeground),
      chipBackground: l(chipBackground, other.chipBackground),
      chipBackgroundAlt: l(chipBackgroundAlt, other.chipBackgroundAlt),
      avatarBackground: l(avatarBackground, other.avatarBackground),
      accentBar: l(accentBar, other.accentBar),
      tabInactive: l(tabInactive, other.tabInactive),
      tabSelected: l(tabSelected, other.tabSelected),
      tabSelectedForeground: l(tabSelectedForeground, other.tabSelectedForeground),
      iconMuted: l(iconMuted, other.iconMuted),
      link: l(link, other.link),
      priorityHigh: l(priorityHigh, other.priorityHigh),
      priorityNormal: l(priorityNormal, other.priorityNormal),
      statusApprovedForeground: l(statusApprovedForeground, other.statusApprovedForeground),
      statusApprovedBackground: l(statusApprovedBackground, other.statusApprovedBackground),
      statusRejectedForeground: l(statusRejectedForeground, other.statusRejectedForeground),
      statusRejectedBackground: l(statusRejectedBackground, other.statusRejectedBackground),
      statusPendingForeground: l(statusPendingForeground, other.statusPendingForeground),
      statusPendingBackground: l(statusPendingBackground, other.statusPendingBackground),
      statusInProgressForeground: l(statusInProgressForeground, other.statusInProgressForeground),
      statusInProgressBackground: l(statusInProgressBackground, other.statusInProgressBackground),
      statusAssignedForeground: l(statusAssignedForeground, other.statusAssignedForeground),
      statusAssignedBackground: l(statusAssignedBackground, other.statusAssignedBackground),
      error: l(error, other.error),
      errorSurface: l(errorSurface, other.errorSurface),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      shadow: l(shadow, other.shadow),
      inputFill: l(inputFill, other.inputFill),
      inputBorder: l(inputBorder, other.inputBorder),
      inputBorderFocused: l(inputBorderFocused, other.inputBorderFocused),
      progressFill: l(progressFill, other.progressFill),
      progressTrack: l(progressTrack, other.progressTrack),
      bottomNavBackground: l(bottomNavBackground, other.bottomNavBackground),
      bottomNavSelected: l(bottomNavSelected, other.bottomNavSelected),
      bottomNavUnselected: l(bottomNavUnselected, other.bottomNavUnselected),
      fabBackground: l(fabBackground, other.fabBackground),
      fabForeground: l(fabForeground, other.fabForeground),
      overlayScrim: l(overlayScrim, other.overlayScrim),
      googleBrand: l(googleBrand, other.googleBrand),
      cardHighlight: l(cardHighlight, other.cardHighlight),
      nextUpBackground: l(nextUpBackground, other.nextUpBackground),
      leaveMintPanel: l(leaveMintPanel, other.leaveMintPanel),
    );
  }
}
