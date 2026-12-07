import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_medical_vending_machine/core/theme/app_theme.dart';
import 'package:my_medical_vending_machine/core/widgets/app_dialogs.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_states.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/widgets/custom_button.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSendResetPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().sendPasswordReset(_emailController.text);
    }
  }
  void _showSuccessDialog(BuildContext context, String email) {
    showAppBlurredDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AppDialogCard(
        icon: Icons.mark_email_read_rounded,
        accentColor: AppTheme.primaryGreen,
        title: 'تم إرسال الرابط بنجاح',
        message:
            'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني:\n\n$email\n\nيرجى فتح صندوق الوارد والضغط على الرابط لتغيير كلمة المرور.',
        primaryActionLabel: 'العودة لتسجيل الدخول',
        onPrimaryAction: () {
          Navigator.of(dialogCtx).pop();
          context.pop();
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
         if (state is AuthFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is PasswordResetEmailSent) {
            _showSuccessDialog(context, state.email);
          }
        },
      
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(
            title: const Text('استعادة كلمة المرور'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.black87,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    const Icon(
                      Icons.lock_reset_rounded,
                      size: 80,
                      color: Color(0xFF1B5E20),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'نسيت كلمة المرور؟',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'أدخل بريدك الإلكتروني المسجل وسنتحقق من وجود حسابك ثم نرسل لك رابطاً مباشراً لتعيين كلمة مرور جديدة بكل أمان.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Email Field
                    CustomTextField(
                      controller: _emailController,
                      label: 'البريد الإلكتروني',
                      hint: 'example@email.com',
                      prefixIcon: Icon(Icons.email_outlined),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    CustomButton(
                      text: 'إرسال رابط الاستعادة',

                      backgroundColor: const Color(0xFF1B5E20),
                      isLoading: isLoading,
                      onPressed: isLoading ? null : _onSendResetPressed,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
