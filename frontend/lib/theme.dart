import 'package:flutter/material.dart';

/// Brand colours: deep espresso brown with a copper accent and a warm gold,
/// on a cream page. (The names are kept so every page follows the palette:
/// brandDeep is the espresso, brandPurple the copper accent, brandPink the
/// lighter end of the brand gradient.)
const Color brandDeep = Color(0xFF3B2217);
const Color brandPurple = Color(0xFF8F4F33);
const Color brandPink = Color(0xFF7C4B3A);

/// The darkest brown. It is the bottom of the side menu.
const Color brandNight = Color(0xFF1D100B);

/// The warm gold of a lit window in a dorm at night. It is used only for
/// small highlights (the selected tab, a lit window), so it stays special.
const Color lampAmber = Color(0xFFF0B94F);

/// Neutral colours: a warm cream page, dark brown ink for text, and a quiet
/// border, so white cards stand out and the espresso stays the main colour.
const Color pageBackground = Color(0xFFF6F1EA);
const Color inkDark = Color(0xFF2B1B14);
const Color inkSoft = Color(0xFF75645A);
const Color lineSoft = Color(0xFFE8DED2);

/// Font families. The files live in assets/fonts and are listed in pubspec.yaml.
/// [uiFont] is used for all normal text, [displayFont] for big titles and
/// numbers. If a font file is missing, Flutter falls back to its default font.
const String uiFont = 'PlusJakartaSans';
const String displayFont = 'PlayfairDisplay';

/// Spacing and corner sizes shared by the whole app.
const double spaceS = 8;
const double spaceM = 16;
const double spaceL = 24;
const double radiusM = 16;
const double radiusL = 22;

/// Widest a page may grow on a big screen (the side bar stays on the left).
const double pageMaxWidth = 1200;

/// Speed of the small animations (hover, press, tab change).
const Duration motionFast = Duration(milliseconds: 160);
const Duration motionMedium = Duration(milliseconds: 280);
const Curve motionCurve = Curves.easeOutCubic;

/// True when the device asks for no motion. Every animation in the app checks
/// this and shows the final state at once.
bool reducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Rounded look shared by pop-up dialogs.
const ShapeBorder dialogShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(radiusL)),
);

/// Title style shared by pop-up dialogs.
const TextStyle dialogTitleStyle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w700,
  color: inkDark,
);

const LinearGradient brandGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [brandDeep, brandPink],
);

/// The dark gradient of the side menu.
const LinearGradient nightGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [brandDeep, brandNight],
);

/// Soft brown shadow shared by cards (a little deeper, so cards lift).
const List<BoxShadow> softShadow = [
  BoxShadow(color: Color(0x1F3B2217), blurRadius: 24, offset: Offset(0, 10)),
];

/// White rounded card look used across the app.
BoxDecoration cardDecoration({Color color = Colors.white}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radiusL),
    border: Border.all(color: lineSoft),
    boxShadow: softShadow,
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: brandDeep).copyWith(
    primary: brandDeep,
    onPrimary: Colors.white,
    surfaceContainerHigh: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: uiFont,
    colorScheme: scheme,
    scaffoldBackgroundColor: pageBackground,
    // A soft copper wash when the mouse is over something clickable.
    hoverColor: brandPurple.withValues(alpha: 0.06),
    splashColor: brandPurple.withValues(alpha: 0.10),
    // Bold, tight headings give every page a clear top.
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.3),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.2),
    ),
    // Screens open with a smooth zoom, the same on every device.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
      },
    ),
    // Messages float above the page as rounded brown pills.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: brandDeep,
      actionTextColor: lampAmber,
      contentTextStyle: TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    // Pill shaped buttons. The main button rises a little with a copper glow
    // when the mouse is over it, and sinks back when it is pressed.
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder()),
        textStyle: const WidgetStatePropertyAll<TextStyle>(
          TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ),
        shadowColor: const WidgetStatePropertyAll<Color>(brandPurple),
        elevation: WidgetStateProperty.resolveWith<double>((states) {
          if (states.contains(WidgetState.pressed)) return 0;
          if (states.contains(WidgetState.hovered)) return 6;
          return 0;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        foregroundColor: brandDeep,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        side: BorderSide(color: brandDeep.withValues(alpha: 0.35)),
      ),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 350),
      decoration: BoxDecoration(
        color: brandDeep,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      textStyle: TextStyle(color: Colors.white, fontSize: 12),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radiusL)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: lineSoft, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: brandPurple),
  );
}

InputDecoration fieldDecoration(
  String label, {
  IconData? icon,
  Widget? suffix,
  String? hint,
  bool alignLabelWithHint = false,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    alignLabelWithHint: alignLabelWithHint,
    prefixIcon: icon == null ? null : Icon(icon),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    hoverColor: brandPurple.withValues(alpha: 0.04),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: lineSoft),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: lineSoft),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: brandPurple, width: 2),
    ),
  );
}

/// App bar with the brand gradient, for screens opened on top of the app.
PreferredSizeWidget brandAppBar(String title) {
  return AppBar(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    foregroundColor: Colors.white,
    // Solid brown underneath, so the white title is readable even if the
    // gradient is not drawn. The gradient fills the whole bar on top of it.
    backgroundColor: brandDeep,
    scrolledUnderElevation: 0,
    flexibleSpace: const SizedBox.expand(
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: brandGradient),
      ),
    ),
  );
}
