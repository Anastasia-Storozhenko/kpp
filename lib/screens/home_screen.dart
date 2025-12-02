import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/art_gallery/art_gallery_bloc.dart';
import '../bloc/art_gallery/art_gallery_event.dart';
import '../utils/app_strings.dart'; // <---
import 'profile_screen.dart';
import '../widgets/art_grid_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedTypeKey = 'photo'; // Використовуємо ключі для логіки
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() { setState(() {}); });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArtGalleryBloc>().add(LoadArtItemsEvent());
    });
  }

  Future<void> _goToProfile() async {
    final bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
    if (result == true && mounted) {
      context.read<ArtGalleryBloc>().add(RefreshArtItemsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- ТЕМНА ТЕМА ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final containerColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final iconColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor, // Динамічний фон
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      AppStrings.get(context, 'art_gallery'), // Локалізація
                      style: TextStyle(
                        fontSize: 32,
                        fontFamily: 'Island Moments',
                        color: textColor, // Динамічний колір
                      ),
                    ),
                  ),

                  Expanded(
                    child: Center(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: containerColor,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Image.asset(
                                'assets/icons/loop.png',
                                width: 20, height: 20,
                                color: iconColor, // Фарбуємо іконку
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 180,
                              child: TextField(
                                controller: _searchController,
                                style: TextStyle(fontSize: 14, color: textColor),
                                decoration: InputDecoration(
                                  hintText: AppStrings.get(context, 'search_hint'), // Локалізація
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(color: isDark ? Colors.grey : Colors.grey, fontSize: 14),
                                  contentPadding: const EdgeInsets.only(bottom: 12),
                                ),
                              ),
                            ),
                            Container(width: 1, height: 24, color: Colors.grey[300]),
                            SizedBox(
                              width: 120,
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedTypeKey,
                                  isExpanded: true,
                                  dropdownColor: containerColor,
                                  style: TextStyle(fontSize: 14, color: textColor),
                                  // Тут важливий момент: value - це ключ ('photo'), а text - переклад
                                  items: [
                                    DropdownMenuItem(value: 'photo', child: Padding(padding: const EdgeInsets.only(left: 8), child: Text(AppStrings.get(context, 'photo')))),
                                    DropdownMenuItem(value: 'collection', child: Padding(padding: const EdgeInsets.only(left: 8), child: Text(AppStrings.get(context, 'collection')))),
                                  ],
                                  onChanged: (val) => setState(() => _selectedTypeKey = val!),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: _goToProfile,
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: containerColor, shape: BoxShape.circle),
                        child: Center(
                          child: Image.asset('assets/icons/profile_icon.png', width: 20, height: 20, color: iconColor),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<ArtGalleryBloc>().add(RefreshArtItemsEvent());
                },
                child: ArtGridView(
                  // Передаємо 'Photo' або 'Collection' для сумісності з вашою старою логікою,
                  // але бажано в ArtGridView теж переробити логіку на ключі.
                  // Поки залишимо так, бо це UI фільтр.
                  selectedType: _selectedTypeKey == 'photo' ? 'Photo' : 'Collection',
                  searchQuery: _searchController.text.toLowerCase(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}