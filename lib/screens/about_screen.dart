import 'package:flutter/material.dart';
import '../utils/app_strings.dart'; // <--- Імпорт перекладів

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- НАЛАШТУВАННЯ ТЕМИ ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFD5C1C1);
    final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor, // Динамічний фон
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppStrings.get(context, 'about_us'), // Локалізація
          style: TextStyle(color: textColor, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor, // Динамічний колір картки
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Title
                  Text(
                    AppStrings.get(context, 'about_title'),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    AppStrings.get(context, 'about_intro'),
                    style: TextStyle(fontSize: 16, height: 1.7, color: subTextColor),
                  ),

                  _buildSection(context, 'about_login_title', 'about_login_desc', textColor, subTextColor),
                  _buildSection(context, 'about_fav_title', 'about_fav_desc', textColor, subTextColor),
                  _buildSection(context, 'about_sub_title', 'about_sub_desc', textColor, subTextColor),
                  _buildSection(context, 'about_content_title', 'about_content_desc', textColor, subTextColor),

                  const SizedBox(height: 40),

                  Center(
                    child: Text(
                      AppStrings.get(context, 'copyright'),
                      style: TextStyle(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Допоміжний метод для створення секцій тексту
  Widget _buildSection(BuildContext context, String titleKey, String descKey, Color titleColor, Color descColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.get(context, titleKey),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: titleColor),
        ),
        const SizedBox(height: 4),
        Text(
          AppStrings.get(context, descKey),
          style: TextStyle(fontSize: 16, height: 1.7, color: descColor),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}