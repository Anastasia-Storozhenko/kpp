import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'login_screen.dart';
import 'registration_screen.dart';

class WelcomeScreen extends StatelessWidget {
  // ЕКЗЕМПЛЯР FIREBASE ANALYTICS ДЛЯ ВІДСТЕЖЕННЯ ПОДІ
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  // КОНСТРУКТОР - ВИКЛИКАЄ ЛОГУВАННЯ ПЕРЕГЛЯДУ ЕКРАНУ
  WelcomeScreen() {
    _logScreenView();
  }

  // МЕТОД ДЛЯ ЛОГУВАННЯ ПЕРЕГЛЯДУ ЕКРАНУ В FIREBASE ANALYTICS
  void _logScreenView() async {
    try {
      await analytics.logScreenView(
        screenName: 'WelcomeScreen', // Назва екрану для аналітики
        screenClass: 'WelcomeScreen', // Клас екрану для групування
      );
      print('WelcomeScreen viewed - logged to Firebase Analytics');
    } catch (e) {
      print('Error logging screen view: $e');
    }
  }

  // МЕТОД ДЛЯ ЛОГУВАННЯ КЛІКІВ ПО КНОПКАХ
  void _logButtonClick(String buttonName) async {
    try {
      await analytics.logEvent(
        name: 'welcome_button_click', // Назва події
        parameters: {
          'button_name': buttonName, // Яка кнопка була натиснута
          'screen': 'WelcomeScreen'   // На якому екрані
        },
      );
      print('Button clicked - logged to Firebase Analytics');
    } catch (e) {
      print('Error logging button click: $e');
    }
  }

  // МЕТОД ДЛЯ ЛОГУВАННЯ НАВІГАЦІЇ МІЖ ЕКРАНАМИ
  void _logNavigation(String destinationScreen) async {
    try {
      await analytics.logEvent(
        name: 'welcome_navigation',
        parameters: {
          'from_screen': 'WelcomeScreen',    // Звідки переходимо
          'to_screen': destinationScreen,    // Куди переходимо
          'action': 'navigate',              // Тип дії
        },
      );
    } catch (e) {
      print('Error logging navigation: $e');
    }
  }

  // МЕТОД ДЛЯ ЛОГУВАННЯ ЗАГАЛЬНИХ ВЗАЄМОДІЙ КОРИСТУВАЧА
  void _logAppInteraction(String interactionType) async {
    try {
      await analytics.logEvent(
        name: 'app_interaction',
        parameters: {
          'interaction_type': interactionType, // Тип взаємодії
          'screen': 'WelcomeScreen'           // Екран взаємодії
        },
      );
    } catch (e) {
      print('Error logging app interaction: $e');
    }
  }


  // МЕТОД ДЛЯ ТЕСТУВАННЯ SENTRY (ВІДЛОВЛЕННЯ ПОМИЛОК)
  Future<void> _generateTestCrash() async {
    try {
      // НАЛАШТУВАННЯ КОНТЕКСТУ ПОМИЛКИ ДЛЯ SENTRY
      await Sentry.configureScope((scope) async {
        scope.setTag('project_id', '4510321708433408'); // ID проекту
        scope.setTag('screen', 'WelcomeScreen');        // Екран помилки
        scope.setExtra('user_action', 'test_crash_button'); // Дія користувача
      });

      // ГЕНЕРАЦІЯ ТЕСТОВОЇ ПОМИЛКИ
      throw Exception('Test Sentry error: This is a deliberate crash for Web testing - Project ID: 4510321708433408');
    } catch (e, stackTrace) {
      // ВІДПРАВКА ПОМИЛКИ ДО SENTRY
      await Sentry.captureException(e, stackTrace: stackTrace);
      print('Test crash logged to Sentry: $e');

      // ЗАТРИМКА ДЛЯ ГАРАНТІЇ ВІДПРАВКИ ПОМИЛКИ
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFD5C1C1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // ВИРІВНЮВАННЯ ПО ЦЕНТРУ
          children: [
            // ЗАГОЛОВОК ДОДАТКУ
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'ArtGallery',
                style: TextStyle(
                  fontSize: 32,
                  color: Colors.black,
                ),
              ),
            ),

            // ЗОБРАЖЕННЯ ПРИВІТАННЯ
            Container(
              height: MediaQuery.of(context).size.height * 0.5, // 50% висоти екрану
              width: MediaQuery.of(context).size.width * 0.8,   // 80% ширини екрану
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20), // ЗАКРУГЛЕНІ КУТИ
                child: Image.asset(
                  'assets/welcome_image.png', // ШЛЯХ ДО ЗОБРАЖЕННЯ
                  fit: BoxFit.cover, // РОЗТЯГНУТИ НА ВЕСЬ КОНТЕЙНЕР
                ),
              ),
            ),

            // ТЕКСТ ТА КНОПКИ
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // ПІДЗАГОЛОВОК
                  const Text(
                    'The best works of art',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20), // ВІДСТУП

                  // РЯД КНОПОК
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // КНОПКА "LOG IN"
                      ElevatedButton(
                        onPressed: () {
                          // ЛОГУВАННЯ ВСІХ ПОДІЙ ПЕРЕД НАВІГАЦІЄЮ
                          _logButtonClick('login_button');
                          _logNavigation('LoginScreen');
                          _logAppInteraction('login_initiated');

                          // ПЕРЕХІД НА ЕКРАН ЛОГІНУ
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => LoginScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, // БІЛИЙ ФОН
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20), // ЗАКРУГЛЕНІ КУТИ
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        ),
                        child: const Text(
                          'LOG IN',
                          style: TextStyle(
                            color: Colors.black, // ЧОРНИЙ ТЕКСТ
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15), // ВІДСТУП МІЖ КНОПКАМИ

                      // КНОПКА "SIGN UP"
                      ElevatedButton(
                        onPressed: () {
                          // ЛОГУВАННЯ ВСІХ ПОДІЙ ПЕРЕД НАВІГАЦІЄЮ
                          _logButtonClick('signup_button');
                          _logNavigation('RegistrationScreen');
                          _logAppInteraction('signup_initiated');

                          // ДОДАТКОВЕ ЛОГУВАННЯ ДЛЯ РЕЄСТРАЦІЇ
                          analytics.logEvent(
                            name: 'registration_started',
                            parameters: {
                              'method': 'email',
                              'screen': 'WelcomeScreen',
                            },
                          );

                          // ПЕРЕХІД НА ЕКРАН РЕЄСТРАЦІЇ
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => RegistrationScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, // БІЛИЙ ФОН
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20), // ЗАКРУГЛЕНІ КУТИ
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        ),
                        child: const Text(
                          'SIGN UP',
                          style: TextStyle(
                            color: Colors.black, // ЧОРНИЙ ТЕКСТ
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}