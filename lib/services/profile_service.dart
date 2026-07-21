import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  static final _db = FirebaseFirestore.instance;

  static String get uid => FirebaseAuth.instance.currentUser!.uid;

  static Future<DocumentSnapshot<Map<String, dynamic>>> getProfile() {
    return _db.collection('users').doc(uid).get();
  }

  static Future<void> updateProfile({
    required String name,
    required String phone,
  }) {
    return _db.collection('users').doc(uid).update({
      'name': name.trim(),
      'phone': phone.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}