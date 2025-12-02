import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';
import '../utils/app_strings.dart'; // <--- Імпорт перекладів

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    // Визначаємо кольори залежно від теми для кращого вигляду
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkTheme ? Colors.white : Colors.black;
    final iconColor = isDarkTheme ? Colors.white70 : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(context, 'settings')), // Локалізація заголовка
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final isDark = state.themeMode == ThemeMode.dark;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Секція "Зовнішній вигляд"
              Text(
                AppStrings.get(context, 'appearance'), // Локалізація
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),

              // Перемикач теми
              SwitchListTile(
                title: Text(
                  AppStrings.get(context, 'dark_mode'), // Локалізація
                  style: TextStyle(color: textColor),
                ),
                secondary: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: iconColor
                ),
                value: isDark,
                activeColor: const Color(0xFFD5C1C1), // Ваш фірмовий колір для перемикача
                onChanged: (val) {
                  context.read<SettingsBloc>().add(ToggleThemeEvent(val, userId));
                },
              ),

              const Divider(),
              const SizedBox(height: 10),

              // Секція "Мова"
              Text(
                AppStrings.get(context, 'language'), // Локалізація
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),

              // Вибір Англійської
              ListTile(
                leading: Icon(Icons.language, color: iconColor),
                title: Text(
                  AppStrings.get(context, 'english'), // Локалізація
                  style: TextStyle(color: textColor),
                ),
                trailing: state.locale.languageCode == 'en'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  context.read<SettingsBloc>().add(ChangeLanguageEvent(const Locale('en'), userId));
                },
              ),

              // Вибір Української
              ListTile(
                leading: Icon(Icons.language, color: iconColor),
                title: Text(
                  AppStrings.get(context, 'ukrainian'), // Локалізація
                  style: TextStyle(color: textColor),
                ),
                trailing: state.locale.languageCode == 'uk'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  context.read<SettingsBloc>().add(ChangeLanguageEvent(const Locale('uk'), userId));
                },
              ),
            ],
          );
        },
      ),
    );
  }
}