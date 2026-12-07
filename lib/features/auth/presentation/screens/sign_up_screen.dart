import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/core/theme/app_theme.dart';
import 'package:my_medical_vending_machine/core/widgets/app_dialogs.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_states.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/widgets/custom_button.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/widgets/custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSignUpPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().signUp(
        email: _emailController.text,
        password: _passwordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        phone: _phoneController.text,
        age: int.parse(_ageController.text.trim()),
      );
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'من فضلك أدخل $fieldName';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final requiredError = _validateRequired(value, 'البريد الإلكتروني');
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  String? _validateAge(String? value) {
    final requiredError = _validateRequired(value, 'العمر');
    if (requiredError != null) return requiredError;
    final age = int.tryParse(value!.trim());
    if (age == null) return 'أدخل العمر بالأرقام';
    if (age < 18) return 'يجب أن يكون العمر 18 عاماً أو أكثر';
    return null;
  }

  String? _validatePhone(String? value) {
    final requiredError = _validateRequired(value, 'رقم الهاتف');
    if (requiredError != null) return requiredError;
    final digits = value!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final requiredError = _validateRequired(value, 'كلمة المرور');
    if (requiredError != null) return requiredError;
    if (value!.length < 6) return 'كلمة المرور يجب ألا تقل عن 6 أحرف';
    return null;
  }

  String? _validatePasswordConfirmation(String? value) {
    final requiredError = _validateRequired(value, 'تأكيد كلمة المرور');
    if (requiredError != null) return requiredError;
    if (value != _passwordController.text) {
      return 'كلمتا المرور غير متطابقتين';
    }
    return null;
  }

  @override

  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is SignUpSuccess) {
          await showAppBlurredDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => AppDialogCard(
              icon: Icons.verified_user_rounded,
              accentColor: AppTheme.primaryGreen,
              title: 'تم إنشاء الحساب بنجاح',
              message: 'أهلاً بك! تم إنشاء حسابك بنجاح ويمكنك الآن استخدام التطبيق والطلب من أقرب ماكينة.',
              primaryActionLabel: 'متابعة',
              onPrimaryAction: () => Navigator.of(dialogContext).pop(),
            ),
          );
          if (context.mounted) {
            context.read<AuthCubit>().confirmSignUp(state.user);
          }
        }
      },

      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'إنشاء حساب جديد',
              style: TextStyle(
                color: Color(0xFF1B5E20),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.black87,
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'ابدأ باستخدام ماكينة الأدوية',
                      style: TextStyle(color: Color(0xFF1B5E20), fontSize: 16),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _firstNameController,
                            label: 'الاسم الأول',
                            suffixIcon: Icons.person_outline,
                            validator: (value) =>
                                _validateRequired(value, 'الاسم الأول'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _lastNameController,
                            label: 'اسم العائلة',
                            suffixIcon: Icons.person_outline,
                            validator: (value) =>
                                _validateRequired(value, 'اسم العائلة'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _emailController,
                      label: 'البريد الإلكتروني',
                      hint: 'example@email.com',
                      suffixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(
                          flex: 2,
                          child: CustomTextField(
                            controller: _ageController,
                            label: 'العمر (+18)',
                            suffixIcon: Icons.cake_outlined,
                            keyboardType: TextInputType.number,
                            validator: _validateAge,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: CustomTextField(
                            controller: _phoneController,
                            label: 'رقم الهاتف',
                            hint: '+201xxxxxxxxx',
                            suffixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: _validatePhone,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _passwordController,
                      label: 'كلمة المرور',
                      suffixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      validator: _validatePassword,
                      prefixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _confirmPasswordController,
                      label: 'تأكيد كلمة المرور',
                      suffixIcon: Icons.lock_clock_outlined,
                      obscureText: _obscureConfirmPassword,
                      validator: _validatePasswordConfirmation,
                      prefixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFA5D6A7)),
                      ),
                      child: const Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: Color(0xFF1B5E20),
                            size: 22,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'بإنشاء حسابك، أنت تؤكد أن عمرك لا يقل عن 18 عاماً لشراء الأدوية.',
                              style: TextStyle(
                                color: Color(0xFF1B5E20),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    CustomButton(
                      text: 'إنشاء الحساب',
                      backgroundColor: const Color(0xFF1B5E20),
                      isLoading: isLoading,
                      onPressed: isLoading ? null : _onSignUpPressed,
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
