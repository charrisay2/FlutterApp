import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/user_settings.dart';
import '../../firebase/firebase_config.dart';
import '../local/seed_data.dart';

/// Creates the `users/{uid}` document on first sign-in and (optionally) fills
/// the account with the demo dataset so the dashboard is not empty.
///
/// Controlled by [FirebaseConfig.seedDemoDataOnFirstLogin].
class FirestoreSeeder {
  const FirestoreSeeder._();

  static Future<void> ensureUserData(AppUser user) async {
    final db = FirebaseFirestore.instance;
    final userRef = db.collection('users').doc(user.id);

    DocumentSnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await userRef.get();
    } catch (error) {
      debugPrint('[TaskFlow] cannot read user document: $error');
      return;
    }

    final data = snapshot.data() ?? const <String, dynamic>{};
    final alreadySeeded = data['seeded'] == true;

    // Keep the profile fresh on every login (name / avatar can change).
    await userRef.set({
      'displayName': user.displayName,
      'email': user.email,
      'photoUrl': user.photoUrl,
      'lastLoginAt': DateTime.now().toIso8601String(),
      if (!snapshot.exists) 'createdAt': DateTime.now().toIso8601String(),
      if (!alreadySeeded && FirebaseConfig.seedDemoDataOnFirstLogin)
        'seeded': true,
    }, SetOptions(merge: true));

    if (alreadySeeded || !FirebaseConfig.seedDemoDataOnFirstLogin) return;

    await _seed(db, user.id);
  }

  static Future<void> _seed(FirebaseFirestore db, String uid) async {
    final now = DateTime.now();
    final batch = db.batch();
    final root = db.collection('users').doc(uid);

    void writeAll<T>(
      String collection,
      List<T> items,
      String Function(T) idOf,
      Map<String, dynamic> Function(T) toJson,
    ) {
      for (final item in items) {
        batch.set(root.collection(collection).doc(idOf(item)), toJson(item));
      }
    }

    writeAll(
      'projects',
      SeedData.projects(now),
      (p) => p.id,
      (p) => p.toJson(),
    );
    writeAll('tasks', SeedData.tasks(now), (t) => t.id, (t) => t.toJson());
    writeAll('notes', SeedData.notes(now), (n) => n.id, (n) => n.toJson());
    writeAll(
      'focus_sessions',
      SeedData.sessions(now),
      (s) => s.id,
      (s) => s.toJson(),
    );
    writeAll(
      'notifications',
      SeedData.notifications(now),
      (n) => n.id,
      (n) => n.toJson(),
    );
    batch.set(
      root.collection('settings').doc('preferences'),
      const UserSettings().toJson(),
    );

    try {
      await batch.commit();
      debugPrint('[TaskFlow] seeded demo data for $uid');
    } catch (error) {
      debugPrint('[TaskFlow] seeding failed: $error');
    }
  }

  /// Deletes every document under `users/{uid}` (Settings → "Reset demo data").
  static Future<void> wipeUserData(String uid) async {
    final db = FirebaseFirestore.instance;
    const collections = [
      'tasks',
      'projects',
      'notes',
      'focus_sessions',
      'notifications',
      'settings',
    ];
    for (final name in collections) {
      final docs = await db.collection('users').doc(uid).collection(name).get();
      if (docs.docs.isEmpty) continue;
      final batch = db.batch();
      for (final doc in docs.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await db.collection('users').doc(uid).set({
      'seeded': false,
    }, SetOptions(merge: true));
  }
}
