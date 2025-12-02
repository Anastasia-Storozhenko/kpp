// lib/widgets/art_grid_view.dart
//ArtGridView - це головний віджет для відображення сітки художніх робіт у галереї.
//Відображення сітки з картками мистецьких робіт
// Фільтрація за типом (Фото/Колекція)
// Пошук по назві та тегах
// Pull-to-refresh для оновлення даних
// Обробка різних станів (завантаження, помилка, успіх)
//Використовує BLoC pattern для управління станом
// BlocBuilder для реактивного оновлення UI
// Обробка подій через ArtGalleryBloc

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/art_gallery/art_gallery_bloc.dart';
import '../bloc/art_gallery/art_gallery_state.dart';
import '../models/art_item.dart';
import '../screens/art_detail_screen.dart';
import '../bloc/art_gallery/art_gallery_event.dart';

// Клас віджету для відображення сітки мистецьких об'єктів
class ArtGridView extends StatelessWidget {
  // Параметр для фільтрації за типом (Photo/Collection)
  final String selectedType;
  // Параметр для пошукового запиту
  final String searchQuery;

  // Конструктор класу
  const ArtGridView({
    Key? key,
    required this.selectedType,
    required this.searchQuery,
  }) : super(key: key);


  @override
  Widget build(BuildContext context) {
    // Використання BlocBuilder для реактивного оновлення інтерфейсу
    return BlocBuilder<ArtGalleryBloc, ArtGalleryState>(

      builder: (context, state) {

        print('BlocBuilder: поточний стан = ${state.runtimeType}');

        // Перевірка: якщо стан - завантаження
        if (state is ArtGalleryLoadingState) {
          // Відображення індикатора завантаження
          return const Center(
            child: CircularProgressIndicator(color: Colors.white), // Білий круговий індикатор
          );
        }

        // Перевірка: якщо стан - помилка
        if (state is ArtGalleryErrorState) {
          // Відображення повідомлення про помилку
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // Центрування по вертикалі
              children: [
                const Icon(Icons.wifi_off, size: 80, color: Colors.white70),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    // Подія для повторного завантаження даних
                    context.read<ArtGalleryBloc>().add(LoadArtItemsEvent());
                  },
                  child: const Text("Спробувати ще раз"),
                ),
              ],
            ),
          );
        }

        // Перевірка: якщо стан - успішне завантаження
        if (state is ArtGalleryLoadedState) {
          // Створення копії списку об'єктів для безпечного фільтрування
          List<ArtItem> items = List.from(state.items);

          // Фільтрація за типом: Photo
          if (selectedType == 'Photo') {
            // Залишаємо тільки об'єкти, які НЕ є колекціями
            items = items.where((item) => item.runtimeType != ArtCollection).toList();
          }
          // Фільтрація за типом: Collection
          else if (selectedType == 'Collection') {
            // Залишаємо тільки об'єкти типу колекція
            items = items.where((item) => item.runtimeType == ArtCollection).toList();
          }

          // Фільтрація за пошуковим запитом (якщо він не пустий)
          if (searchQuery.isNotEmpty) {
            // Приведення запиту до нижнього регістру для нечутливого пошуку
            final query = searchQuery.toLowerCase();
            // Фільтрація по тегах
            items = items.where((item) {
              return item.title.toLowerCase().contains(query) || // Пошук в назві
                  item.tags.any((tag) => tag.toLowerCase().contains(query)); // Пошук в тегах
            }).toList();
          }

          // Перевірка: якщо після фільтрації список пустий
          if (items.isEmpty) {
            // Відображення повідомлення "Нічого не знайдено"
            return const Center(
              child: Text(
                "Нічого не знайдено", // Текст повідомлення
                style: TextStyle(color: Colors.white70, fontSize: 20), // Стиль тексту
              ),
            );
          }


          return RefreshIndicator(
            // Обробник події оновлення (pull-to-refresh)
            onRefresh: () async {
              // Відправка події оновлення даних
              context.read<ArtGalleryBloc>().add(RefreshArtItemsEvent());
            },
            // Сітка для відображення об'єктів
            child: GridView.builder(
              padding: const EdgeInsets.all(16), // Внутрішні відступи сітки
              // Налаштування сітки
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,           // Кількість колонок
                crossAxisSpacing: 12,        // Відступ між колонками
                mainAxisSpacing: 12,         // Відступ між рядками
                childAspectRatio: 0.8,       // Співвідношення сторін карточки
              ),
              itemCount: items.length, // Кількість елементів у сітці

              itemBuilder: (context, index) {
                final item = items[index]; // Поточний об'єкт
                return GestureDetector(
                  // Обробник кліку по карточці
                  onTap: () {
                    // Навігація до екрану детального перегляду
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArtDetailScreen(item: item), // Передача об'єкта
                      ),
                    );
                  },

                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16), // Радіус закруглення
                    child: Stack(
                      fit: StackFit.expand, // Заповнення всієї доступної області
                      children: [
                        // Основне зображення об'єкта
                        Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(child: CircularProgressIndicator(color: Colors.white54));
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(Icons.broken_image, color: Colors.white70, size: 40),
                            );
                          },
                        ),
                        // Затемнений напис знизу
                        Align(
                          alignment: Alignment.bottomCenter, // Вирівнювання по низу
                          child: Container(
                            width: double.infinity, // Ширина на всю карточку
                            padding: const EdgeInsets.all(12), // Внутрішні відступи
                            // Градієнтний фон для кращої читабельності тексту
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter, // Початок градієнта
                                end: Alignment.topCenter,      // Кінець градієнта
                                colors: [Colors.black87, Colors.transparent], // Кольори
                              ),
                            ),
                            // Назва об'єкта
                            child: Text(
                              item.title, // Текст назви
                              style: const TextStyle(
                                color: Colors.white,      // Колір тексту
                                fontWeight: FontWeight.bold, // Жирний шрифт
                                fontSize: 14,             // Розмір шрифту
                              ),
                              maxLines: 2,                // Максимум 2 рядки
                              overflow: TextOverflow.ellipsis, // Три крапки якщо не вміщується
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }

        // Запасний варіант (початковий стан)
        return const Center(
          child: Text("Завантаження...", style: TextStyle(color: Colors.white)), // Текст завантаження
        );
      },
    );
  }
}