import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/user_machine_entity.dart';

class UserHomeHeader extends StatelessWidget {
  final String userName;
  final String photoUrl;
  final UserMachineEntity? selectedMachine;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onMachinePickerTap;
  final VoidCallback onProfileTap;

  const UserHomeHeader({
    super.key,
    required this.userName,
    required this.photoUrl,
    required this.selectedMachine,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onMachinePickerTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final firstName =
        userName.trim().isNotEmpty ? userName.trim().split(' ').first : 'زائر';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً، $firstName',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'ما الدواء الذي تحتاجه اليوم؟',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: onProfileTap,
              child: Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primaryGreen, width: 2),
                ),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: AppTheme.softBackground,
                  child: ClipOval(
                    child: photoUrl.isNotEmpty
                        ? AppMedicineImage(
                            imageUrl: photoUrl,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          )
                        : Text(
                            firstName[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryDark.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'ابحث باسم الدواء أو المادة الفعالة...',
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppTheme.primaryGreen,
                size: 20,
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => onSearchChanged(''),
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onMachinePickerTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFEEF5F0)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppTheme.softBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الاستلام من ماكينة الصرف',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        selectedMachine != null
                            ? '${selectedMachine!.name}${selectedMachine!.formattedDistance.isNotEmpty ? ' • ${selectedMachine!.formattedDistance}' : ''}'
                            : 'اختر أقرب ماكينة من الخريطة...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}