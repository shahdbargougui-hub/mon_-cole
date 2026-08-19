import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestionnaire réactif de l'état du thème global (Light, Dark, Système).
/// Sauvegarde et restaure la préférence de l'utilisateur via SharedPreferences.
class ThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'app_theme_mode';
  ThemeMode _themeMode = ThemeMode.system;

  /// Retourne le mode de thème actuel.
  ThemeMode get themeMode => _themeMode;

  /// Constructeur de [ThemeProvider] chargeant les préférences locales.
  ThemeProvider() {
    _loadThemeFromPrefs();
  }

  /// Charge le mode de thème sauvegardé depuis le stockage local.
  /// 
  /// @return Future<void>
  Future<void> _loadThemeFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_prefKey);
      if (savedMode != null) {
        if (savedMode == 'light') {
          _themeMode = ThemeMode.light;
        } else if (savedMode == 'dark') {
          _themeMode = ThemeMode.dark;
        } else {
          _themeMode = ThemeMode.system;
        }
        notifyListeners();
      }
    } catch (_) {
      // Ignorer silencieusement si stockage non disponible
    }
  }

  /// Définit et sauvegarde le mode de thème sélectionné par l'utilisateur.
  /// 
  /// @param mode Le nouveau mode de thème (light, dark, system).
  /// @return Future<void>
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, mode.name);
    } catch (_) {}
  }

  /// Bascule entre le mode Clair et le mode Sombre.
  /// 
  /// @param context Le contexte Flutter actif.
  /// @return Future<void>
  Future<void> toggleTheme(BuildContext context) async {
    final isDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    await setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}
