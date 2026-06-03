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
    _subscription = _repository.authStateChanges.listen((user) async {
      if (user == null) {
        state = AuthState.unauthenticated();
      } else {
        await reloadUser(user.uid);
      }
    });
  }

  Future<void> reloadUser(String uid) async {
    state = AuthState.loading();
    try {
      final userModel = await _repository.getUserData(uid);
      if (userModel == null) {
        state = AuthState.unauthenticated();
        return;
      }
      if (userModel.approvalStatus != 'approved') {
        state = AuthState.pendingApproval(userModel);
      } else {
        state = AuthState.authenticated(userModel);
      }
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> login(String email, String password) async {
    state = AuthState.loading();
    try {
      await _repository.signInWithEmail(email: email, password: password);
    } catch (e) {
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
      state = AuthState.pendingApproval(user);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> logout() async {
    await _repository.signOut();
    state = AuthState.unauthenticated();
  }
}
