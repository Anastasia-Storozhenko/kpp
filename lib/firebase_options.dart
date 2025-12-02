
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// Клас, що містить конфігураційні налаштування Firebase для різних платформ
class DefaultFirebaseOptions {

  // Гетер, який повертає відповідні налаштування Firebase для поточної платформи
  static FirebaseOptions get currentPlatform {
    // Перевірка чи додаток запущено на веб-платформі
    if (kIsWeb) {
      return web; // Повертаємо веб-конфігурацію
    }

    // Для мобільних та десктопних платформ використовуємо defaultTargetPlatform
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android; // Конфігурація для Android

      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );

      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );

      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );

      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );

      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // КОНФІГУРАЦІЯ ДЛЯ WEB-ПЛАТФОРМИ
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAUBS5k38LgtI3QaAX11EUcz7IiMwLITSM",
    // Ключ API для автентифікації запитів до Firebase сервісів

    appId: "1:1073460179265:web:e61f656c9f03dda39eb1c0",
    // Унікальний ідентифікатор додатка в Firebase

    messagingSenderId: "1073460179265",
    // Ідентифікатор відправника для Firebase Cloud Messaging (сповіщення)

    projectId: "artgallery-59a47",
    // Унікальний ідентифікатор проекту в Firebase

    authDomain: "artgallery-59a47.firebaseapp.com",
    // Домен для автентифікації Firebase (використовується для веб)

    storageBucket: "artgallery-59a47.firebasestorage.app",
    // URL для зберігання файлів у Firebase Storage

    measurementId: "G-XJN0HGJNE0",
    // Ідентифікатор для Google Analytics (відстеження аналітики)
  );

  // КОНФІГУРАЦІЯ ДЛЯ ANDROID-ПЛАТФОРМИ
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAJ-0k-w805nuLA3LOR4NkK247qjfYER6Y",
    // Android-specific API key

    appId: "1:1073460179265:android:f05eaa66dcc8f5f89eb1c0",
    // Android-specific app identifier

    messagingSenderId: "1073460179265",
    // Ідентифікатор відправника для FCM на Android

    projectId: "artgallery-59a47",


    storageBucket: "artgallery-59a47.firebasestorage.app",
    // Сховище для файлів на Android
  );
}