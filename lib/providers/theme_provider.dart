import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoading = true;
  static const String _themePrefKey = 'theme_mode';

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLightMode => _themeMode == ThemeMode.light;
  bool get isSystemMode => _themeMode == ThemeMode.system;
  bool get isLoading => _isLoading;

  ThemeProvider() {
    _loadThemeFromPrefs();
  }

  /// Charge le thème sauvegardé depuis les préférences
  Future<void> _loadThemeFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeModeString = prefs.getString(_themePrefKey);

      if (themeModeString != null) {
        _themeMode = ThemeMode.values.firstWhere(
          (mode) => mode.toString() == themeModeString,
          orElse: () => ThemeMode.light,
        );
      }

      _isLoading = false;
      notifyListeners();
      _updateSystemUIOverlay();
    } catch (e) {
      debugPrint('Erreur lors du chargement du thème: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Bascule entre mode clair et sombre
  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    _updateSystemUIOverlay();
    await _saveThemeToPrefs();
  }

  /// Définit le thème manuellement
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _updateSystemUIOverlay();
    await _saveThemeToPrefs();
  }

  /// Sauvegarde le thème dans les préférences
  Future<void> _saveThemeToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themePrefKey, _themeMode.toString());
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde du thème: $e');
    }
  }

  /// Met à jour la couleur de la barre de statut selon le thème
  void _updateSystemUIOverlay() {
    final brightness =
        _themeMode == ThemeMode.dark ? Brightness.light : Brightness.dark;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness,
        systemNavigationBarColor: _themeMode == ThemeMode.dark
            ? const Color(0xFF1F2937) // slate800
            : const Color(0xFFE0F2FE), // sky50
        systemNavigationBarIconBrightness: brightness,
      ),
    );
  }

  /// Réinitialise le thème au mode système
  Future<void> resetToSystem() async {
    await setThemeMode(ThemeMode.system);
  }
}
