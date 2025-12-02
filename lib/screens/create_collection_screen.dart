import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'add_photos_to_collection_screen.dart';
import '../utils/app_strings.dart';


import '../bloc/create_item/create_item_bloc.dart';
import '../bloc/create_item/create_item_event.dart';
import '../bloc/create_item/create_item_state.dart';

class CreateCollectionScreen extends StatefulWidget {
  const CreateCollectionScreen({Key? key}) : super(key: key);
  @override
  State<CreateCollectionScreen> createState() => _CreateCollectionScreenState();
}

class _CreateCollectionScreenState extends State<CreateCollectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagsController = TextEditingController();
  final _dateController = TextEditingController();

  DateTime? _selectedDate;
  Uint8List? _coverImage;

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final textColor = isDark ? Colors.white : Colors.black;
    final hintColor = isDark ? Colors.grey[400] : Colors.grey[700];
    final cardColor = isDark ? Colors.grey[800] : Colors.grey[300];

    return BlocProvider(
      create: (context) => CreateItemBloc(),
      child: BlocConsumer<CreateItemBloc, CreateItemState>(
        listener: (context, state) {
          if (state is CreateItemSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppStrings.get(context, 'success_created')),
                duration: const Duration(seconds: 2),
              ),
            );

            // Після успішного створення переходимо на додавання фото
            // Потрібно отримати collectionId з події
            if (state.collectionId != null) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AddPhotosToCollectionScreen(collectionId: state.collectionId!),
                ),
              );
            } else {
              Navigator.pop(context, true);
            }
          }
          if (state is CreateItemError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("${AppStrings.get(context, 'error')}: ${state.message}")),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is CreateItemLoading;

          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              title: Text(AppStrings.get(context, 'create_collection')),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Cover Image
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final file = await picker.pickImage(source: ImageSource.gallery);
                        if (file != null) {
                          final bytes = await file.readAsBytes();
                          setState(() => _coverImage = bytes);
                        }
                      },
                      child: Container(
                        height: 250,
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: _coverImage == null
                            ? Center(
                          child: Text(
                            AppStrings.get(context, 'tap_select_photo'),
                            style: TextStyle(fontSize: 18, color: textColor),
                          ),
                        )
                            : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(_coverImage!, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _titleController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: AppStrings.get(context, 'title_label'),
                        labelStyle: TextStyle(color: hintColor),
                      ),
                      validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                    ),
                    TextFormField(
                      controller: _descController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: AppStrings.get(context, 'desc_label'),
                        labelStyle: TextStyle(color: hintColor),
                      ),
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                    ),
                    TextFormField(
                      controller: _tagsController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: AppStrings.get(context, 'tags_label'),
                        labelStyle: TextStyle(color: hintColor),
                      ),
                      validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                    ),

                    // Date Picker Field
                    GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _dateController,
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: AppStrings.get(context, 'date_label'),
                            labelStyle: TextStyle(color: hintColor),
                            suffixIcon: Icon(Icons.calendar_today, color: textColor),
                          ),
                          validator: (v) => _selectedDate == null ? AppStrings.get(context, 'required_field') : null,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // CREATE BUTTON
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD5C1C1),
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: isLoading || _coverImage == null
                          ? null
                          : () {
                        if (!_formKey.currentState!.validate()) return;

                        final tagsList = _tagsController.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();

                        // Відправляємо подію в Bloc (так само як для фото)
                        context.read<CreateItemBloc>().add(
                          CreateCollectionEvent(
                            _titleController.text.trim(),
                            _descController.text.trim(),
                            tagsList,
                            _selectedDate!,
                            _coverImage!,
                          ),
                        );
                      },
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                        AppStrings.get(context, 'save'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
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