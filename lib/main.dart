import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ВАЖЛИВО: Ховаємо User з Supabase, щоб не було конфлікту з Firebase User
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/favorites_manager.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'firebase_options.dart';

// Імпорти Блоків
import 'bloc/art_gallery/art_gallery_bloc.dart';
import 'bloc/art_gallery/art_gallery_event.dart';
import 'bloc/settings/settings_bloc.dart';
import 'bloc/settings/settings_event.dart';
import 'bloc/settings/settings_state.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Supabase
  await Supabase.initialize(
    url: 'https://dtqtsknfoqsscviizfyn.supabase.co',
    anonKey: 'sb_publishable_31_56KC05IJSZjZA1PQ98Q_AUiRWPve',
  );

  // 3. Sentry + запуск
  await SentryFlutter.init(
        (options) {
      options.dsn =
      'https://d51fc7b7205d2dc46568e72f5e735d1e@o4510321706926080.ingest.us.sentry.io/4510321708433408';
      options.tracesSampleRate = 1.0;
    },
    appRunner: () => runApp(const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Провайдер улюблених - тепер без попередньої ініціалізації
        ChangeNotifierProvider(
          create: (_) => FavoritesManager()..init(),
          lazy: false, // Важливо: створюємо відразу
        ),

        // Блок Галереї
        BlocProvider(
          create: (_) => ArtGalleryBloc()..add(LoadArtItemsEvent()),
        ),

        // Блок Налаштувань
        BlocProvider<SettingsBloc>(
          create: (context) => SettingsBloc(),
        ),
      ],
      // Слухаємо зміни налаштувань (тема/мова)
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'ArtGallery',
            debugShowCheckedModeBanner: false,

            // --- ТЕМИ ---
            themeMode: settingsState.themeMode,

            // Світла тема
            theme: ThemeData(
              primarySwatch: Colors.brown,
              fontFamily: 'Roboto',
              scaffoldBackgroundColor: const Color(0xFFD5C1C1),
              brightness: Brightness.light,
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFD5C1C1),
                foregroundColor: Colors.black,
                elevation: 0,
              ),
            ),

            // Темна тема
            darkTheme: ThemeData(
              primarySwatch: Colors.brown,
              fontFamily: 'Roboto',
              scaffoldBackgroundColor: const Color(0xFF1E1E1E),
              brightness: Brightness.dark,
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF2C2C2C),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              cardColor: const Color(0xFF2C2C2C),
            ),

            // --- ЛОКАЛІЗАЦІЯ ---
            locale: settingsState.locale,
            supportedLocales: const [
              Locale('en', ''),
              Locale('uk', ''),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            // AuthWrapper керує входом та завантаженням налаштувань
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // 1. Поки Firebase ініціалізується
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }

        final user = authSnapshot.data;

        // Слухаємо SettingsBloc
        return BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settingsState) {
            // СЦЕНАРІЙ А: Користувач ЗАЛОГІНЕНИЙ
            if (user != null) {
              // Перевіряємо: чи завантажені налаштування саме для ЦЬОГО користувача?
              bool isSettingsLoadedForCurrentUser = settingsState.currentUserId == user.uid;

              if (!isSettingsLoadedForCurrentUser) {
                // Якщо ID не співпадають (або null), запускаємо завантаження
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.read<SettingsBloc>().state.currentUserId != user.uid) {
                    context.read<SettingsBloc>().add(LoadSettingsEvent(user.uid));
                  }
                });

                return _buildLoadingScreen();
              }

              // ТУТ ДОДАЄМО ПЕРЕВІРКУ ДЛЯ FAVORITES
              // Використовуємо Consumer для очікування ініціалізації улюблених
              return Consumer<FavoritesManager>(
                builder: (context, favoritesManager, child) {
                  // Перевіряємо, чи FavoritesManager вже завантажив дані
                  if (!favoritesManager.isInitialized) {
                    return _buildLoadingScreen();
                  }

                  // ВСЕ ГОТОВО: налаштування та улюблені завантажені
                  return const HomeScreen();
                },
              );
            }

            // СЦЕНАРІЙ Б: Користувач НЕ ЗАЛОГІНЕНИЙ (або вийшов)
            else {
              // Якщо в пам'яті висять чиїсь налаштування -> скидаємо їх
              if (settingsState.currentUserId != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<SettingsBloc>().add(ResetSettingsEvent());
                });
              }

              return WelcomeScreen();
            }
          },
        );
      },
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              'Завантаження...',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}