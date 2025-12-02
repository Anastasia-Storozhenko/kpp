import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;
  final String? currentUserId; // <--- ОБОВ'ЯЗКОВЕ ПОЛЕ

  const SettingsState({
    this.themeMode = ThemeMode.light,
    this.locale = const Locale('en'),
    this.currentUserId,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    String? currentUserId,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      currentUserId: currentUserId ?? this.currentUserId,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale, currentUserId];
}