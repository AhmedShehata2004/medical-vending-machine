import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/core/constants/app_assets.dart';
import 'package:my_medical_vending_machine/core/constants/app_colors.dart';
import 'package:my_medical_vending_machine/core/constants/app_strings.dart';
import 'package:my_medical_vending_machine/core/constants/app_styles.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_states.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/admin_placeholder_view.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/home_placeholder_view.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  bool _isAnimationDone = false;
  AuthState? _pendingAuthState;
  bool _hasNavigated = false;

  @override
  void initState() {
    debugPrint('Building SplashScreen initState');
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _isAnimationDone = true;
        _tryNavigate();
      }
    });

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthCubit>().checkAutoLogin();
    });
  }

  void _tryNavigate() {
    debugPrint('Trying to navigate from SplashScreen: isAnimationDone=$_isAnimationDone, pendingAuthState=$_pendingAuthState, hasNavigated=$_hasNavigated');
    if (!mounted || _hasNavigated) return;
    if (!_isAnimationDone || _pendingAuthState == null) return;

    _hasNavigated = true;

    if (_pendingAuthState is Authenticated) {
      final user = (_pendingAuthState as Authenticated).user;
      if (user.isAdmin) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) =>  AdminPlaceholderView(admin: user)),
        );
      }
        else  {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomePlaceholderView(user: user)),
          );
        }
      }
     
    else if (_pendingAuthState is GuestModeActive) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePlaceholderView(isGuest: true)),
      );
    } else if (_pendingAuthState is Unauthenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building SplashScreen build method');
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Authenticated ||
            state is Unauthenticated ||
            state is GuestModeActive) {
          _pendingAuthState = state;
          _tryNavigate();
        }
      },
      child: SafeArea(
        child: Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(gradient: AppColors.SplashScreenGradient),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            AppAssets.SplashScreenLogo,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        AppStrings.splashTitle,
                        style: AppStyles.splashTitle,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        AppStrings.splashSubtitle,
                        style: AppStyles.splashSubtitle,
                      ),
                      const SizedBox(height: 48),
                      const SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}