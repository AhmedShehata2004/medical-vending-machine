import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:my_medical_vending_machine/core/errors/exceptions.dart';
import 'package:my_medical_vending_machine/core/services/secure_storage_service.dart';
import 'package:my_medical_vending_machine/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required int age,
  });

  // Future<UserModel> signInWithGoogle();

  // Future<UserModel?> autoLogin();

  // Future<void> sendPasswordResetEmail(String email);

  // Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final SecureStorageService _storageService;
   

  AuthRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    SecureStorageService? storageService,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _storageService = storageService ?? SecureStorageService();

  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required int age,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const ServerException(
          message: 'تعذر إنشاء الحساب. حاول مرة أخرى.',
        );
      }

      final userModel = UserModel(
        uid: user.uid,
        email: email.trim(),
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        phone: phone.trim(),
        age: age,
        role: 'user', // Hardcoded role to prevent privilege escalation
        isActive: true,
      );

      try {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toInitialMap());
      } catch (firestoreError, stackTrace) {
        debugPrint('Failed to create Firestore user profile: $firestoreError');
        debugPrintStack(stackTrace: stackTrace);

        try {
          await user.delete();
        } catch (rollbackError, rollbackStackTrace) {
          debugPrint('Failed to roll back Firebase Auth user: $rollbackError');
          debugPrintStack(stackTrace: rollbackStackTrace);
          throw const RollbackException(
            message: 'تعذر حفظ بيانات الحساب في Firestore، ولم ينجح إلغاء حساب المصادقة تلقائياً. راجع إعداد قاعدة البيانات قبل إعادة المحاولة.',
          );
        }

        throw RollbackException(
          message: _firestoreProfileErrorMessage(firestoreError),
        );
      }

      return userModel;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (e is RollbackException) rethrow;
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

   @override
  Future<UserModel> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const AuthException(message: 'فشل استرجاع بيانات الحساب');
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists || doc.data() == null) {
        await _firebaseAuth.signOut();
        throw const AuthException(
          message: 'تعذر العثور على وثيقة المستخدم في قاعدة البيانات',
        );
      }

      final userModel = UserModel.fromMap(doc.data()!, doc.id);
      if (!userModel.isActive) {
        await _firebaseAuth.signOut();
        throw const AuthException(
          message: 'تم تجميد هذا الحساب من قِبل الإدارة، يرجى التواصل مع الدعم',
        );
      }

      await _storageService.setRememberMe(rememberMe);
      return userModel;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }



  String _firestoreProfileErrorMessage(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'تم رفض حفظ بيانات الحساب. راجع قواعد الأمان في Firestore للسماح للمستخدم بإنشاء مستنده داخل users.';
        case 'failed-precondition':
        case 'not-found':
          return 'قاعدة Firestore غير جاهزة. أنشئ قاعدة بيانات Firestore في مشروع Firebase ثم حاول مجدداً.';
        case 'unavailable':
        case 'deadline-exceeded':
          return 'تعذر الاتصال بـ Firestore. تحقق من الإنترنت وحاول مجدداً.';
        default:
          return 'تعذر حفظ بيانات الحساب في Firestore (${error.code}). راجع إعداد قاعدة البيانات وحاول مجدداً.';
      }
    }

    return 'تعذر حفظ بيانات الحساب في Firestore. راجع إعداد قاعدة البيانات وحاول مجدداً.';
  }
}
