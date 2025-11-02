import 'package:palmers/core/config/app_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ThemeLocalDataSource {
  Future<String?> getTheme();
  Future<void> saveTheme(String themeName);
}

class ThemeLocalDataSourceImpl implements ThemeLocalDataSource {
  final SharedPreferences sharedPreferences;

  const ThemeLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<String?> getTheme() async {
    return sharedPreferences.getString(AppConfig.themeKey);
  }

  @override
  Future<void> saveTheme(String themeName) async {
    await sharedPreferences.setString(AppConfig.themeKey, themeName);
  }
}
