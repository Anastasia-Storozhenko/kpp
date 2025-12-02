import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {
  final String userId;
  const LoadSettingsEvent(this.userId);
}

class ToggleThemeEvent extends SettingsEvent {
  final bool isDark;
  final String userId;
  const ToggleThemeEvent(this.isDark, this.userId);
}

class ChangeLanguageEvent extends SettingsEvent {
  final Locale locale;
  final String userId;
  const ChangeLanguageEvent(this.locale, this.userId);
}

// --- ДОДАНО НОВУ ПОДІЮ ---
class ResetSettingsEvent extends SettingsEvent {}