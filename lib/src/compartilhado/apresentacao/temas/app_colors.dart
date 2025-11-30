import 'package:flutter/material.dart';

class AppColors {
  // Cores de Marca (Brand Colors)
  static const Color neonCyan = Color(0xFF99F5FF);
  static const Color neonPink = Color(0xFFF4C4F3);
  static const Color primaryGreen = Color(0xFF0DF259);

  // Cores Dark Mode (Fundo Escuro)
  static const Color backgroundDark = Color(0xFF1C1C1E); // Cinza muito escuro
  static const Color surfaceDark = Color(0xFF2C2C2E);    // Cards escuros
  static const Color textDark = Colors.white;
  static const Color textSecondaryDark = Colors.grey;

  // Cores Light Mode (Fundo Claro)
  static const Color backgroundLight = Color(0xFFF5F7F8); // Cinza muito claro/branco
  static const Color surfaceLight = Colors.white;         // Cards brancos
  static const Color textLight = Color(0xFF102216);       // Preto/Verde escuro
  static const Color textSecondaryLight = Color(0xFF5B6B61); // Cinza esverdeado

  // Helpers para obter cor baseada no tema
  static Color background(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? backgroundDark : backgroundLight;
  }

  static Color surface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? surfaceDark : surfaceLight;
  }

  static Color textPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? textDark : textLight;
  }

  static Color textSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? textSecondaryDark : textSecondaryLight;
  }
}
