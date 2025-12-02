import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget { //це кастомний віджет, який є StatelessWidget (без стану).
  final String text; //text (обов’язковий)
  final VoidCallback onPressed; //onPressed (обов’язковий) — функція типу VoidCallback (тобто функція без параметрів, яка нічого не повертає), що викликається при натисканні кнопки.
  final Color? backgroundColor;

  const CustomButton({
    required this.text, //required: Вказує, що text і onPressed обов’язкові.
    required this.onPressed,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton( //Стандартна кнопка Flutter із "піднятим" ефектом.
      onPressed: onPressed, //передає функцію, яка викликається при натисканні
      style: ElevatedButton.styleFrom( //стиль
        backgroundColor: backgroundColor ?? Color(0xFFD5C1C1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Island Moments',
          fontSize: 18,
        ),
      ),
    );
  }
}