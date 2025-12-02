import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/art_item.dart';
import '../bloc/art_manage/art_manage_bloc.dart';
import '../bloc/art_manage/art_manage_event.dart';
import '../bloc/art_manage/art_manage_state.dart';
import '../utils/app_strings.dart';
import 'edit_art_screen.dart';
import 'edit_inner_photo_screen.dart'; // <--- ВАЖЛИВО: Імпорт екрану редагування

class AuthorArtDetailScreen extends StatefulWidget {
  final ArtItem item;
  final String collectionName;
  const AuthorArtDetailScreen({Key? key, required this.item, required this.collectionName}) : super(key: key);
  @override State<AuthorArtDetailScreen> createState() => _AuthorArtDetailScreenState();
}

class _AuthorArtDetailScreenState extends State<AuthorArtDetailScreen> {
  bool _wasModified = false;

  void _confirmDeleteMain(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get(context, 'delete_confirm_title')),
        content: Text(AppStrings.get(context, 'delete_confirm_msg')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.get(context, 'cancel'))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ArtManageBloc>().add(DeleteArtItemEvent(
                id: widget.item.id,
                imageUrl: widget.item.imageUrl,
                collectionName: widget.collectionName,
              ));
            },
            child: Text(AppStrings.get(context, 'delete'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deleteInnerPhoto(BuildContext context, Map<String, dynamic> photoData) {
    context.read<ArtManageBloc>().add(DeleteInnerPhotoEvent(
      collectionId: widget.item.id,
      innerPhotoId: photoData['id'],
      innerPhotoUrl: photoData['imageUrl'],
    ));
    setState(() => _wasModified = true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(context, _wasModified);
      },
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection(widget.collectionName).doc(widget.item.id).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final currentTitle = data['title'] ?? widget.item.title;
          final currentDesc = data['description'] ?? widget.item.description;
          final currentImage = (widget.collectionName == 'collections') ? (data['coverImageUrl'] ?? widget.item.imageUrl) : (data['imageUrl'] ?? widget.item.imageUrl);
          final date = (data['date'] as Timestamp).toDate();
          final tags = List<String>.from(data['tags'] ?? []);
          final List<dynamic> innerPhotos = (widget.collectionName == 'collections') ? (data['photos'] ?? []) : [];

          return BlocListener<ArtManageBloc, ArtManageState>(
            listener: (context, state) {
              if (state is ArtManageSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
                if (state.message.contains("Item deleted")) {
                  Navigator.pop(context, true);
                }
              } else if (state is ArtManageError) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error), backgroundColor: Colors.red));
              }
            },
            child: Scaffold(
              backgroundColor: bgColor, // Адаптивний фон
              appBar: AppBar(
                title: Text(AppStrings.get(context, 'details')),
                leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context, _wasModified)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider.value(value: context.read<ArtManageBloc>(), child: EditArtScreen(item: widget.item, collectionName: widget.collectionName))));
                      if (result == true) setState(() => _wasModified = true);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDeleteMain(context),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(currentImage, width: double.infinity, height: 250, fit: BoxFit.cover),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(currentTitle, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
                          Text(DateFormat('yyyy-MM-dd').format(date), style: const TextStyle(color: Colors.grey)),
                          const SizedBox(height: 10),
                          Text(currentDesc, style: TextStyle(fontSize: 16, color: textColor)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: tags.map((t) => Chip(
                              label: Text("#$t"),
                              backgroundColor: const Color(0xFFD5C1C1),
                            )).toList(),
                          ),
                        ],
                      ),
                    ),
                    if (widget.collectionName == 'collections' && innerPhotos.isNotEmpty) ...[
                      const Divider(thickness: 2),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text(
                            "${AppStrings.get(context, 'photos_inside')} (${innerPhotos.length})",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)
                        ),
                      ),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: innerPhotos.length,
                        itemBuilder: (context, index) {
                          final photo = innerPhotos[index];
                          return Card(
                            color: cardColor, // Адаптивна картка
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              leading: ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.network(photo['imageUrl'], width: 60, height: 60, fit: BoxFit.cover)),
                              title: Text(photo['title'] ?? 'No Title', style: TextStyle(color: textColor)),
                              subtitle: Text(photo['description'] ?? '', style: TextStyle(color: textColor.withOpacity(0.7))),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () {
                                      // ВІДКРИВАЄМО ПОВНОЦІННИЙ ЕКРАН РЕДАГУВАННЯ
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BlocProvider.value(
                                            value: context.read<ArtManageBloc>(),
                                            child: EditInnerPhotoScreen(
                                              collectionId: widget.item.id,
                                              photoData: photo, // Передаємо дані фото
                                            ),
                                          ),
                                        ),
                                      ).then((result) {
                                        if (result == true) setState(() => _wasModified = true);
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteInnerPhoto(context, photo),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}