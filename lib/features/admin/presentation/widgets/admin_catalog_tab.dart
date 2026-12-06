import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../cubit/admin_medicine_catalog_cubit.dart';
import '../cubit/admin_medicine_catalog_state.dart';
import '../widgets/admin_medicine_card.dart';
import '../widgets/admin_medicine_form_sheet.dart';

class AdminCatalogTab extends StatefulWidget {
  final String currentAdminId;
  final String searchQuery;

  const AdminCatalogTab({
    super.key,
    required this.currentAdminId,
    required this.searchQuery,
  });

  @override
  State<AdminCatalogTab> createState() => _AdminCatalogTabState();
}

class _AdminCatalogTabState extends State<AdminCatalogTab> {
  static const List<String> _categoryFilters = [
    'الكل',
    'مسكنات وخافض حرارة',
    'مضادات حيوية ومطهرات',
    'أدوية البرد والإنفلونزا والسعال',
    'أدوية الجهاز الهضمي والقولون',
    'فيتامينات ومكملات غذائية',
    'إسعافات أولية وضمادات',
  ];

  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminMedicineCatalogCubit, AdminMedicineCatalogState>(
      listener: (context, state) {
        if (state is AdminCatalogActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.primaryGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is AdminCatalogError) {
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
        if (state is AdminCatalogLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryGreen),
          );
        }

        final allMedicines = _extractMedicines(state);
        final query = widget.searchQuery.trim().toLowerCase();

        final filtered = allMedicines.where((med) {
          final matchesCategory =
              _selectedCategory == 'الكل' || med.category == _selectedCategory;
          final matchesQuery = query.isEmpty ||
              med.name.toLowerCase().contains(query) ||
              med.activeIngredient.toLowerCase().contains(query) ||
              med.medicineId.toLowerCase().contains(query);
          return matchesCategory && matchesQuery;
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categoryFilters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categoryFilters[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryDark
                            : const Color(0xFFF0F4F1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryDark
                              : AppTheme.borderSubtle,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الكتالوج العام (${filtered.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openFormSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة دواء'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
            if (state is AdminCatalogActionLoading) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(color: AppTheme.primaryGreen),
            ],
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              _buildEmptyState()
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final med = filtered[index];
                  return AdminMedicineCard(
                    medicine: med,
                    currentAdminId: widget.currentAdminId,
                    onEdit: () => _openFormSheet(context, medicine: med),
                    onDelete: () => _confirmDelete(context, med),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  List<AdminMedicineEntity> _extractMedicines(AdminMedicineCatalogState state) {
    if (state is AdminCatalogLoaded) return state.medicines;
    if (state is AdminMedicineImageUploading) return state.medicines;
    if (state is AdminMedicineImageUploaded) return state.medicines;
    if (state is AdminCatalogActionLoading) return state.medicines;
    if (state is AdminCatalogActionSuccess) return state.medicines;
    if (state is AdminCatalogError) return state.medicines;
    return const [];
  }

  void _openFormSheet(BuildContext context, {AdminMedicineEntity? medicine}) {
    final cubit = context.read<AdminMedicineCatalogCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AdminMedicineFormSheet(
          currentAdminId: widget.currentAdminId,
          medicineToEdit: medicine,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AdminMedicineEntity medicine) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('حذف الدواء'),
        content: Text('هل تريد حذف "${medicine.name}" من الكتالوج العام؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<AdminMedicineCatalogCubit>().deleteMedicine(
                    medicineId: medicine.medicineId,
                    currentAdminId: widget.currentAdminId,
                  );
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.medication_outlined,
            size: 50,
            color: AppTheme.primaryGreen,
          ),
          SizedBox(height: 12),
          Text(
            'لا توجد أدوية مطابقة للبحث أو التصنيف',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}