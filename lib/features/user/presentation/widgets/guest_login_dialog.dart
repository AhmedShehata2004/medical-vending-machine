import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';

Future<void> showGuestLoginDialog(
  BuildContext context, {
  String message = 'سجّل دخولك أو أنشئ حساباً جديداً لتتمكن من الشراء ومتابعة طلباتك.',
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogCtx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: AppTheme.primaryDark),
            SizedBox(width: 8),
            Text(
              'تسجيل الدخول مطلوب',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('متابعة التصفح'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              context.go(AppRoutes.login);
            },
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    ),
  );
}