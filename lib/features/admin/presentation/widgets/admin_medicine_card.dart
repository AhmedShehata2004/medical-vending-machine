  import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/admin_medicine_entity.dart';

class AdminMedicineCard extends StatelessWidget {
  final AdminMedicineEntity medicine;
  final String currentAdminId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminMedicineCard({
    super.key,
    required this.medicine,
    required this.currentAdminId,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final canModify = medicine.canEditOrDelete(currentAdminId);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6F8F7), Color(0xFFE3EAE6)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDark.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: canModify
                      ? AppTheme.primaryGreen.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  medicine.isSystemSeeded
                      ? 'رسمي'
                      : (canModify ? 'أضفته أنت' : 'مشترك'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: canModify
                        ? AppTheme.primaryDark
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              if (canModify)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: onEdit,
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onDelete,
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: AppTheme.dangerRed,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: AppMedicineImage(
                imageUrl: medicine.imageUrl,
                height: 82,
                fit: BoxFit.contain,
                iconSize: 42,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            medicine.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryDark,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            medicine.activeIngredient.isNotEmpty
                ? medicine.activeIngredient
                : medicine.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${medicine.defaultPrice.toStringAsFixed(0)} ج.م',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryGreen,
                ),
              ),
              Text(
                medicine.medicineId,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}