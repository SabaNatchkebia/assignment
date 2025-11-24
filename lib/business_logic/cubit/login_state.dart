part of 'login_cubit.dart';

class LoginState {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  LoginState({
    required this.isLoading,
    required this.isSuccess,
    this.errorMessage,
  });

  factory LoginState.initial() {
    return LoginState(isLoading: false, isSuccess: false, errorMessage: null);
  }

  LoginState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }
}
