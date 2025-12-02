import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // <--- ВАЖЛИВО: Для context.read
import 'package:art_gallery/screens/welcome_screen.dart';
import '../data/favorites_manager.dart';
import '../utils/app_strings.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';
import 'create_photo_screen.dart';
import 'create_collection_screen.dart';
import 'my_photos_screen.dart';
import 'my_collections_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'external_art_screen.dart';
// <--- ВАЖЛИВО: Імпорти вашого Блоку Налаштувань
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _hasChanges = false;

  String getUserNameFromEmail(String email) {
    return email.split('@')[0];
  }

  Future<void> _navigateAndCheckChanges(Widget page) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (result == true) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Отримуємо тему для кольорів (щоб працювала темна тема)
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1); // Змінив темний колір на більш приємний
    final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white; // Замість 1E1E1E для кращого контрасту
    final textColor = isDark ? Colors.white : Colors.black;
    final buttonColor = const Color(0xFFD5C1C1); // Залишаємо фірмовий колір кнопок

    String userName = _auth.currentUser?.email != null
        ? getUserNameFromEmail(_auth.currentUser!.email!)
        : 'Guest';

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get(context, 'art_gallery'), // Використовуємо ключ 'art_gallery' замість хардкоду
                  style: TextStyle(fontSize: 24, fontStyle: FontStyle.italic, color: textColor),
                ),
              ],
            ),
          ),

          Expanded(
            child: Center(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Аватар + Олівець (Налаштування)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey,
                          child: Icon(Icons.person, size: 50, color: Colors.white),
                        ),
                        Positioned(
                          bottom: 5,
                          right: 5,
                          child: GestureDetector(
                            onTap: () {
                              // Перехід на SettingsScreen
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: buttonColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Image.asset('assets/icons/pencil.png', width: 30, height: 30),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(userName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 40),

                    // РЯДОК 1 (Локалізовано)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildProfileButton(
                          AppStrings.get(context, 'create_collection'),
                          'assets/icons/create_collection.png',
                          onTap: () => _navigateAndCheckChanges(const CreateCollectionScreen()),
                        ),
                        _buildProfileButton(
                          AppStrings.get(context, 'your_collection'),
                          'assets/icons/create_collection.png',
                          onTap: () => _navigateAndCheckChanges(const MyCollectionsScreen()),
                        ),
                        _buildProfileButton(
                          AppStrings.get(context, 'favorites'),
                          'assets/icons/fav.png',
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen())),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // РЯДОК 2 (Локалізовано)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildProfileButton(
                          AppStrings.get(context, 'create_photo'),
                          'assets/icons/create_photo.png',
                          onTap: () => _navigateAndCheckChanges(const CreatePhotoScreen()),
                        ),
                        _buildProfileButton(
                          AppStrings.get(context, 'your_photo'),
                          'assets/icons/create_photo.png',
                          onTap: () => _navigateAndCheckChanges(const MyPhotosScreen()),
                        ),
                        _buildProfileButton(
                          AppStrings.get(context, 'notification'),
                          'assets/icons/bell.png',
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), // <--- Додали перехід
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // РЯДОК 3 (Локалізовано Back, About, Logout)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Button Back
                        Container(
                          width: 300,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context, _hasChanges);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Text(
                              AppStrings.get(context, 'back'),
                              style: const TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),

                        // Button About Us
                        _buildProfileButton(
                          AppStrings.get(context, 'about_us'),
                          'assets/icons/about_us.png',
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
                        ),

                        _buildProfileButton(
                          AppStrings.get(context, 'external_gallery'),
                          'assets/icons/about_us.png',
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExternalArtScreen())),
                        ),

                        // Button Log Out
                        Container(
                          width: 300,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: () async {
                              // 1. Спочатку явно скидаємо налаштування в Блоці (тепер працює завдяки імпортам)
                              context.read<SettingsBloc>().add(ResetSettingsEvent());

                              // 2. Очищаємо локальні дані
                              //FavoritesManager().clear();

                              // 3. Виходимо з Firebase
                              await FirebaseAuth.instance.signOut();

                              // 4. Переходимо на вітальний екран
                              if (context.mounted) {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(builder: (_) => WelcomeScreen()),
                                      (route) => false,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              elevation: 4,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.logout, color: textColor, size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  AppStrings.get(context, 'log_out'),
                                  style: TextStyle(fontSize: 18, color: textColor, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileButton(String label, String iconPath, {VoidCallback? onTap}) {
    return Container(
      width: 300,
      height: 60,
      child: ElevatedButton(
        onPressed: onTap ?? () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD5C1C1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(iconPath, width: 70, height: 70, color: Colors.black),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}