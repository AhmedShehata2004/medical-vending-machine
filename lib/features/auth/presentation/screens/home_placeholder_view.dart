import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_states.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/login_screen.dart';
import '../../domain/entities/user_entity.dart';
import '../cubit/auth_cubit.dart';

class HomePlaceholderView extends StatelessWidget {
  final UserEntity? user;
  final bool isGuest;

  const HomePlaceholderView({
    super.key,
    this.user,
    this.isGuest = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isGuest ? 'الرئيسية (وضع الزائر)' : 'الرئيسية - ماكينة الأدوية'),
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'تسجيل الخروج',
              icon: const Icon(Icons.logout),
              onPressed: () {
                if (isGuest) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                } else {
                  context.read<AuthCubit>().logout();
                }
              },
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.local_pharmacy_rounded, size: 80, color: Color(0xFF1B5E20)),
                const SizedBox(height: 16),
                Text(
                  isGuest
                      ? 'أهلاً بك كزائر! يمكنك تصفح الماكينات والأدوية.'
                      : 'مرحباً، ${user?.fullName ?? "مستخدم"}!',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isGuest
                      ? 'قم بإنشاء حساب لتتمكن من الشراء وحفظ الطلبات'
                      : 'البريد: ${user?.email ?? ""}\nالعمر: ${user?.age ?? ""} سنة\nالدور: ${user?.role ?? ""}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => const MachinesDiscoveryView()),
                    // );
                  },
                  icon: const Icon(Icons.map_rounded),
                  label: const Text('استكشاف الماكينات واختيار موقع الاستلام'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
