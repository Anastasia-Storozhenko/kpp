import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../bloc/art_manage/art_manage_bloc.dart';
import '../bloc/art_manage/art_manage_event.dart';
import '../bloc/art_manage/art_manage_state.dart';
import '../models/art_item.dart';
import '../utils/app_strings.dart';

class EditArtScreen extends StatefulWidget {
  final ArtItem item;
  final String collectionName; // 'photos' or 'collections'

  const EditArtScreen({Key? key, required this.item, required this.collectionName}) : super(key: key);

  @override
  State<EditArtScreen> createState() => _EditArtScreenState();
}

class _EditArtScreenState extends State<EditArtScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _tagsCtrl;
  late TextEditingController _dateCtrl;
  DateTime? _selectedDate;
  Uint8List? _newImageBytes;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.title);
    _descCtrl = TextEditingController(text: widget.item.description);
    _tagsCtrl = TextEditingController(text: widget.item.tags.join(', '));
    _selectedDate = widget.item.date;
    _dateCtrl = TextEditingController(text: DateFormat('yyyy-MM-dd').format(widget.item.date));
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() => _newImageBytes = bytes);
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- НАЛАШТУВАННЯ ТЕМИ ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final textColor = isDark ? Colors.white : Colors.black;
    final hintColor = isDark ? Colors.grey[400] : Colors.grey[700];

    return BlocListener<ArtManageBloc, ArtManageState>(
      listener: (context, state) {
        if (state is ArtManageSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppStrings.get(context, 'success_updated'))) // Локалізація
          );
          Navigator.pop(context, true); // Повертаємо true для оновлення
        } else if (state is ArtManageError) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red)
          );
        }
      },
      child: Scaffold(
        backgroundColor: bgColor, // Динамічний фон
        appBar: AppBar(
          title: Text(AppStrings.get(context, 'edit_title')), // Локалізація
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Вибір картинки
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12)
                  ),
                  child: _newImageBytes != null
                      ? Image.memory(_newImageBytes!, fit: BoxFit.cover)
                      : Image.network(widget.item.imageUrl, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.get(context, 'tap_change_photo'), // Локалізація
                style: TextStyle(color: hintColor),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _titleCtrl,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: AppStrings.get(context, 'title_label'),
                  labelStyle: TextStyle(color: hintColor),
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _descCtrl,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: AppStrings.get(context, 'desc_label'),
                  labelStyle: TextStyle(color: hintColor),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _tagsCtrl,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: AppStrings.get(context, 'tags_label'),
                  labelStyle: TextStyle(color: hintColor),
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _pickDate,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: AppStrings.get(context, 'date_label'),
                  labelStyle: TextStyle(color: hintColor),
                  suffixIcon: Icon(Icons.calendar_today, color: textColor),
                ),
              ),
              const SizedBox(height: 30),

              // Кнопка Зберегти
              BlocBuilder<ArtManageBloc, ArtManageState>(
                builder: (context, state) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD5C1C1), // Фірмовий колір
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: state is ArtManageLoading
                        ? null
                        : () {
                      context.read<ArtManageBloc>().add(UpdateArtItemEvent(
                        id: widget.item.id,
                        collectionName: widget.collectionName,
                        currentImageUrl: widget.item.imageUrl,
                        newTitle: _titleCtrl.text,
                        newDesc: _descCtrl.text,
                        newTags: _tagsCtrl.text.split(',').map((e) => e.trim()).toList(),
                        newDate: _selectedDate!,
                        newImageBytes: _newImageBytes,
                      ));
                    },
                    child: state is ArtManageLoading
                        ? const CircularProgressIndicator()
                        : Text(
                      AppStrings.get(context, 'save_changes'), // Локалізація
                      style: const TextStyle(color: Colors.black),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}