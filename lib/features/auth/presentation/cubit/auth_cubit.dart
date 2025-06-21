import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../data/auth_repository.dart';
import 'auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<User?>? _authSubscription;

  AuthCubit(this._authRepository) : super(AuthInitial()) {
    _authSubscription = _authRepository.userChanges.listen((user) {
      if (isClosed) return;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    });
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      emit(AuthAuthenticated(user!));
    } catch (e) {
      emit(AuthUnauthenticated(e.toString()));
    }
  }

  Future<void> signUp(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signUpWithEmailAndPassword(
        email: email,
        password: password,
      );
      emit(AuthAuthenticated(user!));
    } catch (e) {
      emit(AuthUnauthenticated(e.toString()));
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    // Remova qualquer "emit" aqui!
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
