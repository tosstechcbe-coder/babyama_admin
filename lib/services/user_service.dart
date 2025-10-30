import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  /// Create Firebase Auth user + Firestore user profile
  static Future<String> createUserAndProfile({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role, // admin | receptionist | doctor | pharmacist | patient
  }) async {
    // 1️⃣ Create Firebase Auth user
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final uid = cred.user!.uid;

    // 2️⃣ Add Firestore user profile
    final userDoc = {
      'name': name,
      'email': email.trim(),
      'phone': phone.trim(),
      'role': role,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    };
    await _db.collection('users').doc(uid).set(userDoc);

    // 3️⃣ Optional — if role is patient, add in patients collection too
    if (role == 'patient') {
      await _db.collection('patients').doc(uid).set({
        'name': name,
        'email': email.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return uid;
  }
}
