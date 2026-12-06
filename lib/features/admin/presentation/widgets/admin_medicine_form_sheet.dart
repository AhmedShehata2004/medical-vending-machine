import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../cubit/admin_medicine_catalog_cubit.dart';
import '../cubit/admin_medicine_catalog_state.dart';

class AdminMedicineFormSheet extends StatefulWidget {
  final String currentAdminId;
  final AdminMedicineEntity? medicineToEdit;

  const AdminMedicineFormSheet({
    super.key,
    required this.currentAdminId,
    this.medicineToEdit,
  });

  @override
  State<AdminMedicineFormSheet> createState() => _AdminMedicineFormSheetState();
}

class _AdminMedicineFormSheetState extends State<AdminMedicineFormSheet> {
  static const List<String> _categories = [
    'مسكنات وخافض حرارة',
    'مضادات حيوية ومطهرات',
    'أدوية البرد والإنفلونزا والسعال',
    'أدوية الجهاز الهضمي والقولون',
    'فيتامينات ومكملات غذائية',
    'إسعافات أولية وضمادات',
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _idCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ingredientCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _imageUrlCtrl;

  late String _selectedCategory;

  bool get _isEditing => widget.medicineToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.medicineToEdit;
    final generatedId =
        'MED-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    _idCtrl = TextEditingController(text: existing?.medicineId ?? generatedId);
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _ingredientCtrl =
        TextEditingController(text: existing?.activeIngredient ?? '');
    _priceCtrl = TextEditingController(
      text: existing != null ? existing.defaultPrice.toStringAsFixed(0) : '',
    );
    final initialImage = existing?.imageUrl ?? '';
    _imageUrlCtrl = TextEditingController(
      text: initialImage.startsWith('data:image') ? '' : initialImage,
    );

    _selectedCategory =
        existing != null && _categories.contains(existing.category)
            ? existing.category
            : _categories.first;
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _ingredientCtrl.dispose();
    _priceCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;

    context.read<AdminMedicineCatalogCubit>().uploadMedicineImage(
          ImageUploadPayload(
            bytes: bytes,
            fileName: file.name,
            folder: 'medicines',
          ),
        );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final med = AdminMedicineEntity(
      medicineId: _idCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      activeIngredient: _ingredientCtrl.text.trim(),
      category: _selectedCategory,
      defaultPrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      imageUrl: _imageUrlCtrl.text.trim(),
      createdByAdminId:
          widget.medicineToEdit?.createdByAdminId ?? widget.currentAdminId,
      createdAt: widget.medicineToEdit?.createdAt,
    );

    final cubit = context.read<AdminMedicineCatalogCubit>();
    if (_isEditing) {
      cubit.updateMedicine(
        medicine: med,
        currentAdminId: widget.currentAdminId,
      );
    } else {
      cubit.addMedicine(
        medicine: med,
        currentAdminId: widget.currentAdminId,
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdminMedicineCatalogCubit, AdminMedicineCatalogState>(
      listener: (context, state) {
        if (state is AdminMedicineImageUploaded) {
          setState(() => _imageUrlCtrl.text = state.imageUrl);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم رفع الصورة بنجاح وحفظ الرابط'),
              backgroundColor: AppTheme.primaryGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        else if (state is AdminCatalogError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.dangerRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: const BoxDecoration(
            color: AppTheme.scaffoldBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _isEditing
                        ? 'تعديل بيانات الدواء'
                        : 'إضافة دواء جديد للكتالوج العام',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _idCtrl,
                    enabled: !_isEditing,
                    decoration: const InputDecoration(
                      labelText: 'كود الدواء (مثال: MED-PANADOL)',
                      prefixIcon: Icon(Icons.tag_rounded),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'كود الدواء مطلوب' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم الدواء (عربي وإنجليزي)',
                      hintText: 'مثال: كتافلام (Cataflam)',
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'اسم الدواء مطلوب' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ingredientCtrl,
                    decoration: const InputDecoration(
                      labelText: 'المادة الفعالة',
                      prefixIcon: Icon(Icons.science_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'التصنيف الطبي',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'السعر الافتراضي (ج.م)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed < 0) {
                        return 'أدخل سعراً صحيحاً';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  BlocBuilder<AdminMedicineCatalogCubit,
                      AdminMedicineCatalogState>(
                    builder: (context, state) {
                      final isUploading = state is AdminMedicineImageUploading;
                      return Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: isUploading
                                ? const Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  )
                                : AppMedicineImage(
                                    imageUrl: _imageUrlCtrl.text,
                                    fit: BoxFit.contain,
                                    iconSize: 28,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: isUploading ? null : _pickAndUploadImage,
                              icon: const Icon(Icons.cloud_upload_outlined),
                              label: Text(
                                isUploading
                                    ? 'جاري رفع الصورة...'
                                    : (_imageUrlCtrl.text.isEmpty
                                        ? 'رفع صورة الدواء'
                                        : 'تغيير الصورة'),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryDark,
                                side: const BorderSide(
                                  color: AppTheme.primaryGreen,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text(
                        _isEditing ? 'حفظ التعديلات' : 'إضافة للكتالوج',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}