import 'package:go_router/go_router.dart';
import 'package:my_medical_vending_machine/features/user/domain/entities/user_machine_entity.dart';
import 'package:my_medical_vending_machine/features/user/domain/entities/user_medicine_slot_entity.dart';
import 'package:my_medical_vending_machine/features/user/presentation/cubit/user_store_cubit.dart';
import 'package:my_medical_vending_machine/features/user/presentation/screens/user_checkout_view.dart';
import 'package:my_medical_vending_machine/features/user/presentation/screens/user_home_view.dart';
import 'package:my_medical_vending_machine/features/user/presentation/screens/user_machines_map_view.dart';
import 'package:my_medical_vending_machine/features/user/presentation/widgets/user_product_detail_view.dart';
import '../../features/admin/domain/entities/admin_machine_entity.dart';
import '../../features/admin/domain/entities/admin_medicine_entity.dart';
import '../../features/admin/presentation/screens/admin_home_view.dart';
import '../../features/admin/presentation/screens/admin_matrix_view.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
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

class UserMachinesMapRouteArgs {
  final UserStoreCubit storeCubit;
  final String? initialMedicineQuery;

  const UserMachinesMapRouteArgs({
    required this.storeCubit,
    this.initialMedicineQuery,
  });
}

class UserProductDetailRouteArgs {
  final UserMedicineSlotEntity slot;
  final UserMachineEntity machine;
  final bool isGuest;

  const UserProductDetailRouteArgs({
    required this.slot,
    required this.machine,
    required this.isGuest,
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
        redirect: (context, state) {
          if (state.extra is! UserHomeRouteArgs) return AppRoutes.splash;
          return null;
        },
        builder: (context, state) {
          final args = state.extra! as UserHomeRouteArgs;
          return UserHomeView(
            user: args.user,
            isGuest: args.isGuest,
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

            GoRoute(
        path: AppRoutes.userMachinesMap,
        redirect: (context, state) =>
            state.extra is! UserMachinesMapRouteArgs ? AppRoutes.splash : null,
        builder: (context, state) {
          final args = state.extra! as UserMachinesMapRouteArgs;
          return UserMachinesMapView(
            storeCubit: args.storeCubit,
            initialMedicineQuery: args.initialMedicineQuery,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.userProductDetail,
        redirect: (context, state) =>
            state.extra is! UserProductDetailRouteArgs ? AppRoutes.splash : null,
        builder: (context, state) {
          final args = state.extra! as UserProductDetailRouteArgs;
          return UserProductDetailView(
            slot: args.slot,
            machine: args.machine,
            isGuest: args.isGuest,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.userCheckout,
        redirect: (context, state) =>
            state.extra is! UserEntity ? AppRoutes.splash : null,
        builder: (context, state) {
          final user = state.extra! as UserEntity;
          return UserCheckoutView(user: user);
        },
      ),
    ],
  );
}
