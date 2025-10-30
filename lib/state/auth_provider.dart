import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/role.dart';

/// Represents the current authenticated user and their role
class AuthState {
  final User? user;
  final Role? role;

  bool get isLoggedIn => user != null;
  const AuthState({this.user, this.role});
}

/// Auth provider notifier
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream for auth state changes — renamed (fixes conflict)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Login with email + password
  Future<void> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) throw Exception("User not found.");

      // ✅ Fetch role from Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        throw Exception("User document not found in Firestore!");
      }

      final roleString = userDoc['role'] as String? ?? 'receptionist';
      final role = Role.values.firstWhere(
        (r) => r.name == roleString,
        orElse: () => Role.receptionist,
      );

      // ✅ Update the provider state
      state = AuthState(user: user, role: role);
    } catch (e) {
      rethrow;
    }
  }

  /// Logout
  Future<void> signOut() async {
    await _auth.signOut();
    state = const AuthState();
  }

  /// Check current user on app start
  Future<void> checkAuthStatus() async {
    final user = _auth.currentUser;
    if (user != null) {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final roleString = userDoc['role'] as String? ?? 'receptionist';
        final role = Role.values.firstWhere(
          (r) => r.name == roleString,
          orElse: () => Role.receptionist,
        );
        state = AuthState(user: user, role: role);
      }
    }
  }
}

/// Global provider
final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());
