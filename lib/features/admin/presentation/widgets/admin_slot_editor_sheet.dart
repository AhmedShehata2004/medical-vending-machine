import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';

class AdminSlotEditorSheet extends StatefulWidget {
  final MachineInventorySlotEntity slot;
  final List<AdminMedicineEntity> catalog;
  final ValueChanged<MachineInventorySlotEntity> onSave;
  final VoidCallback onClear;

  const AdminSlotEditorSheet({
    super.key,
    required this.slot,
    required this.catalog,
    required this.onSave,
    required this.onClear,
  });

  @override
  State<AdminSlotEditorSheet> createState() => _AdminSlotEditorSheetState();
}

class _AdminSlotEditorSheetState extends State<AdminSlotEditorSheet> {
  late final TextEditingController _priceCtrl;
  String _searchQuery = '';
  AdminMedicineEntity? _selectedMedicine;
  late int _stock;
  late int _maxCapacity;

  @override
  void initState() {
    super.initState();
    _stock = widget.slot.isAssigned ? widget.slot.stock : 10;
    _maxCapacity = widget.slot.maxCapacity > 0 ? widget.slot.maxCapacity : 10;
    _priceCtrl = TextEditingController(
      text: widget.slot.isAssigned
          ? widget.slot.price.toStringAsFixed(0)
          : '',
    );

    if (widget.slot.isAssigned) {
      for (final med in widget.catalog) {
        if (med.medicineId == widget.slot.medicineId) {
          _selectedMedicine = med;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  void _selectMedicine(AdminMedicineEntity med) {
    setState(() {
      _selectedMedicine = med;
      if (_priceCtrl.text.trim().isEmpty || !widget.slot.isAssigned) {
        _priceCtrl.text = med.defaultPrice.toStringAsFixed(0);
      }
    });
  }

  void _submit() {
    final med = _selectedMedicine;
    if (med == null && !widget.slot.isAssigned) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اختر دواءً من الكتالوج أولاً'),
          backgroundColor: AppTheme.dangerRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final price = double.tryParse(_priceCtrl.text.trim()) ??
        med?.defaultPrice ??
        widget.slot.price;

    final updatedSlot = MachineInventorySlotEntity(
      slotId: widget.slot.slotId,
      machineId: widget.slot.machineId,
      medicineId: med?.medicineId ?? widget.slot.medicineId,
      name: med?.name ?? widget.slot.name,
      activeIngredient: med?.activeIngredient ?? widget.slot.activeIngredient,
      category: med?.category ?? widget.slot.category,
      imageUrl: med?.imageUrl ?? widget.slot.imageUrl,
      price: price,
      stock: _stock.clamp(0, _maxCapacity),
      maxCapacity: _maxCapacity,
    );

    widget.onSave(updatedSlot);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final filteredCatalog = query.isEmpty
        ? widget.catalog
        : widget.catalog.where((m) {
            return m.name.toLowerCase().contains(query) ||
                m.activeIngredient.toLowerCase().contains(query) ||
                m.category.toLowerCase().contains(query);
          }).toList();

    return Directionality(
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'إدارة الخانة ${widget.slot.slotId}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  if (widget.slot.isAssigned)
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onClear();
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppTheme.dangerRed,
                      ),
                      label: const Text(
                        'تفريغ الخانة',
                        style: TextStyle(
                          color: AppTheme.dangerRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'ابحث عن دواء من الكتالوج...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 112,
                child: filteredCatalog.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد أدوية في الكتالوج',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filteredCatalog.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final med = filteredCatalog[index];
                          final isSelected =
                              _selectedMedicine?.medicineId == med.medicineId;
                          return GestureDetector(
                            onTap: () => _selectMedicine(med),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 108,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.softBackground
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryDark
                                      : AppTheme.borderSubtle,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppMedicineImage(
                                    imageUrl: med.imageUrl,
                                    height: 44,
                                    fit: BoxFit.contain,
                                    iconSize: 28,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    med.name,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'سعر البيع داخل هذه الماكينة (ج.م)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'الكمية المتاحة',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        Text(
                          'الحد الأقصى: $_maxCapacity',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _StepButton(
                          icon: Icons.remove,
                          onTap: _stock > 0
                              ? () => setState(() => _stock--)
                              : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            '$_stock',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ),
                        _StepButton(
                          icon: Icons.add,
                          onTap: _stock < _maxCapacity
                              ? () => setState(() => _stock++)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: () => setState(() => _stock = _maxCapacity),
                          style: TextButton.styleFrom(
                            backgroundColor: AppTheme.softBackground,
                            foregroundColor: AppTheme.primaryDark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          child: Text(
                            'تعبئة ($_maxCapacity)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text('حفظ في الخانة ${widget.slot.slotId}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: onTap != null ? AppTheme.primaryGreen : Colors.grey.shade300,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: Colors.white),
      ),
    );
  }
}