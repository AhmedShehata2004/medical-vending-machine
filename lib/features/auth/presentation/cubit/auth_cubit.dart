
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/entities/user_entity.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/auto_login_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/forgot_pass_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/logout_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_states.dart';
class AuthCubit extends Cubit<AuthState> {
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;
  final AutoLoginUseCase autoLoginUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final LogoutUseCase logoutUseCase;

  AuthCubit({
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.signInWithGoogleUseCase,
    required this.autoLoginUseCase,
    required this.forgotPasswordUseCase,
    required this.logoutUseCase,
  }) : super(AuthInitial());
  

  Future<void> checkAutoLogin() async {
    emit(AuthLoading());
    final result = await autoLoginUseCase(const NoParams());
    result.fold(
      (failure) => emit(Unauthenticated()),
      (user) {
        if (user != null) {
          emit(Authenticated(user));
        } else {
          emit(Unauthenticated());
        }
      },
    );
  }
  Future<void> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required int age,
  }) async {
    emit(AuthLoading());
    final result = await signUpUseCase(
      SignUpParams(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        age: age,
      ),
    );
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (user) => emit(SignUpSuccess(user)),
    );
  }
    

  Future<void> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    emit(AuthLoading());
    final result = await signInUseCase(
      SignInParams(
        email: email,
        password: password,
        rememberMe: rememberMe,
      ),
    );
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }  
   void confirmSignUp(UserEntity user) {
  emit(Authenticated(user));
}

 Future<void> sendPasswordReset(String email) async {
    emit(AuthLoading());
    final result = await forgotPasswordUseCase(email);
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (_) => emit(PasswordResetEmailSent(email)),
    );
  }
  
  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final result = await signInWithGoogleUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }


  void continueAsGuest() {
    emit(GuestModeActive());
  }



  Future<void> logout() async {
    emit(AuthLoading());
    final result = await logoutUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (_) => emit(Unauthenticated()),
    );
  }

}
