import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/user_cart_cubit.dart';
import '../cubit/user_profile_cubit.dart';
import '../cubit/user_profile_state.dart';

class UserProfileTab extends StatelessWidget {
  const UserProfileTab({super.key});

  Future<void> _pickAndUploadPhoto(BuildContext context) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      maxHeight: 500,
      imageQuality: 80,
    );
    if (file == null || !context.mounted) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;

    context.read<UserProfileCubit>().uploadAndSavePhoto(
          ImageUploadPayload(
            bytes: bytes,
            fileName: file.name,
            folder: 'profiles',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserProfileCubit, UserProfileState>(
      listener: (context, state) {
        if (state is UserProfileSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.primaryGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is UserProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.dangerRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<UserProfileCubit>();
        final user = cubit.currentUser;
        final isUpdating = state is UserProfileUpdating;
        final cardText = user.cardNumber.isNotEmpty
            ? user.cardNumber
            : '**** **** **** 2026';

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.primaryGreen,
                            width: 2.5,
                          ),
                        ),
                        child: ClipOval(
                          child: user.photoUrl.isNotEmpty
                              ? AppMedicineImage(
                                  imageUrl: user.photoUrl,
                                  width: 86,
                                  height: 86,
                                  fit: BoxFit.cover,
                                )
                              : CircleAvatar(
                                  backgroundColor: AppTheme.softBackground,
                                  child: Text(
                                    user.fullName.isNotEmpty
                                        ? user.fullName[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryDark,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      if (isUpdating)
                        const CircularProgressIndicator(
                          color: AppTheme.primaryGreen,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed:
                            isUpdating ? null : () => _pickAndUploadPhoto(context),
                        icon: const Icon(Icons.camera_alt_outlined, size: 16),
                        label: const Text('تغيير الصورة'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                      ),
                      if (user.photoUrl.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: isUpdating ? null : cubit.removePhoto,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.dangerRed,
                            side: const BorderSide(color: AppTheme.dangerRed),
                          ),
                          child: const Text('حذف'),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'الاسم',
                    value: user.fullName,
                  ),
                  _InfoRow(
                    icon: Icons.email_outlined,
                    label: 'البريد الإلكتروني',
                    value: user.email,
                  ),
                  _InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'رقم الهاتف',
                    value: user.phone.isNotEmpty ? user.phone : 'غير مضاف',
                  ),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'العنوان',
                    value: user.address.isNotEmpty ? user.address : 'غير مضاف',
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'بطاقة الدفع المحفوظة (Visa)',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            cardText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              user.cardHolder.isNotEmpty
                                  ? user.cardHolder
                                  : user.fullName,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              user.cardExpiry.isNotEmpty
                                  ? user.cardExpiry
                                  : '12/28',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isUpdating
                              ? null
                              : () => _openEditSheet(context, user),
                          icon: const Icon(Icons.edit_rounded, size: 18),
                          label: const Text('تعديل البيانات والفيزا'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<UserCartCubit>().clearCart();
                          context.read<AuthCubit>().logout();
                          context.go(AppRoutes.login);
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: AppTheme.dangerRed,
                        ),
                        label: const Text(
                          'خروج',
                          style: TextStyle(
                            color: AppTheme.dangerRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.dangerRed),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _openEditSheet(BuildContext context, UserEntity user) {
    final profileCubit = context.read<UserProfileCubit>();
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final addressCtrl = TextEditingController(text: user.address);
    final cardNumCtrl = TextEditingController(text: user.cardNumber);
    final cardHolderCtrl = TextEditingController(
      text: user.cardHolder.isNotEmpty ? user.cardHolder : user.fullName,
    );
    final cardExpiryCtrl = TextEditingController(text: user.cardExpiry);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.scaffoldBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تعديل البيانات والفيزا',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم بالكامل'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(labelText: 'العنوان'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: cardNumCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                  decoration: const InputDecoration(
                    labelText: 'رقم البطاقة (يُحفظ آخر 4 أرقام فقط)',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cardHolderCtrl,
                        decoration:
                            const InputDecoration(labelText: 'حامل البطاقة'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: cardExpiryCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الصلاحية (MM/YY)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final parts = nameCtrl.text.trim().split(' ');
                      final firstName = parts.isNotEmpty ? parts.first : '';
                      final lastName =
                          parts.length > 1 ? parts.sublist(1).join(' ') : '';

                      profileCubit.saveProfile(
                        user.copyWith(
                          firstName: firstName,
                          lastName: lastName,
                          phone: phoneCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                          cardNumber: cardNumCtrl.text.trim(),
                          cardHolder: cardHolderCtrl.text.trim(),
                          cardExpiry: cardExpiryCtrl.text.trim(),
                        ),
                      );
                      Navigator.of(sheetCtx).pop();
                    },
                    child: const Text('حفظ التعديلات'),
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryGreen),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}