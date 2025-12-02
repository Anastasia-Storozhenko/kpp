import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favorites_manager.dart';
import '../bloc/art_gallery/art_gallery_bloc.dart';
import '../bloc/art_gallery/art_gallery_state.dart';
import '../screens/art_detail_screen.dart';
import '../models/art_item.dart';
import '../utils/app_strings.dart'; // <--- Імпорт перекладів

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- НАЛАШТУВАННЯ ТЕМИ ---
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Кольори
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final textColor = isDark ? Colors.white : Colors.black;
    final iconColor = isDark ? Colors.white : Colors.black;
    final emptyTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor, // Динамічний фон
      appBar: AppBar(
        title: Text(
          AppStrings.get(context, 'favorites'), // Локалізація
          style: TextStyle(color: textColor),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: iconColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<FavoritesManager>(
        builder: (context, favoritesManager, child) {
          final favoriteIds = favoritesManager.favoriteIds;

          return BlocBuilder<ArtGalleryBloc, ArtGalleryState>(
            builder: (context, state) {
              if (state is! ArtGalleryLoadedState) {
                return Center(
                  child: CircularProgressIndicator(
                    color: isDark ? Colors.white : Colors.brown,
                  ),
                );
              }

              // Отримуємо тільки улюблені об'єкти
              final favoriteItems = state.items
                  .where((item) => favoriteIds.contains(item.id))
                  .toList();

              // ПОРОЖНІЙ СТАН
              if (favoriteItems.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 100, color: emptyTextColor),
                      const SizedBox(height: 20),
                      Text(
                        AppStrings.get(context, 'empty_favorites'), // Локалізація
                        style: TextStyle(fontSize: 22, color: emptyTextColor),
                      ),
                      Text(
                        AppStrings.get(context, 'add_favorites_hint'), // Локалізація
                        style: TextStyle(color: emptyTextColor),
                      ),
                    ],
                  ),
                );
              }

              // СІТКА
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: favoriteItems.length,
                itemBuilder: (context, index) {
                  final item = favoriteItems[index];

                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ArtDetailScreen(item: item)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white54,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
                              );
                            },
                          ),

                          // Градієнт для читабельності тексту
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [Colors.black87, Colors.transparent],
                                ),
                              ),
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white, // Текст на фото завжди білий
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}