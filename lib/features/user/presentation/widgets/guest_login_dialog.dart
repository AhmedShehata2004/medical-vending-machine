import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_dialogs.dart';

Future<void> showGuestLoginDialog(
  BuildContext context, {
  String message =
      'سجّل دخولك أو أنشئ حساباً جديداً لتتمكن من الشراء ومتابعة طلباتك.',
}) {
  return showAppBlurredDialog<void>(
    context: context,
    builder: (dialogCtx) => AppDialogCard(
      icon: Icons.lock_outline_rounded,
      accentColor: AppTheme.primaryDark,
      title: 'تسجيل الدخول مطلوب',
      message: message,
      secondaryActionLabel: 'متابعة التصفح',
      onSecondaryAction: () => Navigator.of(dialogCtx).pop(),
      primaryActionLabel: 'تسجيل الدخول',
      onPrimaryAction: () {
        Navigator.of(dialogCtx).pop();
        context.go(AppRoutes.login);
      },
    ),
  );
}
