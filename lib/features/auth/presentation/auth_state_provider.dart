import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

enum AuthStatus {
  authenticated,
  unauthenticated,
  pendingApproval,
  loading,
  error,
}

class AuthState {
  final AuthStatus status;
  final UserModel? userModel;
  final String? errorMessage;

  AuthState({required this.status, this.userModel, this.errorMessage});

  factory AuthState.loading() => AuthState(status: AuthStatus.loading);
  factory AuthState.unauthenticated() =>
      AuthState(status: AuthStatus.unauthenticated);
  factory AuthState.authenticated(UserModel user) =>
      AuthState(status: AuthStatus.authenticated, userModel: user);
  factory AuthState.pendingApproval(UserModel user) =>
      AuthState(status: AuthStatus.pendingApproval, userModel: user);
  factory AuthState.error(String message) =>
      AuthState(status: AuthStatus.error, errorMessage: message);
}

final authStateProvider = NotifierProvider<AuthStateNotifier, AuthState>(() {
  return AuthStateNotifier();
});

class AuthStateNotifier extends Notifier<AuthState> {
  late final AuthRepository _repository;
  StreamSubscription? _subscription;

  @override
  AuthState build() {
    _repository = ref.read(authRepositoryProvider);
    _init();
    ref.onDispose(() {
      _subscription?.cancel();
    });
    return AuthState.loading();
  }

  void _init() {
    print('DEBUG: AuthStateNotifier initialized. Listening to auth state changes...');
    _subscription = _repository.authStateChanges.listen((user) async {
      print('DEBUG: authStateChanges emitted: user = ${user?.uid}');
      if (user == null) {
        print('DEBUG: User is null. Setting status to unauthenticated.');
        state = AuthState.unauthenticated();
      } else {
        print('DEBUG: User detected. Reloading profile data for uid: ${user.uid}');
        await reloadUser(user.uid);
      }
    });
  }

  Future<void> reloadUser(String uid) async {
    print('DEBUG: reloadUser starting for: $uid');
    try {
      final userModel = await _repository.getUserData(uid);
      print('DEBUG: reloadUser fetched profile: $userModel');
      if (userModel == null) {
        print('DEBUG: Profile does not exist in Firestore. Setting status to unauthenticated.');
        state = AuthState.unauthenticated();
        return;
      }
      print('DEBUG: Profile approvalStatus is: ${userModel.approvalStatus}');
      if (userModel.approvalStatus != 'approved') {
        print('DEBUG: Account not approved. Transitioning to pendingApproval.');
        state = AuthState.pendingApproval(userModel);
      } else {
        print('DEBUG: Account approved. Transitioning to authenticated.');
        state = AuthState.authenticated(userModel);
      }
    } catch (e, stack) {
      print('ERROR: reloadUser failure: $e\n$stack');
      state = AuthState.error(e.toString());
    }
  }

  Future<void> login(String email, String password) async {
    print('DEBUG: login initiated for: $email');
    state = AuthState.loading();
    try {
      await _repository.signInWithEmail(email: email, password: password);
      print('DEBUG: login method successfully finished auth step');
    } on Exception catch (e, stack) {
      print('ERROR: login method caught exception: $e\n$stack');
      state = AuthState.error(e.toString().replaceAll(RegExp(r'\[.*?\]'), '').trim());
    } catch (e, stack) {
      print('ERROR: login method caught unknown exception: $e\n$stack');
      state = AuthState.error(e.toString());
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String department,
    int? semester,
    String? section,
    required String primaryRole,
  }) async {
    print('DEBUG: signUp form processing for: $email');
    state = AuthState.loading();
    try {
      final user = await _repository.signUp(
        email: email,
        password: password,
        name: name,
        department: department,
        semester: semester,
        section: section,
        primaryRole: primaryRole,
      );
      print('DEBUG: signUp repository write finished. Transitioning to pendingApproval.');
      state = AuthState.pendingApproval(user);
    } catch (e, stack) {
      print('ERROR: signUp method caught exception: $e\n$stack');
      state = AuthState.error(e.toString());
    }
  }

  Future<void> logout() async {
    print('DEBUG: logout initiated.');
    await _repository.signOut();
    state = AuthState.unauthenticated();
  }
}
