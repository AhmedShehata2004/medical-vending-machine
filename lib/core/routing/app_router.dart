import 'package:go_router/go_router.dart';
import '../../features/admin/domain/entities/admin_machine_entity.dart';
import '../../features/admin/domain/entities/admin_medicine_entity.dart';
import '../../features/admin/presentation/screens/admin_home_view.dart';
import '../../features/admin/presentation/screens/admin_matrix_view.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/home_placeholder_view.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import 'app_routes.dart';

class UserHomeRouteArgs {
  final UserEntity? user;
  final bool isGuest;

  const UserHomeRouteArgs({this.user, this.isGuest = false});
}

class AdminMatrixRouteArgs {
  final AdminMachineEntity machine;
  final String adminId;
  final List<AdminMedicineEntity> catalog;

  const AdminMatrixRouteArgs({
    required this.machine,
    required this.adminId,
    required this.catalog,
  });
}

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.userHome,
        builder: (context, state) {
          final args = state.extra as UserHomeRouteArgs?;
          return HomePlaceholderView(
            user: args?.user,
            isGuest: args?.isGuest ?? false,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.adminHome,
        redirect: (context, state) {
          if (state.extra is! UserEntity) return AppRoutes.splash;
          return null;
        },
        builder: (context, state) {
          final admin = state.extra! as UserEntity;
          return AdminHomeView(admin: admin);
        },
      ),
      GoRoute(
        path: AppRoutes.adminMatrix,
        redirect: (context, state) {
          if (state.extra is! AdminMatrixRouteArgs) return AppRoutes.splash;
          return null;
        },
        builder: (context, state) {
          final args = state.extra! as AdminMatrixRouteArgs;
          return AdminMatrixView(
            machine: args.machine,
            adminId: args.adminId,
            catalog: args.catalog,
          );
        },
      ),
    ],
  );
}
