import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> saveScanResult({
    required String disease,
    required double confidence,
    required String severity,
    required String treatment,
    required String prevention,
    String? imagePath,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).collection('scan_history').add({
      'disease': disease,
      'confidence': confidence,
      'severity': severity,
      'treatment': treatment,
      'prevention': prevention,
      'imagePath': imagePath,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
