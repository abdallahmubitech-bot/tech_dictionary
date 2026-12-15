import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/theme/app_colors.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/palette.dart';

/// Builds the light and dark Material 3 themes for NetJargon.
///
/// The visual language is flat and editorial: 1-pixel hairline borders carry
/// structure instead of drop shadows, gradients are reserved for the single
/// Word of the Day hero panel, and every corner uses the shared radius scale.
abstract final class AppTheme {
  /// Elevation zero everywhere: structure comes from [Palette.border].
  static const double flatElevation = 0;

  /// Hairline border width used on cards, inputs, and dividers.
  static const double hairline = 1;

  /// Light theme: canvas #F8FAFC, surface #FFFFFF, ink #0F172A,
  /// muted #475569, accent #0284C7, border #E2E8F0.
  static ThemeData light() {
    final palette = Palette.light();
    return _build(
      palette: palette,
      scheme: AppColors.lightScheme(palette),
    );
  }

  /// Dark theme: background #090D16, surface #111827, text #F1F5F9,
  /// accent #38BDF8.
  static ThemeData dark() {
    final palette = Palette.dark();
    return _build(
      palette: palette,
      scheme: AppColors.darkScheme(palette),
      isDark: true,
    );
  }

  static ThemeData _build({
    required Palette palette,
    required ColorScheme scheme,
    bool isDark = false,
  }) {
    final textTheme = AppTypography.textTheme(
      ink: palette.ink,
      muted: palette.muted,
    );

    return ThemeData(
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: palette.canvas,
      dividerColor: palette.border,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: [palette],
      highlightColor: palette.accent.withValues(alpha: 0.06),
      hoverColor: palette.accent.withValues(alpha: 0.05),
      focusColor: palette.accent.withValues(alpha: 0.12),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: hairline,
        space: hairline,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: palette.canvas,
        foregroundColor: palette.ink,
        elevation: flatElevation,
        scrolledUnderElevation: flatElevation,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 0,
        titleTextStyle: AppTypography.headline(color: palette.ink),
        iconTheme: IconThemeData(color: palette.ink, size: 22),
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      iconTheme: IconThemeData(color: palette.muted, size: 22),
      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: flatElevation,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: palette.border, width: hairline),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: palette.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: AppTypography.body(color: palette.faint),
        labelStyle: AppTypography.body(color: palette.muted),
        helperStyle: AppTypography.bodySmall(color: palette.muted),
        errorStyle: AppTypography.bodySmall(color: scheme.error),
        helperMaxLines: 3,
        errorMaxLines: 3,
        prefixIconColor: palette.muted,
        suffixIconColor: palette.muted,
        border: _inputBorder(palette.border, hairline),
        enabledBorder: _inputBorder(palette.border, hairline),
        focusedBorder: _inputBorder(palette.accent, 1.5),
        errorBorder: _inputBorder(scheme.error, hairline),
        focusedErrorBorder: _inputBorder(scheme.error, 1.5),
        disabledBorder: _inputBorder(palette.border, hairline),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accentStrong,
          foregroundColor: palette.onAccentStrong,
          disabledBackgroundColor: palette.surfaceMuted,
          disabledForegroundColor: palette.faint,
          elevation: flatElevation,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTypography.button(color: palette.onAccentStrong),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: BorderSide(color: palette.border, width: hairline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTypography.button(color: palette.ink),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accentText,
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          textStyle: AppTypography.button(color: palette.accentText),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: palette.ink,
          minimumSize: const Size(48, 48),
          highlightColor: palette.accent.withValues(alpha: 0.10),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accentStrong,
        foregroundColor: palette.onAccentStrong,
        elevation: flatElevation,
        focusElevation: flatElevation,
        hoverElevation: flatElevation,
        highlightElevation: flatElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        extendedTextStyle: AppTypography.button(color: palette.onAccentStrong),
        extendedIconLabelSpacing: 10,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surface,
        selectedColor: palette.accentSoft,
        disabledColor: palette.surfaceMuted,
        side: BorderSide(color: palette.border, width: hairline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        labelStyle: AppTypography.meta(color: palette.ink),
        secondaryLabelStyle: AppTypography.meta(color: palette.accentText),
        iconTheme: IconThemeData(color: palette.muted, size: 18),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        showCheckmark: false,
        pressElevation: flatElevation,
        elevation: flatElevation,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        elevation: flatElevation,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        height: 68,
        indicatorColor: palette.accentSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? palette.accentText : palette.muted,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTypography.navLabel(
            color: selected ? palette.accentText : palette.muted,
            selected: selected,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.surface,
        elevation: flatElevation,
        useIndicator: true,
        indicatorColor: palette.accentSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(color: palette.accentText, size: 24),
        unselectedIconTheme: IconThemeData(color: palette.muted, size: 24),
        selectedLabelTextStyle: AppTypography.navLabel(
          color: palette.accentText,
          selected: true,
        ),
        unselectedLabelTextStyle: AppTypography.navLabel(
          color: palette.muted,
          selected: false,
        ),
        groupAlignment: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        modalBackgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: flatElevation,
        modalElevation: flatElevation,
        clipBehavior: Clip.antiAlias,
        showDragHandle: true,
        dragHandleColor: palette.border,
        dragHandleSize: const Size(40, 4),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          side: BorderSide(color: palette.border, width: hairline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: flatElevation,
        barrierColor: palette.shadow.withValues(alpha: 0.45),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: palette.border, width: hairline),
        ),
        titleTextStyle: AppTypography.title(color: palette.ink),
        contentTextStyle: AppTypography.body(color: palette.muted),
        iconColor: palette.accentText,
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        contentTextStyle: AppTypography.body(color: palette.canvas),
        actionTextColor: palette.accent,
        elevation: flatElevation,
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.ink,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: AppTypography.bodySmall(color: palette.canvas),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        waitDuration: const Duration(milliseconds: 500),
        preferBelow: false,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
        linearTrackColor: palette.surfaceMuted,
        linearMinHeight: 4,
        circularTrackColor: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accent,
        selectionColor: palette.accent.withValues(alpha: 0.25),
        selectionHandleColor: palette.accent,
      ),
      listTileTheme: ListTileThemeData(
        textColor: palette.ink,
        iconColor: palette.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
