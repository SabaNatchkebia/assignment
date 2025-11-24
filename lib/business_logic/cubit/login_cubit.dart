import 'package:assignment/business_logic/services/biometric_service.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final BiometricService _biometricService;

  LoginCubit(this._biometricService) : super(LoginState.initial());

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final usernameFocus = FocusNode();
  final passwordFocus = FocusNode();

  final formKey = GlobalKey<FormState>();

  Future<void> login() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    emit(state.copyWith(isLoading: true, errorMessage: null));

    await Future.delayed(const Duration(milliseconds: 500));

    const correctUsername = "testuser";
    const correctPassword = "password123";

    final enteredUsername = usernameController.text.trim();
    final enteredPassword = passwordController.text.trim();

    if (enteredUsername == correctUsername &&
        enteredPassword == correctPassword) {
      emit(
        state.copyWith(isLoading: false, isSuccess: true, errorMessage: null),
      );
    } else {
      emit(
        state.copyWith(
          isLoading: false,
          isSuccess: false,
          errorMessage: "Invalid username or password",
        ),
      );
    }
  }

  Future<void> loginWithBiometrics() async {
    emit(state.copyWith(errorMessage: null));

    final isAuth = await _biometricService.authenticate();

    if (isAuth) {
      emit(state.copyWith(isSuccess: true));
    } else {
      emit(state.copyWith(errorMessage: "Biometric authentication failed"));
    }
  }

  @override
  Future<void> close() {
    usernameController.dispose();
    passwordController.dispose();
    usernameFocus.dispose();
    passwordFocus.dispose();
    return super.close();
  }
}
