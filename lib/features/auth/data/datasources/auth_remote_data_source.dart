import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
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

  Future<UserModel> signInWithGoogle();

  Future<UserModel?> autoLogin();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final SecureStorageService _storageService;
  final GoogleSignIn? _googleSignIn;
   

  AuthRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    SecureStorageService? storageService,
    GoogleSignIn? googleSignIn,
    
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
      _storageService = storageService ?? SecureStorageService(),
      _googleSignIn = kIsWeb ? null : (googleSignIn ?? GoogleSignIn());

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

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      final trimmedEmail = email.trim();
      // First check if email exists in Firestore users collection
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: trimmedEmail)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw const AuthException(
          message: 'هذا البريد الإلكتروني غير مسجل لدينا، يرجى إنشاء حساب أولاً',
        );
      }

      // If exists, proceed to send the official Firebase password reset link
      await _firebaseAuth.sendPasswordResetEmail(email: trimmedEmail);
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      UserCredential userCredential;
      if (kIsWeb) {
        // Web Google Sign-In using GoogleAuthProvider Popup
        final googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        userCredential = await _firebaseAuth.signInWithPopup(googleProvider);
      } else {
        // Mobile Google Sign-In
        final googleSignIn = _googleSignIn;
        if (googleSignIn == null) {
          throw const AuthException(
            message: 'تسجيل الدخول عبر Google غير متاح على هذا النظام',
          );
        }
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthException(message: 'تم إلغاء تسجيل الدخول عبر Google');
        }
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await _firebaseAuth.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user == null) {
        throw const AuthException(message: 'تعذر الحصول على بيانات حساب Google');
      }

      // Check if user document already exists in Firestore
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();

      if (doc.exists && doc.data() != null) {
        final existingUser = UserModel.fromMap(doc.data()!, doc.id);
        if (!existingUser.isActive) {
          await _firebaseAuth.signOut();
          throw const AuthException(message: 'تم تجميد هذا الحساب من قبل الإدارة');
        }
        await _storageService.setRememberMe(true);
        return existingUser;
      } else {
        // First-time Google User: Auto-register in Firestore with default 'user' role
        final nameParts = (user.displayName ?? 'مستخدم جديد').split(' ');
        final firstName = nameParts.isNotEmpty ? nameParts.first : 'مستخدم';
        final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

        final newUser = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          firstName: firstName,
          lastName: lastName,
          phone: user.phoneNumber ?? '',
          age: 20, // Default adult age for Google sign-in
          role: 'user',
          isActive: true,
        );

        await docRef.set(newUser.toInitialMap());
        await _storageService.setRememberMe(true);
        return newUser;
      }
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw ServerException(message: e.toString());
    }
  }


    @override
  Future<UserModel?> autoLogin() async {
    try {
      final isRemembered = await _storageService.getRememberMe();
      if (!isRemembered) {
        await _firebaseAuth.signOut();
        return null;
      }

      User? currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        try {
          currentUser = await _firebaseAuth
              .authStateChanges()
              .first
              .timeout(const Duration(seconds: 2));
        } catch (_) {
          currentUser = null;
        }
      }
      if (currentUser == null) {
        return null;
      }

      try {
        await currentUser.reload().timeout(const Duration(seconds: 3));
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-disabled' || e.code == 'user-not-found') {
          await _firebaseAuth.signOut();
          return null;
        }
      } catch (_) {
        // Offline or slow network: keep cached session and read user from Firestore cache
      }

      final doc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (!doc.exists || doc.data() == null) {
        await _firebaseAuth.signOut();
        return null;
      }

      final userModel = UserModel.fromMap(doc.data()!, doc.id);
      if (!userModel.isActive) {
        await _firebaseAuth.signOut();
        return null;
      }

      return userModel;
    } catch (_) {
      return null;
    }
  } 


    @override
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      final googleSignIn = _googleSignIn;
      if (googleSignIn != null) {
        try {
          await googleSignIn.signOut();
        } catch (_) {}
      }
      await _storageService.clearAll();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  String _firestoreProfileErrorMessage(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'تم رفض حفظ بيانات الحساب. راجع قواعد الأمان في Firestore.';
      case 'unauthenticated':
        return 'انتهت جلسة المصادقة. يرجى تسجيل الدخول مرة أخرى.';
      case 'failed-precondition':
      case 'not-found':
        return 'قاعدة البيانات غير جاهزة حالياً. يرجى المحاولة لاحقاً.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.';
      case 'resource-exhausted':
        return 'تم تجاوز الحد المسموح به من الطلبات حالياً. حاول مرة أخرى بعد قليل.';
      case 'invalid-argument':
        return 'البيانات المدخلة غير صالحة للحفظ. يرجى مراجعتها والمحاولة مجدداً.';
      case 'aborted':
      case 'cancelled':
        return 'تم إلغاء عملية الحفظ بسبب تعارض مؤقت. حاول مرة أخرى.';
      case 'already-exists':
        return 'بيانات هذا الحساب مسجلة بالفعل.';
      case 'internal':
      case 'unknown':
        return 'حدث خطأ داخلي في الخادم. يرجى المحاولة لاحقاً.';
      default:
        return 'تعذر حفظ بيانات الحساب (${error.code}). حاول مرة أخرى.';
    }
  }

  return 'تعذر حفظ بيانات الحساب. تحقق من الاتصال وحاول مجدداً.';
}
}
