import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../constants/dimensions.dart';
import 'text_styles.dart';

class AppTheme {
  static ThemeData lightTheme = _buildLightTheme();
  static ThemeData darkTheme = _buildDarkTheme();
  
  static ThemeData _buildLightTheme() {
    final ColorScheme colorScheme = ColorScheme.light(
      primary: AppColors.primaryNavy,
      primaryContainer: AppColors.primaryTeal,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.primaryTeal,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.primaryTealLight,
      onSecondaryContainer: AppColors.primaryNavy,
      tertiary: AppColors.warning,
      onTertiary: AppColors.white,
      tertiaryContainer: AppColors.warningLight,
      onTertiaryContainer: AppColors.primaryNavy,
      error: AppColors.danger,
      errorContainer: AppColors.dangerLight,
      onErrorContainer: AppColors.primaryNavy,
      onSurface: AppColors.textOnSurfaceLight,
      surfaceContainerHighest: AppColors.surfaceWellLight,
      onSurfaceVariant: AppColors.textSecondaryLight,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.dividerLight,
      shadow: AppColors.textPrimaryLight.withValues( alpha: 0.06),
      scrim: AppColors.textPrimaryLight.withValues( alpha: 0.45),
      inverseSurface: AppColors.surfaceDark,
      onInverseSurface: AppColors.textOnSurfaceDark,
      inversePrimary: AppColors.primaryTealLight,
    );
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: _buildTextTheme(AppColors.textPrimaryLight, AppColors.textSecondaryLight, AppColors.textTertiaryLight),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      
      // App Bar
      appBarTheme: AppBarTheme(
        elevation: AppDimensions.elevationNone,
        scrolledUnderElevation: AppDimensions.elevationSm,
        backgroundColor: AppColors.surfaceLight,
        foregroundColor: AppColors.textPrimaryLight,
        surfaceTintColor: AppColors.transparent,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleLarge.withColor(AppColors.textPrimaryLight),
        iconTheme: const IconThemeData(color: AppColors.textPrimaryLight, size: AppDimensions.iconMd),
        actionsIconTheme: const IconThemeData(color: AppColors.textPrimaryLight, size: AppDimensions.iconMd),
        toolbarHeight: AppDimensions.appBarHeight,
        shape: const Border(
          bottom: BorderSide(color: AppColors.dividerLight, width: 1),
        ),
      ),
      
      // Card
      cardTheme: CardThemeData(
        elevation: AppDimensions.elevationNone,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        color: AppColors.surfaceLight,
        shadowColor: AppColors.textPrimaryLight.withValues( alpha: 0.05),
        margin: const EdgeInsets.all(AppDimensions.spacingSm),
        clipBehavior: Clip.antiAlias,
      ),
      
      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: AppDimensions.elevationNone,
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: AppColors.textOnPrimaryLight,
          disabledBackgroundColor: AppColors.borderLight,
          disabledForegroundColor: AppColors.textTertiaryLight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(double.infinity, AppDimensions.fieldHeight),
        ),
      ),
      
      // Filled Button
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.borderLight,
          disabledForegroundColor: AppColors.textTertiaryLight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(64, AppDimensions.buttonHeight),
        ),
      ),
      
      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceLight,
          foregroundColor: AppColors.textPrimaryLight,
          disabledForegroundColor: AppColors.textTertiaryLight,
          side: const BorderSide(color: AppColors.borderLight, width: 1),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(64, AppDimensions.buttonHeight),
        ),
      ),
      
      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryTeal,
          disabledForegroundColor: AppColors.textTertiaryLight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      
      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.backgroundLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingMd,
        ),
        labelStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryLight),
        hintStyle: AppTextStyles.bodyMedium.withColor(AppColors.textTertiaryLight),
        errorStyle: AppTextStyles.bodySmall.withColor(AppColors.danger),
        floatingLabelStyle: AppTextStyles.labelMedium.withColor(AppColors.primaryTeal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.primaryTeal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.dividerLight, width: 1),
        ),
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        elevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.surfaceLight,
        selectedItemColor: AppColors.primaryTeal,
        unselectedItemColor: AppColors.textTertiaryLight,
        selectedLabelStyle: AppTextStyles.labelSmall,
        unselectedLabelStyle: AppTextStyles.labelSmall,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
      ),
      
      // Navigation Bar (Material 3)
      navigationBarTheme: NavigationBarThemeData(
        elevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.surfaceLight,
        indicatorColor: AppColors.primaryTeal.withValues( alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppTextStyles.labelSmall.withColor(AppColors.primaryTeal);
          }
          return AppTextStyles.labelSmall.withColor(AppColors.textTertiaryLight);
        }),
        iconTheme: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryTeal, size: AppDimensions.iconMd);
          }
          return const IconThemeData(color: AppColors.textTertiaryLight, size: AppDimensions.iconMd);
        }),
        height: AppDimensions.bottomNavHeight,
      ),
      
      // Tab Bar
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primaryTeal,
        unselectedLabelColor: AppColors.textTertiaryLight,
        labelStyle: AppTextStyles.labelLarge,
        unselectedLabelStyle: AppTextStyles.labelLarge,
        indicator: UnderlineTabIndicator(
          borderSide: const BorderSide(color: AppColors.primaryTeal, width: 3),
          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
          insets: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
        ),
        dividerColor: AppColors.dividerLight,
        overlayColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primaryTeal.withValues( alpha: 0.1);
          }
          return Colors.transparent;
        }),
      ),
      
      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.backgroundLight,
        disabledColor: AppColors.dividerLight,
        selectedColor: AppColors.primaryTeal.withValues( alpha: 0.12),
        secondarySelectedColor: AppColors.primaryTeal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingXs,
        ),
        labelStyle: AppTextStyles.labelMedium.withColor(AppColors.textPrimaryLight),
        secondaryLabelStyle: AppTextStyles.labelMedium.withColor(AppColors.white),
        brightness: Brightness.light,
        elevation: AppDimensions.elevationNone,
        pressElevation: AppDimensions.elevationXs,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        selectedShadowColor: AppColors.primaryTeal.withValues( alpha: 0.2),
      ),
      
      // Dialog
      dialogTheme: DialogThemeData(
        elevation: AppDimensions.elevationXl,
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        titleTextStyle: AppTextStyles.headlineSmall.withColor(AppColors.textPrimaryLight),
        contentTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryLight),
        alignment: Alignment.center,
      ),
      
      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        elevation: AppDimensions.elevationXl,
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: AppColors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusLg),
          ),
        ),
        modalBarrierColor: AppColors.textPrimaryLight.withValues( alpha: 0.5),
        showDragHandle: true,
        dragHandleColor: AppColors.textTertiaryLight,
        dragHandleSize: const Size(36, 4),
      ),
      
      // Snack Bar
      snackBarTheme: SnackBarThemeData(
        elevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.textPrimaryLight.withValues( alpha: 0.9),
        contentTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.white),
        actionTextColor: AppColors.primaryTealLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerLight,
        thickness: 1,
        space: AppDimensions.spacingMd,
      ),
      
      // List Tile
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingXs,
        ),
        titleTextStyle: AppTextStyles.bodyLarge.withColor(AppColors.textPrimaryLight),
        subtitleTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryLight),
        leadingAndTrailingTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryLight),
        iconColor: AppColors.textSecondaryLight,
        selectedColor: AppColors.primaryTeal,
        selectedTileColor: AppColors.primaryTeal.withValues( alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        horizontalTitleGap: AppDimensions.spacingMd,
        minVerticalPadding: AppDimensions.spacingSm,
      ),
      
      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimaryLight.withValues( alpha: 0.9),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        textStyle: AppTextStyles.bodySmall.withColor(AppColors.white),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingSm,
        ),
        verticalOffset: AppDimensions.spacingSm,
        preferBelow: true,
      ),
      
      // Progress Indicators
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primaryTeal,
        linearTrackColor: AppColors.primaryTeal.withValues( alpha: 0.2),
        circularTrackColor: AppColors.primaryTeal.withValues( alpha: 0.2),
      ),
      
      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primaryTeal,
        inactiveTrackColor: AppColors.primaryTeal.withValues( alpha: 0.2),
        thumbColor: AppColors.primaryTeal,
        overlayColor: AppColors.primaryTeal.withValues( alpha: 0.12),
        valueIndicatorColor: AppColors.primaryTeal,
        valueIndicatorTextStyle: AppTextStyles.labelSmall.withColor(AppColors.white),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      
      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTeal;
          }
          return AppColors.textTertiaryLight;
        }),
        trackColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTeal.withValues( alpha: 0.5);
          }
          return AppColors.borderLight;
        }),
        trackOutlineColor: WidgetStateProperty.all(AppColors.transparent),
      ),
      
      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTeal;
          }
          return AppColors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.white),
        side: const BorderSide(color: AppColors.borderLight, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
        ),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      
      // Radio
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTeal;
          }
          return AppColors.textTertiaryLight;
        }),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: AppDimensions.elevationMd,
        focusElevation: AppDimensions.elevationLg,
        hoverElevation: AppDimensions.elevationLg,
        highlightElevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        extendedTextStyle: AppTextStyles.labelLarge,
        extendedIconLabelSpacing: AppDimensions.spacingSm,
      ),
      
      // Expansion Tile
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: AppColors.surfaceLight,
        collapsedBackgroundColor: AppColors.surfaceLight,
        textColor: AppColors.textPrimaryLight,
        collapsedTextColor: AppColors.textPrimaryLight,
        iconColor: AppColors.textSecondaryLight,
        collapsedIconColor: AppColors.textSecondaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        childrenPadding: const EdgeInsets.all(AppDimensions.spacingMd),
        tilePadding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
      ),
      
      // Data Table
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(AppColors.backgroundLight),
        dataRowColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTeal.withValues( alpha: 0.08);
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.backgroundLight;
          }
          return AppColors.surfaceLight;
        }),
        headingTextStyle: AppTextStyles.labelMedium.withColor(AppColors.textSecondaryLight),
        dataTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryLight),
        dividerThickness: 1,
        columnSpacing: AppDimensions.spacingLg,
        horizontalMargin: AppDimensions.spacingMd,
      ),
      
      // Popup Menu
      popupMenuTheme: PopupMenuThemeData(
        elevation: AppDimensions.elevationMd,
        color: AppColors.surfaceLight,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        textStyle: AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryLight),
        labelTextStyle: WidgetStateProperty.all(AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryLight)),
      ),
      
      // Search Bar
      searchBarTheme: SearchBarThemeData(
        elevation: WidgetStateProperty.all(AppDimensions.elevationSm),
        backgroundColor: WidgetStateProperty.all(AppColors.backgroundLight),
        hintStyle: WidgetStateProperty.all(AppTextStyles.bodyMedium.withColor(AppColors.textTertiaryLight)),
        textStyle: WidgetStateProperty.all(AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryLight)),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            side: const BorderSide(color: AppColors.borderLight, width: 1),
          ),
        ),
        constraints: const BoxConstraints(minHeight: AppDimensions.fieldHeight),
      ),
      
      // Segmented Button
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((final states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryTeal;
            }
            return AppColors.backgroundLight;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((final states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.white;
            }
            return AppColors.textPrimaryLight;
          }),
          side: WidgetStateProperty.resolveWith((final states) {
            if (states.contains(WidgetState.selected)) {
              return const BorderSide(color: AppColors.primaryTeal, width: 2);
            }
            return const BorderSide(color: AppColors.borderLight, width: 1);
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
          ),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingSm,
            ),
          ),
          textStyle: WidgetStateProperty.all(AppTextStyles.labelMedium),
        ),
      ),
    );
  }
  
  static ThemeData _buildDarkTheme() {
    final ColorScheme colorScheme = ColorScheme.dark(
      primary: AppColors.primaryTealLight,
      onPrimary: AppColors.primaryNavy,
      primaryContainer: AppColors.primaryTeal,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.primaryTealLight,
      onSecondary: AppColors.primaryNavy,
      secondaryContainer: AppColors.primaryTeal,
      onSecondaryContainer: AppColors.white,
      tertiary: AppColors.warningLight,
      onTertiary: AppColors.primaryNavy,
      tertiaryContainer: AppColors.warning,
      onTertiaryContainer: AppColors.white,
      error: AppColors.dangerLight,
      onError: AppColors.primaryNavy,
      errorContainer: AppColors.danger,
      onErrorContainer: AppColors.white,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textOnSurfaceDark,
      surfaceContainerHighest: AppColors.surfaceElevatedDark,
      onSurfaceVariant: AppColors.textSecondaryDark,
      outline: AppColors.borderDark,
      outlineVariant: AppColors.dividerDark,
      shadow: Colors.black.withValues( alpha: 0.4),
      scrim: Colors.black.withValues( alpha: 0.6),
      inverseSurface: AppColors.surfaceLight,
      onInverseSurface: AppColors.textOnSurfaceLight,
      inversePrimary: AppColors.primaryTeal,
    );
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: _buildTextTheme(AppColors.textPrimaryDark, AppColors.textSecondaryDark, AppColors.textTertiaryDark),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      
      // App Bar
      appBarTheme: AppBarTheme(
        elevation: AppDimensions.elevationNone,
        scrolledUnderElevation: AppDimensions.elevationSm,
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppColors.textPrimaryDark,
        surfaceTintColor: AppColors.transparent,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleLarge.withColor(AppColors.textPrimaryDark),
        iconTheme: const IconThemeData(color: AppColors.textPrimaryDark, size: AppDimensions.iconMd),
        actionsIconTheme: const IconThemeData(color: AppColors.textPrimaryDark, size: AppDimensions.iconMd),
        toolbarHeight: AppDimensions.appBarHeight,
        shape: const Border(
          bottom: BorderSide(color: AppColors.dividerDark, width: 1),
        ),
      ),
      
      // Card
      cardTheme: CardThemeData(
        elevation: AppDimensions.elevationNone,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        color: AppColors.surfaceDark,
        shadowColor: AppColors.textPrimaryDark.withValues( alpha: 0.1),
        margin: const EdgeInsets.all(AppDimensions.spacingSm),
        clipBehavior: Clip.antiAlias,
      ),
      
      // Buttons - Elevated
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: AppDimensions.elevationNone,
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: AppColors.primaryNavy,
          disabledBackgroundColor: AppColors.borderDark,
          disabledForegroundColor: AppColors.textTertiaryDark,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(double.infinity, AppDimensions.fieldHeight),
        ),
      ),
      
      // Filled Button
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryTealLight,
          foregroundColor: AppColors.midnightNavy,
          disabledBackgroundColor: AppColors.borderDark,
          disabledForegroundColor: AppColors.textTertiaryDark,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(64, AppDimensions.buttonHeight),
        ),
      ),
      
      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceDark,
          foregroundColor: AppColors.textPrimaryDark,
          disabledForegroundColor: AppColors.textTertiaryDark,
          side: const BorderSide(color: AppColors.borderDark, width: 1),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(64, AppDimensions.buttonHeight),
        ),
      ),
      
      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryTealLight,
          disabledForegroundColor: AppColors.textTertiaryDark,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      
      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.backgroundDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingMd,
        ),
        labelStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryDark),
        hintStyle: AppTextStyles.bodyMedium.withColor(AppColors.textTertiaryDark),
        errorStyle: AppTextStyles.bodySmall.withColor(AppColors.dangerLight),
        floatingLabelStyle: AppTextStyles.labelMedium.withColor(AppColors.primaryTealLight),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.primaryTealLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.dangerLight, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.dangerLight, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          borderSide: const BorderSide(color: AppColors.dividerDark, width: 1),
        ),
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        elevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primaryTealLight,
        unselectedItemColor: AppColors.textTertiaryDark,
        selectedLabelStyle: AppTextStyles.labelSmall,
        unselectedLabelStyle: AppTextStyles.labelSmall,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
      
      // Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        elevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.surfaceDark,
        indicatorColor: AppColors.primaryTealLight.withValues( alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppTextStyles.labelSmall.withColor(AppColors.primaryTealLight);
          }
          return AppTextStyles.labelSmall.withColor(AppColors.textTertiaryDark);
        }),
        iconTheme: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryTealLight, size: AppDimensions.iconMd);
          }
          return const IconThemeData(color: AppColors.textTertiaryDark, size: AppDimensions.iconMd);
        }),
        height: AppDimensions.bottomNavHeight,
      ),
      
      // Tab Bar
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primaryTealLight,
        unselectedLabelColor: AppColors.textTertiaryDark,
        labelStyle: AppTextStyles.labelLarge,
        unselectedLabelStyle: AppTextStyles.labelLarge,
        indicator: UnderlineTabIndicator(
          borderSide: const BorderSide(color: AppColors.primaryTealLight, width: 3),
          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
          insets: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
        ),
        dividerColor: AppColors.dividerDark,
        overlayColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primaryTealLight.withValues( alpha: 0.1);
          }
          return Colors.transparent;
        }),
      ),
      
      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.backgroundDark,
        disabledColor: AppColors.dividerDark,
        selectedColor: AppColors.primaryTealLight.withValues( alpha: 0.16),
        secondarySelectedColor: AppColors.primaryTealLight,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingXs,
        ),
        labelStyle: AppTextStyles.labelMedium.withColor(AppColors.textPrimaryDark),
        secondaryLabelStyle: AppTextStyles.labelMedium.withColor(AppColors.primaryNavy),
        brightness: Brightness.dark,
        elevation: AppDimensions.elevationNone,
        pressElevation: AppDimensions.elevationXs,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          side: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        selectedShadowColor: AppColors.primaryTealLight.withValues( alpha: 0.3),
      ),
      
      // Dialog
      dialogTheme: DialogThemeData(
        elevation: AppDimensions.elevationXl,
        backgroundColor: AppColors.surfaceDark,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        titleTextStyle: AppTextStyles.headlineSmall.withColor(AppColors.textPrimaryDark),
        contentTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryDark),
        alignment: Alignment.center,
      ),
      
      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        elevation: AppDimensions.elevationXl,
        backgroundColor: AppColors.surfaceDark,
        surfaceTintColor: AppColors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusLg),
          ),
        ),
        modalBarrierColor: AppColors.textPrimaryDark.withValues( alpha: 0.5),
        showDragHandle: true,
        dragHandleColor: AppColors.textTertiaryDark,
        dragHandleSize: const Size(36, 4),
      ),
      
      // Snack Bar
      snackBarTheme: SnackBarThemeData(
        elevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.textPrimaryDark.withValues( alpha: 0.9),
        contentTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryDark),
        actionTextColor: AppColors.primaryTealLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerDark,
        thickness: 1,
        space: AppDimensions.spacingMd,
      ),
      
      // List Tile
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingXs,
        ),
        titleTextStyle: AppTextStyles.bodyLarge.withColor(AppColors.textPrimaryDark),
        subtitleTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryDark),
        leadingAndTrailingTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textSecondaryDark),
        iconColor: AppColors.textSecondaryDark,
        selectedColor: AppColors.primaryTealLight,
        selectedTileColor: AppColors.primaryTealLight.withValues( alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        horizontalTitleGap: AppDimensions.spacingMd,
        minVerticalPadding: AppDimensions.spacingSm,
      ),
      
      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimaryDark.withValues( alpha: 0.9),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        textStyle: AppTextStyles.bodySmall.withColor(AppColors.textPrimaryDark),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingSm,
        ),
        verticalOffset: AppDimensions.spacingSm,
        preferBelow: true,
      ),
      
      // Progress Indicators
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primaryTealLight,
        linearTrackColor: AppColors.primaryTealLight.withValues( alpha: 0.2),
        circularTrackColor: AppColors.primaryTealLight.withValues( alpha: 0.2),
      ),
      
      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primaryTealLight,
        inactiveTrackColor: AppColors.primaryTealLight.withValues( alpha: 0.2),
        thumbColor: AppColors.primaryTealLight,
        overlayColor: AppColors.primaryTealLight.withValues( alpha: 0.16),
        valueIndicatorColor: AppColors.primaryTealLight,
        valueIndicatorTextStyle: AppTextStyles.labelSmall.withColor(AppColors.primaryNavy),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      
      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTealLight;
          }
          return AppColors.textTertiaryDark;
        }),
        trackColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTealLight.withValues( alpha: 0.5);
          }
          return AppColors.borderDark;
        }),
        trackOutlineColor: WidgetStateProperty.all(AppColors.transparent),
      ),
      
      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTealLight;
          }
          return AppColors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.primaryNavy),
        side: const BorderSide(color: AppColors.borderDark, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
        ),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      
      // Radio
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTealLight;
          }
          return AppColors.textTertiaryDark;
        }),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: AppDimensions.elevationMd,
        focusElevation: AppDimensions.elevationLg,
        hoverElevation: AppDimensions.elevationLg,
        highlightElevation: AppDimensions.elevationLg,
        backgroundColor: AppColors.primaryTealLight,
        foregroundColor: AppColors.primaryNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        extendedTextStyle: AppTextStyles.labelLarge,
        extendedIconLabelSpacing: AppDimensions.spacingSm,
      ),
      
      // Expansion Tile
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: AppColors.surfaceDark,
        collapsedBackgroundColor: AppColors.surfaceDark,
        textColor: AppColors.textPrimaryDark,
        collapsedTextColor: AppColors.textPrimaryDark,
        iconColor: AppColors.textSecondaryDark,
        collapsedIconColor: AppColors.textSecondaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          side: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          side: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        childrenPadding: const EdgeInsets.all(AppDimensions.spacingMd),
        tilePadding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
      ),
      
      // Data Table
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(AppColors.backgroundDark),
        dataRowColor: WidgetStateProperty.resolveWith((final states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryTealLight.withValues( alpha: 0.12);
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.backgroundDark;
          }
          return AppColors.surfaceDark;
        }),
        headingTextStyle: AppTextStyles.labelMedium.withColor(AppColors.textSecondaryDark),
        dataTextStyle: AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryDark),
        dividerThickness: 1,
        columnSpacing: AppDimensions.spacingLg,
        horizontalMargin: AppDimensions.spacingMd,
      ),
      
      // Popup Menu
      popupMenuTheme: PopupMenuThemeData(
        elevation: AppDimensions.elevationMd,
        color: AppColors.surfaceDark,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: const BorderSide(color: AppColors.borderDark, width: 1),
        ),
        textStyle: AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryDark),
        labelTextStyle: WidgetStateProperty.all(AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryDark)),
      ),
      
      // Search Bar
      searchBarTheme: SearchBarThemeData(
        elevation: WidgetStateProperty.all(AppDimensions.elevationSm),
        backgroundColor: WidgetStateProperty.all(AppColors.backgroundDark),
        hintStyle: WidgetStateProperty.all(AppTextStyles.bodyMedium.withColor(AppColors.textTertiaryDark)),
        textStyle: WidgetStateProperty.all(AppTextStyles.bodyMedium.withColor(AppColors.textPrimaryDark)),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            side: const BorderSide(color: AppColors.borderDark, width: 1),
          ),
        ),
        constraints: const BoxConstraints(minHeight: AppDimensions.fieldHeight),
      ),
      
      // Segmented Button
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((final states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryTealLight;
            }
            return AppColors.backgroundDark;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((final states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryNavy;
            }
            return AppColors.textPrimaryDark;
          }),
          side: WidgetStateProperty.resolveWith((final states) {
            if (states.contains(WidgetState.selected)) {
              return const BorderSide(color: AppColors.primaryTealLight, width: 2);
            }
            return const BorderSide(color: AppColors.borderDark, width: 1);
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
          ),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingSm,
            ),
          ),
          textStyle: WidgetStateProperty.all(AppTextStyles.labelMedium),
        ),
      ),
    );
  }
  
  static TextTheme _buildTextTheme(final Color primary, final Color secondary, final Color tertiary) {
    return TextTheme(
      displayLarge: AppTextStyles.displayLarge.withColor(primary),
      displayMedium: AppTextStyles.displayMedium.withColor(primary),
      displaySmall: AppTextStyles.displaySmall.withColor(primary),
      headlineLarge: AppTextStyles.headlineLarge.withColor(primary),
      headlineMedium: AppTextStyles.headlineMedium.withColor(primary),
      headlineSmall: AppTextStyles.headlineSmall.withColor(primary),
      titleLarge: AppTextStyles.titleLarge.withColor(primary),
      titleMedium: AppTextStyles.titleMedium.withColor(primary),
      titleSmall: AppTextStyles.titleSmall.withColor(primary),
      bodyLarge: AppTextStyles.bodyLarge.withColor(primary),
      bodyMedium: AppTextStyles.bodyMedium.withColor(secondary),
      bodySmall: AppTextStyles.bodySmall.withColor(tertiary),
      labelLarge: AppTextStyles.labelLarge.withColor(primary),
      labelMedium: AppTextStyles.labelMedium.withColor(secondary),
      labelSmall: AppTextStyles.labelSmall.withColor(tertiary),
    );
  }
}