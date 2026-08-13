import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _highContrast = false;
  String _fontSize = 'medium';
  
  ThemeMode get themeMode => _themeMode;
  bool get highContrast => _highContrast;
  String get fontSize => _fontSize;
  
  ThemeProvider() {
    _loadSettings();
  }
  
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeModeString = prefs.getString('theme_mode') ?? 'system';
    switch (themeModeString) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }
    
    _highContrast = prefs.getBool('high_contrast') ?? false;
    _fontSize = prefs.getString('font_size') ?? 'medium';
    
    notifyListeners();
  }
  
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    
    final prefs = await SharedPreferences.getInstance();
    switch (mode) {
      case ThemeMode.light:
        await prefs.setString('theme_mode', 'light');
        break;
      case ThemeMode.dark:
        await prefs.setString('theme_mode', 'dark');
        break;
      case ThemeMode.system:
        await prefs.setString('theme_mode', 'system');
        break;
    }
    
    notifyListeners();
  }
  
  Future<void> setHighContrast(bool value) async {
    _highContrast = value;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('high_contrast', value);
    
    notifyListeners();
  }
  
  Future<void> setFontSize(String size) async {
    _fontSize = size;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('font_size', size);
    
    notifyListeners();
  }
  
  double getFontScaleFactor() {
    switch (_fontSize) {
      case 'small':
        return 0.8;
      case 'large':
        return 1.2;
      case 'xl':
        return 1.4;
      default:
        return 1.0;
    }
  }
}

