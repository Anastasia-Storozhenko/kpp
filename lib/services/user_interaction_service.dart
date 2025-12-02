import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserInteractionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ... методи isSubscribed та toggleSubscription залишаються ті самі ...
  Future<bool> isSubscribed(String authorId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return false;
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return false;
    final List<dynamic> subs = doc.data()?['subscriptions'] ?? [];
    return subs.contains(authorId);
  }

  Future<void> toggleSubscription(String authorId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    final userRef = _firestore.collection('users').doc(userId);
    final doc = await userRef.get();
    if (doc.exists) {
      final List<dynamic> subs = doc.data()?['subscriptions'] ?? [];
      if (subs.contains(authorId)) {
        await userRef.update({'subscriptions': FieldValue.arrayRemove([authorId])});
      } else {
        await userRef.update({'subscriptions': FieldValue.arrayUnion([authorId])});
      }
    } else {
      await userRef.set({'subscriptions': [authorId]}, SetOptions(merge: true));
    }
  }

  // --- ЛОГІКА СПОВІЩЕНЬ З ПРИНТАМИ ---
  Future<void> notifySubscribers({
    required String newPostTitle,
    required String newPostId,
    required String postType,
  }) async {
    final currentUserId = _auth.currentUser?.uid;
    final currentUserEmail = _auth.currentUser?.email; // Для імені автора

    if (currentUserId == null) {
      print("⚠️ SERVICE: Немає поточного користувача!");
      return;
    }

    print("🔍 SERVICE: Шукаємо підписників для автора ID: $currentUserId");

    try {
      // Запит: знайти всіх юзерів, де в полі subscriptions є мій ID
      final querySnapshot = await _firestore
          .collection('users')
          .where('subscriptions', arrayContains: currentUserId)
          .get();

      print("👥 SERVICE: Знайдено підписників: ${querySnapshot.docs.length}");

      if (querySnapshot.docs.isEmpty) {
        print("ℹ️ SERVICE: Ніхто не підписаний на цього автора.");
        return;
      }

      final batch = _firestore.batch();
      final authorName = currentUserEmail?.split('@')[0] ?? 'Author';

      for (var doc in querySnapshot.docs) {
        final subscriberId = doc.id;
        print(" -> SERVICE: Готуємо сповіщення для користувача: $subscriberId");

        final notifRef = _firestore
            .collection('users')
            .doc(subscriberId)
            .collection('notifications')
            .doc(); // Генеруємо новий ID для сповіщення

        batch.set(notifRef, {
          'title': 'New Art from $authorName!',
          'body': 'Check out "$newPostTitle"',
          'authorId': currentUserId,
          'itemId': newPostId,
          'type': postType,
          'isRead': false,
          'date': Timestamp.now(),
        });
      }

      await batch.commit();
      print("🚀 SERVICE: Успішно відправлено ${querySnapshot.docs.length} сповіщень!");

    } catch (e) {
      print("❌ SERVICE ERROR: Помилка при відправці: $e");
    }
  }
}