import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../utils/app_strings.dart';


class PendingPhoto {
  String id;
  Uint8List bytes;
  TextEditingController titleCtrl = TextEditingController();
  TextEditingController descCtrl = TextEditingController();
  TextEditingController tagsCtrl = TextEditingController();
  TextEditingController dateDisplayCtrl = TextEditingController();
  DateTime? selectedDate;

  PendingPhoto({required this.bytes}) : id = const Uuid().v4();
}

class AddPhotosToCollectionScreen extends StatefulWidget {
  final String collectionId;
  const AddPhotosToCollectionScreen({Key? key, required this.collectionId}) : super(key: key);

  @override
  State<AddPhotosToCollectionScreen> createState() => _AddPhotosToCollectionScreenState();
}

class _AddPhotosToCollectionScreenState extends State<AddPhotosToCollectionScreen> {
  List<PendingPhoto> _pendingPhotos = [];
  bool _isUploading = false;
  final _formKey = GlobalKey<FormState>();

  Future<void> _pickDateForPhoto(PendingPhoto photo) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        photo.selectedDate = picked;
        photo.dateDisplayCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage();
    if (files.isNotEmpty) {
      for (var file in files) {
        final bytes = await file.readAsBytes();
        setState(() {
          _pendingPhotos.add(PendingPhoto(bytes: bytes));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- НАЛАШТУВАННЯ ТЕМИ ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final hintColor = isDark ? Colors.grey[400] : Colors.grey[700];
    final bottomContainerColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor, // Динамічний фон
      appBar: AppBar(
        title: Text(AppStrings.get(context, 'add_photos_details')), // Локалізація
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: _pendingPhotos.isEmpty
                  ? Center(
                child: TextButton.icon(
                  icon: Icon(Icons.add_a_photo, size: 32, color: textColor),
                  label: Text(
                    AppStrings.get(context, 'select_photos_empty'), // Локалізація
                    style: TextStyle(fontSize: 18, color: textColor),
                  ),
                  onPressed: _pickImages,
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _pendingPhotos.length + 1,
                itemBuilder: (context, index) {
                  if (index == _pendingPhotos.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: OutlinedButton.icon(
                        onPressed: _pickImages,
                        icon: const Icon(Icons.add),
                        label: Text(AppStrings.get(context, 'add_more_photos')), // Локалізація
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          foregroundColor: textColor,
                          side: BorderSide(color: textColor),
                        ),
                      ),
                    );
                  }

                  final photoItem = _pendingPhotos[index];
                  return Card(
                    color: cardColor, // Темна картка
                    margin: const EdgeInsets.only(bottom: 24),
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(photoItem.bytes, width: 80, height: 80, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "${AppStrings.get(context, 'photo_index')} ${index + 1}", // "Photo # 1"
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    _pendingPhotos.removeAt(index);
                                  });
                                },
                              )
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: photoItem.titleCtrl,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: AppStrings.get(context, 'title_label'),
                              labelStyle: TextStyle(color: hintColor),
                              isDense: true,
                            ),
                            validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                          ),
                          TextFormField(
                            controller: photoItem.descCtrl,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: AppStrings.get(context, 'desc_label'),
                              labelStyle: TextStyle(color: hintColor),
                              isDense: true,
                            ),
                            validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                          ),
                          TextFormField(
                            controller: photoItem.tagsCtrl,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: AppStrings.get(context, 'tags_label'),
                              labelStyle: TextStyle(color: hintColor),
                              isDense: true,
                            ),
                            validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                          ),
                          GestureDetector(
                            onTap: () => _pickDateForPhoto(photoItem),
                            child: AbsorbPointer(
                              child: TextFormField(
                                controller: photoItem.dateDisplayCtrl,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  labelText: AppStrings.get(context, 'date_label'),
                                  labelStyle: TextStyle(color: hintColor),
                                  suffixIcon: Icon(Icons.calendar_today, size: 20, color: textColor),
                                  isDense: true,
                                ),
                                validator: (v) => photoItem.selectedDate == null ? AppStrings.get(context, 'required_field') : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: bottomContainerColor, // Динамічний фон нижньої панелі
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, -2))],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD5C1C1), // Фірмовий колір
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _pendingPhotos.isEmpty || _isUploading
                    ? null
                    : () async {
                  if (!_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${AppStrings.get(context, 'required_field')}...")),
                    );
                    return;
                  }

                  setState(() => _isUploading = true);
                  try {
                    final List<Map<String, dynamic>> photosData = [];

                    for (var item in _pendingPhotos) {
                      final fileName = '${const Uuid().v4()}.jpg';
                      await Supabase.instance.client.storage
                          .from('art-photos')
                          .uploadBinary(fileName, item.bytes);

                      final String url =
                          'https://dtqtsknfoqsscviizfyn.supabase.co/storage/v1/object/public/art-photos/$fileName';

                      photosData.add({
                        'id': item.id,
                        'imageUrl': url,
                        'title': item.titleCtrl.text.trim(),
                        'description': item.descCtrl.text.trim(),
                        'tags': item.tagsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                        'date': Timestamp.fromDate(item.selectedDate!),
                      });
                    }

                    await FirebaseFirestore.instance
                        .collection('collections')
                        .doc(widget.collectionId)
                        .update({'photos': FieldValue.arrayUnion(photosData)});

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStrings.get(context, 'success_created')), backgroundColor: Colors.green),
                      );
                      Navigator.pop(context, true);
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${AppStrings.get(context, 'error')}: $e"), backgroundColor: Colors.red),
                    );
                  }
                  setState(() => _isUploading = false);
                },
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  "${AppStrings.get(context, 'save_photos_btn')} (${_pendingPhotos.length})",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}