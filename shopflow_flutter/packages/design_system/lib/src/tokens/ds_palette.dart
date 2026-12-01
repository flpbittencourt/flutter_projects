import 'package:material_ui/material_ui.dart';

/// **Camada 1 — Tokens de referência (primitivos).**
///
/// Valores crus, sem significado de uso: apenas "qual é esta cor".
/// Nenhum widget deve usar [DsPalette] diretamente; ela só alimenta as
/// marcas (`DsBrand`) e os tokens semânticos (`DsColorTokens`).
abstract final class DsPalette {
  // Neutros
  static const slate800 = Color(0xFF1E293B);
  static const slate500 = Color(0xFF64748B);

  // Matizes de marca
  static const indigo600 = Color(0xFF4F46E5);
  static const sky700 = Color(0xFF0369A1);
  static const emerald700 = Color(0xFF047857);
  static const rose700 = Color(0xFFBE123C);
  static const violet600 = Color(0xFF7C3AED);

  // Matizes de destaque (accent)
  static const orange500 = Color(0xFFF97316);
  static const amber500 = Color(0xFFF59E0B);
  static const amber600 = Color(0xFFD97706);
  static const cyan500 = Color(0xFF06B6D4);
  static const pink500 = Color(0xFFEC4899);

  // Status (tom para fundo claro / tom para fundo escuro)
  static const green600 = Color(0xFF16A34A);
  static const green400 = Color(0xFF4ADE80);
  static const yellow500 = Color(0xFFEAB308);
  static const yellow300 = Color(0xFFFDE047);
  static const red600 = Color(0xFFDC2626);
  static const red400 = Color(0xFFF87171);
  static const blue600 = Color(0xFF2563EB);
  static const blue400 = Color(0xFF60A5FA);
}
