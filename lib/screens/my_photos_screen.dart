import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/art_item.dart';
import '../bloc/art_manage/art_manage_bloc.dart';
import 'author_art_detail_screen.dart';
import '../utils/app_strings.dart'; // <--- Додано імпорт перекладів

class MyPhotosScreen extends StatefulWidget {
  const MyPhotosScreen({Key? key}) : super(key: key);

  @override
  State<MyPhotosScreen> createState() => _MyPhotosScreenState();
}

class _MyPhotosScreenState extends State<MyPhotosScreen> {
  // Змінна, яка запам'ятовує, чи були зміни
  bool _somethingChanged = false;

  @override
  Widget build(BuildContext context) {
    // --- НАЛАШТУВАННЯ ТЕМИ ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);

    return BlocProvider(
      create: (context) => ArtManageBloc(),
      // PopScope перехоплює натискання кнопки "Назад" в AppBar
      child: PopScope(
        canPop: false, // Вимикаємо авто-вихід
        onPopInvoked: (didPop) {
          if (didPop) return;
          // Повертаємо результат на ProfileScreen
          Navigator.pop(context, _somethingChanged);
        },
        child: Scaffold(
          backgroundColor: bgColor, // Динамічний фон
          appBar: AppBar(
            title: Text(AppStrings.get(context, 'my_photos')), // Локалізація
            // Колір AppBar береться з теми, налаштованої в main.dart
          ),
          body: _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    // Колір тексту для повідомлень (порожній список)
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white70 : Colors.black54;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('photos')
          .where('authorId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Text(
              AppStrings.get(context, 'no_photos'), // Локалізація
              style: TextStyle(fontSize: 16, color: textColor),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final photo = ArtPhoto(
              id: docs[i].id,
              title: data['title'] ?? '',
              description: data['description'] ?? '',
              tags: List<String>.from(data['tags'] ?? []),
              date: (data['date'] as Timestamp).toDate(),
              imageUrl: data['imageUrl'] ?? '',
              authorId: data['authorId'] ?? '',
            );

            return GestureDetector(
              onTap: () async {
                // Чекаємо повернення з екрану деталей
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<ArtManageBloc>(),
                      child: AuthorArtDetailScreen(item: photo, collectionName: 'photos'),
                    ),
                  ),
                );

                // Якщо в деталях щось видалили чи змінили -> запам'ятовуємо це
                if (result == true) {
                  setState(() {
                    _somethingChanged = true;
                  });
                }
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  photo.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}