import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/art_item.dart';
import '../bloc/art_manage/art_manage_bloc.dart';
import 'author_art_detail_screen.dart';
import '../utils/app_strings.dart'; // <--- Додано імпорт перекладів

class MyCollectionsScreen extends StatefulWidget {
  const MyCollectionsScreen({Key? key}) : super(key: key);

  @override
  State<MyCollectionsScreen> createState() => _MyCollectionsScreenState();
}

class _MyCollectionsScreenState extends State<MyCollectionsScreen> {
  bool _somethingChanged = false;

  @override
  Widget build(BuildContext context) {
    // --- НАЛАШТУВАННЯ ТЕМИ ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);

    return BlocProvider(
      create: (context) => ArtManageBloc(),
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (didPop) return;
          Navigator.pop(context, _somethingChanged);
        },
        child: Scaffold(
          backgroundColor: bgColor, // Динамічний фон
          appBar: AppBar(
            title: Text(AppStrings.get(context, 'my_collections')), // Локалізація
          ),
          body: _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    // Кольори для тексту та карток залежно від теми
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subtitleColor = isDark ? Colors.white70 : Colors.grey;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('collections')
          .where('authorId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              AppStrings.get(context, 'no_collections'), // Локалізація
              style: TextStyle(fontSize: 16, color: textColor),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final doc = docs[i];
            final data = doc.data() as Map<String, dynamic>;
            final collection = ArtCollection(
              id: doc.id,
              title: data['title'] ?? '',
              description: data['description'] ?? '',
              tags: List<String>.from(data['tags'] ?? []),
              date: (data['date'] as Timestamp).toDate(),
              imageUrl: data['coverImageUrl'] ?? '',
              photos: [],
              authorId: data['authorId'] ?? '',
            );
            final photosCount = (data['photos'] as List?)?.length ?? 0;

            return GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<ArtManageBloc>(),
                      child: AuthorArtDetailScreen(item: collection, collectionName: 'collections'),
                    ),
                  ),
                );

                if (result == true) {
                  setState(() => _somethingChanged = true);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor, // Динамічний колір картки
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Image.network(
                          collection.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              collection.title,
                              style: TextStyle(fontWeight: FontWeight.bold, color: textColor), // Динамічний текст
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis
                          ),
                          Text(
                            "$photosCount ${AppStrings.get(context, 'photo').toLowerCase()}", // "5 фото"
                            style: TextStyle(color: subtitleColor, fontSize: 12),
                          ),
                        ],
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
  }
}