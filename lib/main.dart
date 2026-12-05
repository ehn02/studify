import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_confetti/flutter_confetti.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'models/planner_task.dart';
part 'models/local_account.dart';
part 'theme/studify_palette.dart';
part 'screens/about_page.dart';
part 'screens/login_page.dart';
part 'screens/splash_page.dart';
part 'screens/home_page.dart';
part 'screens/insights_content.dart';
part 'screens/task_editor.dart';
part 'widgets/task_editor_route.dart';
part 'widgets/preserved_page_route.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PlannerApp());
}

class PlannerApp extends StatefulWidget {
  const PlannerApp({super.key});

  @override
  State<PlannerApp> createState() => _PlannerAppState();
}

class _PlannerAppState extends State<PlannerApp> {
  bool darkMode = false;
  Color selectedColor = StudifyPalette.themeColors.values.first;
  late final Future<void> appearanceReady;
  String? signedInEmail;
  String? signedInName;

  @override
  void initState() {
    super.initState();
    appearanceReady = _loadAppearance();
  }

  Future<void> _loadAppearance() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(LocalAccount.sessionKey);
    final account = email == null ? null : LocalAccount.read(prefs, email);
    if (!mounted) return;
    setState(() {
      if (account?['name'] is String) {
        signedInEmail = LocalAccount.normalizedEmail(email!);
        signedInName = account!['name'] as String;
      }
      darkMode = prefs.getBool('dark_mode') ?? false;
      final savedColor = prefs.getInt('theme_color');
      selectedColor = StudifyPalette.themeColors.values.firstWhere(
        (color) => color.toARGB32() == savedColor,
        orElse: () => StudifyPalette.themeColors.values.first,
      );
    });
  }

  void _changeAppearance(Color color, bool dark) {
    setState(() {
      selectedColor = color;
      darkMode = dark;
    });
    SharedPreferences.getInstance().then((prefs) async {
      await prefs.setBool('dark_mode', dark);
      await prefs.setInt('theme_color', color.toARGB32());
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Studify',
      debugShowCheckedModeBanner: false,
      theme: _appTheme(darkMode, selectedColor),
      home: Theme(
        data: _appTheme(false, StudifyPalette.themeColors.values.first),
        child: SplashPage(
          appearanceReady: appearanceReady,
          loginPageBuilder: () => signedInEmail == null
              ? Theme(
                  data: _appTheme(
                      darkMode, StudifyPalette.themeColors.values.first),
                  child: LoginPage(
                    onAppearanceChanged: _changeAppearance,
                    darkMode: darkMode,
                    selectedColor: selectedColor,
                  ),
                )
              : HomePage(
                  userName: signedInName!,
                  email: signedInEmail!,
                  onAppearanceChanged: _changeAppearance,
                  darkMode: darkMode,
                  selectedColor: selectedColor,
                ),
        ),
      ),
    );
  }
}

ThemeData _appTheme(bool dark, Color selectedColor) {
  final effectiveColor =
      dark ? StudifyPalette.themeColors.values.first : selectedColor;
  final palette = StudifyPalette._(dark, effectiveColor);
  final brightness = dark ? Brightness.dark : Brightness.light;
  final base = ThemeData(useMaterial3: true, brightness: brightness);
  final typography = base.textTheme.apply(
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    bodyColor: palette.text,
    displayColor: palette.text,
  );
  return base.copyWith(
    extensions: [_StudifyThemeColor(effectiveColor)],
    textTheme: typography,
    primaryTextTheme: typography,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: Colors.white,
      secondary: palette.accent,
      onSecondary: Colors.white,
      error: palette.error,
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.text,
      onSurfaceVariant: palette.secondary,
      outline: palette.border,
      outlineVariant: palette.border,
      surfaceContainerHighest: palette.tint,
      surfaceContainerHigh: palette.surface,
    ),
    scaffoldBackgroundColor: palette.background,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.text,
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: palette.border),
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      labelStyle: TextStyle(color: palette.secondary),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.border)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.primary, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
      backgroundColor: palette.primary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    )),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: palette.primary,
      foregroundColor: Colors.white,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.surface,
      elevation: 0,
      indicatorColor: effectiveColor == StudifyPalette.themeColors.values.first
          ? const Color(0xFF004ECC)
          : effectiveColor.withValues(alpha: dark ? 0.55 : 0.85),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? (effectiveColor == StudifyPalette.themeColors.values.first
                    ? Colors.white
                    : palette.primary)
                : palette.secondary,
            size: states.contains(WidgetState.selected) ? 27 : 24,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.secondary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            fontSize: 12,
          )),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? Colors.white
              : palette.secondary),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? palette.primary
              : palette.tint),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? palette.primary
              : palette.secondary),
      trackOutlineWidth: const WidgetStatePropertyAll(1.5),
    ),
    dividerTheme: DividerThemeData(color: palette.border),
  );
}
