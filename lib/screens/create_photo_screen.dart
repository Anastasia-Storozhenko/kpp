import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../utils/app_strings.dart';


import '../bloc/create_item/create_item_bloc.dart';
import '../bloc/create_item/create_item_event.dart';
import '../bloc/create_item/create_item_state.dart';

class CreatePhotoScreen extends StatefulWidget {
  const CreatePhotoScreen({Key? key}) : super(key: key);
  @override
  State<CreatePhotoScreen> createState() => _CreatePhotoScreenState();
}

class _CreatePhotoScreenState extends State<CreatePhotoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagsController = TextEditingController();
  final _dateController = TextEditingController();

  DateTime? _selectedDate;
  Uint8List? _imageBytes;

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Огортаємо екран у BlocProvider, щоб створити Блок
    return BlocProvider(
      create: (context) => CreateItemBloc(),
      // 2. Слухаємо зміни стана (успіх чи помилка)
      child: BlocConsumer<CreateItemBloc, CreateItemState>(
        listener: (context, state) {
          if (state is CreateItemSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.get(context, 'success_created')))
            );
            Navigator.pop(context, true); // Повертаємось назад
          }
          if (state is CreateItemError) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Error: ${state.message}"))
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is CreateItemLoading;

          return Scaffold(
            appBar: AppBar(title: Text(AppStrings.get(context, 'create_title'))),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Вибір фото
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final file = await picker.pickImage(source: ImageSource.gallery);
                        if (file != null) {
                          final bytes = await file.readAsBytes();
                          setState(() => _imageBytes = bytes);
                        }
                      },
                      child: Container(
                        height: 350,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: _imageBytes == null
                            ? Center(child: Text(AppStrings.get(context, 'tap_select_photo'), style: const TextStyle(fontSize: 18, color: Colors.black)))
                            : ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.memory(_imageBytes!, fit: BoxFit.cover)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Поля вводу
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(labelText: AppStrings.get(context, 'title_label')),
                      validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                    ),
                    TextFormField(
                      controller: _descController,
                      decoration: InputDecoration(labelText: AppStrings.get(context, 'desc_label')),
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                    ),
                    TextFormField(
                      controller: _tagsController,
                      decoration: InputDecoration(labelText: AppStrings.get(context, 'tags_label')),
                      validator: (v) => v!.isEmpty ? AppStrings.get(context, 'required_field') : null,
                    ),
                    GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _dateController,
                          decoration: InputDecoration(
                            labelText: AppStrings.get(context, 'date_label'),
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                          validator: (v) => _selectedDate == null ? AppStrings.get(context, 'required_field') : null,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // КНОПКА SAVE
                    ElevatedButton(
                      onPressed: isLoading || _imageBytes == null
                          ? null
                          : () {
                        if (!_formKey.currentState!.validate()) return;

                        // 3. ЗАМІСТЬ РУЧНОГО КОДУ — ВИКЛИКАЄМО ПОДІЮ БЛОКУ
                        final tagsList = _tagsController.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();

                        // Відправляємо подію в Bloc
                        // Саме тут запуститься код з CreateItemBloc:
                        // завантаження, збереження і NOTIFY SUBSCRIBERS
                        context.read<CreateItemBloc>().add(
                            CreatePhotoEvent(
                              _titleController.text.trim(),
                              _descController.text.trim(),
                              tagsList,
                              _selectedDate!,
                              _imageBytes!,
                            )
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        backgroundColor: const Color(0xFFD5C1C1),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(AppStrings.get(context, 'save'), style: const TextStyle(fontSize: 18, color: Colors.black)),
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