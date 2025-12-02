import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String hintText; // Підказка всередині поля
  final bool obscureText; // Приховати текст
  final TextEditingController controller; // Контролер для керування текстом
  final String errorText; // Текст помилки
  final bool hasError; // Прапорець
  final String? Function(String?)? validator; // Функція-валідатор для перевірки введених даних

  const CustomTextField({
    required this.hintText,
    this.obscureText = false,
    required this.controller,
    this.errorText = '',
    this.hasError = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    // TextFormField надає додаткові можливості для валідації
    return TextFormField(
      controller: controller, // Контролер
      obscureText: obscureText, // Визначає, чи буде текст прихований
      decoration: InputDecoration(
        hintText: hintText, // Текст-підказка
        errorText: hasError ? errorText : null,
        border: const OutlineInputBorder(),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
      ),
      validator: validator, // Функція для валідації введених даних
    );
  }
}