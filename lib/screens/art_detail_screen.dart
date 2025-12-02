import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- ДОДАНО ІМПОРТ
import '../models/art_item.dart';
import '../data/favorites_manager.dart';
import '../utils/app_strings.dart';
import '../services/user_interaction_service.dart'; // <--- Імпорт сервісу

class ArtDetailScreen extends StatefulWidget {
  final ArtItem item;
  const ArtDetailScreen({Key? key, required this.item}) : super(key: key);

  @override
  State<ArtDetailScreen> createState() => _ArtDetailScreenState();
}

class _ArtDetailScreenState extends State<ArtDetailScreen> {
  final UserInteractionService _interactionService = UserInteractionService();
  bool _isSubscribed = false;
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _checkSubscription();
  }

  void _checkSubscription() async {
    // Використовуємо widget.item, щоб отримати доступ до змінних віджета
    if (widget.item.authorId == _currentUserId) return;

    bool sub = await _interactionService.isSubscribed(widget.item.authorId);
    if (mounted) setState(() => _isSubscribed = sub);
  }

  @override
  Widget build(BuildContext context) {
    // ВАЖЛИВО: всюди замінюємо item на widget.item
    final isCollection = widget.item is ArtCollection;
    final photosInCollection = isCollection ? (widget.item as ArtCollection).photos : <ArtPhoto>[];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final textColor = isDark ? Colors.white : Colors.black;
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black87;
    final chipColor = isDark ? const Color(0xFF2C2C2C) : Colors.white.withOpacity(0.9);
    final chipTextColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          // Головне фото
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(
              widget.item.imageUrl, // <--- widget.item
              height: 420,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : Container(
                  height: 420,
                  color: isDark ? Colors.white10 : Colors.black12,
                  child: Center(
                      child: CircularProgressIndicator(
                          color: isDark ? Colors.white : Colors.brown))),
              errorBuilder: (_, __, ___) => Container(
                height: 420,
                color: isDark ? Colors.white10 : Colors.black12,
                child: Icon(Icons.broken_image, size: 80, color: secondaryTextColor),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Заголовок
          Text(widget.item.title, // <--- widget.item
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: textColor)),
          const SizedBox(height: 8),

          // Дата
          Text(
              '${AppStrings.get(context, 'date_label')}: ${DateFormat('dd.MM.yyyy').format(widget.item.date)}', // <--- widget.item
              style: TextStyle(fontSize: 17, color: secondaryTextColor)),
          const SizedBox(height: 20),

          // Опис
          Text(widget.item.description, // <--- widget.item
              style: TextStyle(fontSize: 18, color: textColor, height: 1.6)),
          const SizedBox(height: 28),

          // Теги
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: widget.item.tags.map((tag) => Chip( // <--- widget.item
              label: Text('#$tag', style: TextStyle(color: chipTextColor, fontWeight: FontWeight.w500)),
              backgroundColor: chipColor,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            )).toList(),
          ),
          const SizedBox(height: 30),

          // КНОПКИ: автор (Підписка) + СЕРЦЕ
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Логіка кнопки "Підписатися"
              if (widget.item.authorId != _currentUserId)
                GestureDetector(
                  onTap: () async {
                    await _interactionService.toggleSubscription(widget.item.authorId);
                    setState(() {
                      _isSubscribed = !_isSubscribed;
                    });

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(_isSubscribed ? 'Subscribed!' : 'Unsubscribed'), // Можна додати в AppStrings
                      duration: const Duration(milliseconds: 800),
                      backgroundColor: _isSubscribed ? Colors.green : Colors.grey,
                    ));
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    // Якщо підписані - кнопка ширша
                    width: _isSubscribed ? 130 : 60,
                    height: 60,
                    decoration: BoxDecoration(
                        color: _isSubscribed ? Colors.green[700] : chipColor,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))]
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/autor.png',
                          width: 28, height: 28,
                          color: _isSubscribed ? Colors.white : chipTextColor,
                        ),
                        // Текст, якщо підписані
                        if (_isSubscribed) ...[
                          const SizedBox(width: 8),
                          const Text("Following", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                        ]
                      ],
                    ),
                  ),
                ),
              if (widget.item.authorId != _currentUserId) const SizedBox(width: 20),

              // КРАСИВЕ СЕРЦЕ
              Consumer<FavoritesManager>(
                builder: (context, fav, child) {
                  final bool isFav = fav.isFavorite(widget.item.id); // <--- widget.item

                  return GestureDetector(
                    onTap: () async {
                      await fav.toggleFavorite(widget.item.id); // <--- widget.item
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isFav ? 'Removed from favorites' : 'Added to favorites'),
                          duration: const Duration(milliseconds: 800),
                          backgroundColor: isFav ? Colors.grey[800] : Colors.red,
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: chipColor,
                        shape: BoxShape.circle,
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : chipTextColor,
                        size: 34,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          // Фото в колекції
          if (isCollection && photosInCollection.isNotEmpty) ...[
            const SizedBox(height: 44),
            Text(AppStrings.get(context, 'photos_inside'),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: photosInCollection.length,
              itemBuilder: (context, i) {
                final photo = photosInCollection[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ArtDetailScreen(item: photo))),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      photo.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : Container(
                          color: isDark ? Colors.white10 : Colors.black12,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                      errorBuilder: (_, __, ___) => Container(
                          color: isDark ? Colors.white10 : Colors.black12,
                          child: Icon(Icons.broken_image, color: secondaryTextColor)),
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}