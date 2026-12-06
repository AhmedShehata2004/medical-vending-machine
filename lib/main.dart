import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:my_medical_vending_machine/core/widgets/offline_banner.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/splash_screen.dart';
import 'package:my_medical_vending_machine/firebase_options.dart';

import 'core/di/injection_container.dart' as di;

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  await di.initServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _initialization();
  }

  void _initialization() async {
    // You can add your initialization logic here (e.g., loading preferences, services)
    await Future.delayed(const Duration(seconds: 2));
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building MyApp');
    return MultiBlocProvider(
      providers: [BlocProvider<AuthCubit>(create: (_) => di.sl<AuthCubit>())],
      child: MaterialApp(
        builder: (context, child) => OfflineBannerWrapper(child: child!),
        title: 'Medical Vending Machine',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF185941)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
