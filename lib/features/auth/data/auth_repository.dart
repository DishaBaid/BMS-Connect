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
    print('DEBUG: getUserData initiated for uid: $uid');
    try {
      final docRef = _collegeRef.collection('users').doc(uid);
      print('DEBUG: Fetching document from path: ${docRef.path}');
      final doc = await docRef.get();
      print('DEBUG: Fetch complete. Exists: ${doc.exists}');
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        print('DEBUG: Document Data: $data');
        return UserModel.fromMap(data, doc.id);
      } else {
        print('DEBUG: User document does not exist for uid: $uid');
      }
    } catch (e, stack) {
      print('ERROR: getUserData failed: $e\n$stack');
      rethrow;
    }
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
    print('DEBUG: signUp Auth transaction started for $email');
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      print('DEBUG: Firebase Auth user created successfully: ${user.uid}');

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

      final userDocRef = _collegeRef.collection('users').doc(user.uid);
      print('DEBUG: Setting Firestore document at path: ${userDocRef.path}');
      await userDocRef.set(newUser.toMap());
      print('DEBUG: Firestore document created successfully');
      return newUser;
    } catch (e, stack) {
      print('ERROR: signUp failed: $e\n$stack');
      rethrow;
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    print('DEBUG: signInWithEmail initiated for $email');
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      print('DEBUG: Firebase Auth login success');
    } catch (e, stack) {
      print('ERROR: signInWithEmail failed: $e\n$stack');
      rethrow;
    }
  }

  Future<void> signOut() async {
    print('DEBUG: signOut initiated');
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    print('DEBUG: resetPassword initiated for $email');
    await _auth.sendPasswordResetEmail(email: email);
  }
}
