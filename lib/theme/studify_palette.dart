part of '../main.dart';

class StudifyPalette {
  const StudifyPalette._(this.dark);
  final bool dark;

  static StudifyPalette of(BuildContext context) =>
      StudifyPalette._(Theme.of(context).brightness == Brightness.dark);

  Color get primary => dark ? const Color(0xFF3385FF) : const Color(0xFF0066FF);
  Color get accent => dark ? const Color(0xFF0066FF) : const Color(0xFF004ECC);
  Color get tint => dark ? const Color(0x1F0066FF) : const Color(0xFFEBF3FF);
  Color get background =>
      dark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC);
  Color get surface => dark ? const Color(0xFF161F30) : Colors.white;
  Color get border => dark ? const Color(0xFF24324A) : const Color(0xFFEBF3FF);
  Color get text => dark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
  Color get secondary =>
      dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get success => dark ? const Color(0xFF34D399) : const Color(0xFF10B981);
  Color get warning => dark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
  Color get error => dark ? const Color(0xFFF87171) : const Color(0xFFEF4444);
}
