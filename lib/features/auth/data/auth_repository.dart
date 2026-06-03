import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/user_model.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  );
});

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository(this._auth, this._firestore);

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _collegeRef.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (_) {}
    return null;
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    required String department,
    int? semester,
    String? section,
    required String primaryRole,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;

    final newUser = UserModel(
      uid: user.uid,
      name: name,
      email: email,
      photoUrl: '',
      department: department,
      semester: semester,
      section: section,
      primaryRole: primaryRole,
      assignedRoles: [primaryRole],
      approvalStatus: 'pending',
      createdAt: DateTime.now(),
    );

    await _collegeRef.collection('users').doc(user.uid).set(newUser.toMap());
    return newUser;
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
