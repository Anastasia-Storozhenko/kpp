import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/art_item.dart';

class FavoritesManager extends ChangeNotifier {
  static final FavoritesManager _instance = FavoritesManager._internal();
  factory FavoritesManager() => _instance;
  FavoritesManager._internal();

  final Set<String> _favoriteIds = <String>{};
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Додаємо статуси завантаження
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _currentUserId;

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> init() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    // Слухаємо зміни авторизації
    _auth.authStateChanges().listen((User? user) async {
      if (user == null) {
        // Користувач вийшов
        _currentUserId = null;
        _favoriteIds.clear();
        _isInitialized = true;
        _isLoading = false;
        notifyListeners();
      } else if (_currentUserId != user.uid) {
        // Новий користувач увійшов
        _currentUserId = user.uid;
        await _loadFavorites(user.uid);
      }
    });

    // Завантажуємо для поточного користувача (якщо є)
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      _currentUserId = currentUser.uid;
      await _loadFavorites(currentUser.uid);
    } else {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadFavorites(String uid) async {
    try {
      _isInitialized = false;
      _isLoading = true;
      notifyListeners();

      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists && doc.data()?['favorites'] != null) {
        final List<dynamic> list = doc.data()!['favorites'];
        _favoriteIds.clear();
        _favoriteIds.addAll(list.cast<String>());
      } else {
        _favoriteIds.clear();
      }
    } catch (e) {
      if (kDebugMode) print('Помилка завантаження улюблених: $e');
      _favoriteIds.clear();
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String id) async {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> _saveFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'favorites': _favoriteIds.toList(),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      if (kDebugMode) print('Помилка збереження улюблених: $e');
    }
  }

  Future<void> clear() async {
    _favoriteIds.clear();
    notifyListeners();
    await _saveFavorites();
  }
}