import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:my_medical_vending_machine/core/di/injection_container.dart';
import 'package:my_medical_vending_machine/core/errors/exceptions.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/network/network_info.dart';
import 'package:my_medical_vending_machine/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';

import '../../domain/entities/user_entity.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserEntity>> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required int age,
  }) async {
    try {
      final user = await remoteDataSource.signUp(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        age: age,
      );
      return Right(user);
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'Firebase sign-up failed: code=${e.code}, message=${e.message}',
      );
      return Left(_mapFirebaseAuthException(e));
    } on RollbackException catch (e) {
      return Left(RollbackFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
   @override
    Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async{
     try {
      final user = await remoteDataSource.signIn(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      return Right(user);
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

 @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

@override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    if (!await sl<NetworkInfo>().isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final user = await remoteDataSource.signInWithGoogle();
      return Right(user);
    } on SocketException {
      return const Left(NetworkFailure());
    } on PlatformException catch (e) {
      if (e.code == 'network_error' ||
          (e.message?.contains('7:') ?? false) ||
          (e.message?.toLowerCase().contains('network') ?? false)) {
        return const Left(NetworkFailure());
      }
      return Left(AuthFailure(e.message ?? 'تعذر تسجيل الدخول عبر Google'));
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      if (e.message.toLowerCase().contains('network') ||
          e.message.contains('7:')) {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('network') || msg.contains('socket') || msg.contains('7:')) {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure('تعذر تسجيل الدخول عبر Google، حاول مرة أخرى'));
    }
  }
 

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

    @override
  Future<Either<Failure, UserEntity?>> autoLogin() async {
    try {
      final user = await remoteDataSource.autoLogin();
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }


  Failure _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const UserNotFoundFailure();
      case 'email-already-in-use':
        return const EmailAlreadyInUseFailure();
      case 'operation-not-allowed':
        return const AuthFailure(
          'التسجيل بالبريد الإلكتروني غير مفعّل في Firebase Authentication. فعّل Email/Password من إعدادات تسجيل الدخول.',
        );
      case 'invalid-api-key':
      case 'app-not-authorized':
        return const AuthFailure(
          'إعدادات Firebase غير مطابقة للتطبيق. تحقق من ملف إعدادات Firebase والمنصة.',
        );
      case 'weak-password':
        return const WeakPasswordFailure();
      case 'user-disabled':
        return const UserDisabledFailure();
      case 'network-request-failed':
        return const NetworkFailure();
      case 'too-many-requests':
        return const AuthFailure('محاولات متكررة خاطئة، يرجى الانتظار قليلاً');
      case 'invalid-email':
        return const AuthFailure('صيغة البريد الإلكتروني غير صحيحة');
      case 'quota-exceeded':
        return const AuthFailure(
          'تم تجاوز الحد المسموح لمحاولات التسجيل. حاول لاحقاً.',
        );
      case 'popup-closed-by-user':
        return const AuthFailure(
          'تم إغلاق نافذة تسجيل الدخول بجوجل بواسطة المستخدم',
        );
      default:
        final message = e.message;
        if (message != null && message.isNotEmpty && message != 'Error') {
          return AuthFailure(message);
        }
        return AuthFailure(
          'تعذر إنشاء الحساب (${e.code}). راجع إعداد Firebase وحاول مجدداً.',
        );
    }
  }



}
