import 'package:flutter/material.dart'; 

class AppStrings {
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'external_gallery': 'External Gallery',
      'about_title': 'ArtGallery',
      'about_intro': 'ArtGallery is a mobile application for art enthusiasts that allows you to store, organize, and share artworks, photos, and creative projects with descriptions, tags, and metadata.\n\nUsers can:\n• Create collections\n• Upload photos\n• Follow artists\n• Receive push notifications\n• Switch themes and languages\n',
      'about_login_title': 'Log In:',
      'about_login_desc': 'On the main screen, tap “Log in”, enter your email and password. If credentials are correct, your profile will open.',
      'about_fav_title': 'Favorites:',
      'about_fav_desc': 'Tap the heart icon under any photo to add it to favorites. View them in your profile.',
      'about_sub_title': 'Subscriptions:',
      'about_sub_desc': 'Tap the bell icon to subscribe to updates.',
      'about_content_title': 'Collections & Photos:',
      'about_content_desc': 'In your profile, tap “Create” buttons to upload content. All content can be edited later.',
      'copyright': '© 2025 ArtGallery. All rights reserved.',

      'add_photos_details': 'Add Photos Details',
      'select_photos_empty': 'Select photos to begin',
      'add_more_photos': 'Add More Photos',
      'photo_index': 'Photo #',
      'save_photos_btn': 'Save Photos',

      'empty_favorites': 'It is empty here',
      'add_favorites_hint': 'Add favorites with a heart',
      // Settings specific
      'settings': 'Settings',
      'appearance': 'Appearance',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'english': 'English',
      'ukrainian': 'Ukrainian',
      // Profile & Menu
      'profile': 'Profile',
      'create_collection': 'Create collection',
      'your_collection': 'Your collection',
      'favorites': 'Favorites',
      'create_photo': 'Create photo',
      'your_photo': 'Your photo',
      'notification': 'Notification',
      'back': 'Back',
      'about_us': 'About us',
      'log_out': 'Log Out',


      // Home
      'search_hint': 'Search by tags',
      'photo': 'Photo',
      'collection': 'Collection',
      'art_gallery': 'ArtGallery',

      // Details & Actions
      'details': 'Details',
      'edit': 'Edit',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'save': 'Save',
      'save_changes': 'Save Changes',
      'delete_confirm_title': 'Delete Item?',
      'delete_confirm_msg': 'This cannot be undone. All data will be lost.',
      'photos_inside': 'Photos inside',
      'tap_to_manage': 'Tap to manage',

      // Creation / Editing
      'create_title': 'Create New',
      'edit_title': 'Edit Item',
      'title_label': 'Title',
      'desc_label': 'Description',
      'tags_label': 'Tags (comma separated)',
      'date_label': 'Date',
      'tap_select_photo': 'Tap to select photo',
      'tap_change_photo': 'Tap image to change',
      'required_field': 'Required',
      'success_created': 'Successfully created!',
      'success_updated': 'Successfully updated!',
      'error': 'Error',

      // Lists
      'no_photos': 'You have no photos yet.',
      'no_collections': 'You have no collections yet.',
      'my_photos': 'My Photos',
      'my_collections': 'My Collections',

      // Auth / Welcome
      'welcome': 'Welcome',
      'login': 'Log In',
      'register': 'Register',
    },
    'uk': {
      'settings': 'Налаштування',
      'appearance': 'Зовнішній вигляд',
      'dark_mode': 'Темна тема',
      'language': 'Мова',
      'english': 'Англійська',
      'ukrainian': 'Українська',
      // Профіль і Меню
      'profile': 'Профіль',
      'create_collection': 'Створити колекцію',
      'your_collection': 'Ваші колекції',
      'favorites': 'Улюблене',
      'create_photo': 'Створити фото',
      'your_photo': 'Ваші фото',
      'notification': 'Сповіщення',
      'back': 'Назад',
      'about_us': 'Про нас',
      'log_out': 'Вийти',


      // Головна
      'search_hint': 'Пошук за тегами',
      'photo': 'Фото',
      'collection': 'Колекція',
      'art_gallery': 'АртГалерея',

      // Деталі і Дії
      'details': 'Деталі',
      'edit': 'Змінити',
      'delete': 'Видалити',
      'cancel': 'Скасувати',
      'save': 'Зберегти',
      'save_changes': 'Зберегти зміни',
      'delete_confirm_title': 'Видалити?',
      'delete_confirm_msg': 'Цю дію неможливо скасувати. Дані будуть втрачені.',
      'photos_inside': 'Фото всередині',
      'tap_to_manage': 'Натисніть для керування',

      // Створення / Редагування
      'create_title': 'Створити нове',
      'edit_title': 'Редагувати',
      'title_label': 'Назва',
      'desc_label': 'Опис',
      'tags_label': 'Теги (через кому)',
      'date_label': 'Дата',
      'tap_select_photo': 'Натисніть, щоб обрати фото',
      'tap_change_photo': 'Натисніть на фото для зміни',
      'required_field': "Обов'язково",
      'success_created': 'Успішно створено!',
      'success_updated': 'Успішно оновлено!',
      'error': 'Помилка',

      // Списки
      'no_photos': 'У вас ще немає фото.',
      'no_collections': 'У вас ще немає колекцій.',
      'my_photos': 'Мої фото',
      'my_collections': 'Мої колекції',

      // Авторизація
      'welcome': 'Ласкаво просимо',
      'login': 'Увійти',
      'register': 'Реєстрація',

      'empty_favorites': 'Тут порожньо',
      'add_favorites_hint': 'Додай улюблені твори серцем',

      'add_photos_details': 'Деталі фотографій',
      'select_photos_empty': 'Оберіть фото для початку',
      'add_more_photos': 'Додати ще фото',
      'photo_index': 'Фото №',
      'save_photos_btn': 'Зберегти фото',

      'about_title': 'ArtGallery',
      'about_intro': 'ArtGallery — це мобільний додаток для поціновувачів мистецтва, що дозволяє зберігати, організовувати та ділитися творами, фотографіями та проектами.\n\nКористувачі можуть:\n• Створювати колекції\n• Завантажувати фото\n• Стежити за митцями\n• Отримувати сповіщення\n• Змінювати теми та мову\n',
      'about_login_title': 'Вхід:',
      'about_login_desc': 'На головному екрані натисніть "Увійти", введіть пошту та пароль. Якщо дані вірні, відкриється ваш профіль.',
      'about_fav_title': 'Улюблене:',
      'about_fav_desc': 'Натисніть на серце під фото, щоб додати до улюблених. Переглядайте їх у своєму профілі.',
      'about_sub_title': 'Підписки:',
      'about_sub_desc': 'Натисніть на дзвіночок, щоб підписатися на оновлення.',
      'about_content_title': 'Колекції та Фото:',
      'about_content_desc': 'У профілі натисніть кнопки "Створити", щоб завантажити контент. Все можна редагувати пізніше.',
      'copyright': '© 2025 ArtGallery. Всі права захищено.',
      'external_gallery': 'Зовнішня галерея',
    },
  };

  static String get(BuildContext context, String key) {
    Locale locale = Localizations.localeOf(context);
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}
