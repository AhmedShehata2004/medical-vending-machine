import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_states.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/login_screen.dart';
import '../../domain/entities/user_entity.dart';
import '../cubit/auth_cubit.dart';

class AdminPlaceholderView extends StatelessWidget {
  final UserEntity admin;

  const AdminPlaceholderView({super.key, required this.admin});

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
          title: const Text('لوحة تحكم الأدمن (Admin Dashboard)'),
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'تسجيل الخروج',
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<AuthCubit>().logout();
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
                const Icon(Icons.admin_panel_settings_rounded, size: 80, color: Colors.deepOrange),
                const SizedBox(height: 16),
                Text(
                  'مرحباً بالأدمن: ${admin.fullName}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'البريد: ${admin.email}\nالصلاحية: مدير النظام (${admin.role})',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => const AdminMachinesDashboard()),
                    // );
                  },
                  icon: const Icon(Icons.add_location_alt_rounded),
                  label: const Text('إدارة الماكينات وتغذية المخزون'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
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
