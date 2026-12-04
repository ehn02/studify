part of '../main.dart';

class _StudifyThemeColor extends ThemeExtension<_StudifyThemeColor> {
  const _StudifyThemeColor(this.value);

  final Color value;

  @override
  _StudifyThemeColor copyWith({Color? value}) =>
      _StudifyThemeColor(value ?? this.value);

  @override
  _StudifyThemeColor lerp(
      covariant ThemeExtension<_StudifyThemeColor>? other, double t) {
    if (other is! _StudifyThemeColor) return this;
    return _StudifyThemeColor(Color.lerp(value, other.value, t)!);
  }
}

class StudifyPalette {
  const StudifyPalette._(this.dark, this.selectedColor);
  final bool dark;
  final Color selectedColor;

  static const themeColors = <String, Color>{
    'Studify Blue': Color(0xFF0066FF),
    'Pastel Blue': Color(0xFFB9DDF5),
    'Lavender': Color(0xFFDCCBFA),
    'Sage Green': Color(0xFFCDE8D3),
    'Pastel Pink': Color(0xFFF6D2E1),
    'Soft Peach': Color(0xFFFFDCC8),
  };

  static StudifyPalette of(BuildContext context) => StudifyPalette._(
        Theme.of(context).brightness == Brightness.dark,
        Theme.of(context).extension<_StudifyThemeColor>()?.value ??
            themeColors.values.first,
      );

  Color get primary => selectedColor == const Color(0xFF0066FF)
      ? (dark ? const Color(0xFF3385FF) : const Color(0xFF0066FF))
      : Color.lerp(selectedColor, Colors.black, 0.55)!;
  Color get accent => selectedColor == const Color(0xFF0066FF)
      ? (dark ? const Color(0xFF0066FF) : const Color(0xFF004ECC))
      : primary;
  Color get tint => selectedColor == const Color(0xFF0066FF)
      ? (dark ? const Color(0x1F0066FF) : const Color(0xFFEBF3FF))
      : selectedColor.withValues(alpha: dark ? 0.24 : 0.55);
  Color get background => selectedColor == const Color(0xFF0066FF)
      ? (dark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC))
      : Color.lerp(dark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC),
          selectedColor, dark ? 0.12 : 0.22)!;
  Color get surface => selectedColor == const Color(0xFF0066FF)
      ? (dark ? const Color(0xFF161F30) : Colors.white)
      : Color.lerp(dark ? const Color(0xFF161F30) : Colors.white, selectedColor,
          dark ? 0.10 : 0.10)!;
  Color get border => selectedColor == const Color(0xFF0066FF)
      ? (dark ? const Color(0xFF24324A) : const Color(0xFFEBF3FF))
      : selectedColor.withValues(alpha: dark ? 0.45 : 0.8);
  Color get text => dark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
  Color get secondary =>
      dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get success => dark ? const Color(0xFF34D399) : const Color(0xFF10B981);
  Color get warning => dark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
  Color get error => dark ? const Color(0xFFF87171) : const Color(0xFFEF4444);
}
