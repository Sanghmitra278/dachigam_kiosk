import 'package:material_ui/material_ui.dart';

/// Colour tokens: forest at dusk, chinar in autumn, Dagwan river.
class K {
  static const ink0 = Color(0xFF0D1F19); // page
  static const ink1 = Color(0xFF13291F); // panels
  static const ink2 = Color(0xFF1B3A2D); // tiles
  static const line = Color(0xFF2D5342);
  static const text = Color(0xFFF1EBDD); // birch bark
  static const muted = Color(0xFFA9B8A5); // lichen
  static const chinar = Color(0xFFE07A36);
  static const chinar2 = Color(0xFFE4A66F);
  static const onChinar = Color(0xFF2A1306);
  static const river = Color(0xFF82B7C9);
  static const alert = Color(0xFFD2483A);
  static const onAlert = Color(0xFFFFF6F2);
  static const gold = Color(0xFFE8C27A);
  static const zoneLow = Color(0xFF4F7A5A);
  static const zoneHigh = Color(0xFF9FB08C);
  static const scrim = Color(0xF7070F0C);
}

/// Size scale. 1.0 = a 540 dp wide portrait screen; a 1080 dp kiosk gets 2.0.
class Sz {
  static double u = 1.0;
  static double f(double v) => v * u;

  // Scale gently across phones, tablets, and large kiosk displays. A 65-inch
  // screen can report a very large logical width; cap the multiplier so text,
  // spacing, and cards do not become oversized.
  static void update(double width) =>
      u = (width / 540).clamp(1.0, 1.8).toDouble();
}

const String fDisplay = 'Alegreya';
const String fBody = 'AlegreyaSans';

TextStyle tDisplay(double size, {Color color = K.text, FontWeight weight = FontWeight.w700}) =>
    TextStyle(fontFamily: fDisplay, fontSize: Sz.f(size), color: color, fontWeight: weight, height: 1.15);

TextStyle tBody(double size, {Color color = K.text, FontWeight weight = FontWeight.w400, FontStyle? style, double height = 1.4}) =>
    TextStyle(fontFamily: fBody, fontSize: Sz.f(size), color: color, fontWeight: weight, fontStyle: style, height: height);

TextStyle tEyebrow({Color color = K.chinar2}) =>
    TextStyle(fontFamily: fBody, fontSize: Sz.f(7.8), color: color, fontWeight: FontWeight.w700, letterSpacing: Sz.f(1.1));

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: K.ink0,
    fontFamily: fBody,
    colorScheme: const ColorScheme.dark(
      primary: K.chinar,
      onPrimary: K.onChinar,
      secondary: K.river,
      surface: K.ink1,
      onSurface: K.text,
      error: K.alert,
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: K.chinar, selectionColor: Color(0x66E07A36)),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: K.ink0,
      border: OutlineInputBorder(borderSide: BorderSide(color: K.line, width: 2)),
      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: K.line, width: 2)),
      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: K.chinar, width: 2)),
    ),
    dividerColor: K.line,
  );
}
