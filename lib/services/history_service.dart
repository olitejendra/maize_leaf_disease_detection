import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/disease_model.dart';

class HistoryService {
  static Future<void> saveScan({
    required DiseaseInfo disease,
    required double confidence,
    String? imagePath,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('scan_history')
        .add({
      'id': disease.id,
      'name': disease.name,
      'scientificName': disease.scientificName,
      'severity': disease.severity,
      'description': disease.description,
      'symptoms': disease.symptoms,
      'causes': disease.causes,
      'suggestions': disease.suggestions,
      'treatment': disease.treatment,
      'prevention': disease.prevention,
      'confidence': confidence,
      'imagePath': imagePath,
      'isHealthy': disease.isHealthy,
      'colorHex': disease.colorHex,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}