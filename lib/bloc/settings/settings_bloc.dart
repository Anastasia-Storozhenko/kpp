import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  SettingsBloc() : super(const SettingsState()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<ToggleThemeEvent>(_onToggleTheme);
    on<ChangeLanguageEvent>(_onChangeLanguage);
    on<ResetSettingsEvent>(_onResetSettings);
  }

  // 1. СКИДАННЯ ПРИ ВИХОДІ
  void _onResetSettings(ResetSettingsEvent event, Emitter<SettingsState> emit) {
    // Повертаємо чистий дефолтний стан
    emit(const SettingsState(
      themeMode: ThemeMode.light,
      locale: Locale('en'),
      currentUserId: null,
    ));
  }

  // 2. ЗАВАНТАЖЕННЯ ПРИ ВХОДІ
  Future<void> _onLoadSettings(LoadSettingsEvent event, Emitter<SettingsState> emit) async {
    try {
      final doc = await _firestore.collection('users').doc(event.userId).get();

      if (doc.exists) {
        final data = doc.data()!;
        final isDark = data['isDarkMode'] as bool? ?? false;
        final langCode = data['languageCode'] as String? ?? 'en';

        // ВАЖЛИВО: Створюємо стан З НУЛЯ (SettingsState(...)), а не copyWith.
        // Це стирає будь-які "хвости" від попереднього користувача.
        emit(SettingsState(
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          locale: Locale(langCode),
          currentUserId: event.userId, // Фіксуємо, що це налаштування саме ЦЬОГО юзера
        ));
      } else {
        // Якщо це новий користувач (документа немає), ставимо Дефолт (Світла/Eng)
        emit(SettingsState(
          themeMode: ThemeMode.light,
          locale: const Locale('en'),
          currentUserId: event.userId,
        ));
      }
    } catch (e) {
      print("Error loading settings: $e");
      // У разі помилки теж ставимо дефолт, щоб не зависнути
      emit(SettingsState(
        themeMode: ThemeMode.light,
        locale: const Locale('en'),
        currentUserId: event.userId,
      ));
    }
  }

  // 3. ЗМІНА ТЕМИ (Зберігаємо в БД)
  Future<void> _onToggleTheme(ToggleThemeEvent event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(themeMode: event.isDark ? ThemeMode.dark : ThemeMode.light));
    await _firestore.collection('users').doc(event.userId).set({
      'isDarkMode': event.isDark,
    }, SetOptions(merge: true));
  }

  // 4. ЗМІНА МОВИ (Зберігаємо в БД)
  Future<void> _onChangeLanguage(ChangeLanguageEvent event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(locale: event.locale));
    await _firestore.collection('users').doc(event.userId).set({
      'languageCode': event.locale.languageCode,
    }, SetOptions(merge: true));
  }
}