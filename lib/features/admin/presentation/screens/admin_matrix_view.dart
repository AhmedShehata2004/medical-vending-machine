import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/admin_machine_entity.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';
import '../cubit/admin_inventory_cubit.dart';
import '../cubit/admin_inventory_state.dart';
import '../widgets/admin_slot_editor_sheet.dart';

class AdminMatrixView extends StatelessWidget {
  final AdminMachineEntity machine;
  final String adminId;
  final List<AdminMedicineEntity> catalog;

  const AdminMatrixView({
    super.key,
    required this.machine,
    required this.adminId,
    required this.catalog,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AdminInventoryCubit>()
            ..loadInventory(machineId: machine.machineId, adminId: adminId),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppTheme.scaffoldBackground,
          appBar: AppBar(
            title: Column(
              children: [
                Text(
                  machine.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                Text(
                  'مصفوفة الخانات 5×5 (${machine.machineId})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          body: BlocConsumer<AdminInventoryCubit, AdminInventoryState>(
            listener: (context, state) {
              if (state is AdminInventoryActionSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppTheme.primaryGreen,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else if (state is AdminInventoryError) {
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
              if (state is AdminInventoryLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryGreen,
                  ),
                );
              }

              final slots = _extractSlots(state);
              final assignedCount = slots.where((s) => s.isAssigned).length;
              final lowStockCount = slots
                  .where((s) => s.isAssigned && s.isLowStock)
                  .length;

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'الممتلئ: $assignedCount / 25',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          Row(
                            children: [
                              const _LegendDot(
                                color: AppTheme.primaryGreen,
                                label: 'متاح',
                              ),
                              const SizedBox(width: 8),
                              _LegendDot(
                                color: const Color(0xFFD97706),
                                label: 'نقص ($lowStockCount)',
                              ),
                              const SizedBox(width: 8),
                              const _LegendDot(
                                color: AppTheme.dangerRed,
                                label: 'نفذ',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (state is AdminInventoryActionLoading) ...[
                      const SizedBox(height: 8),
                      const LinearProgressIndicator(
                        color: AppTheme.primaryGreen,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.72,
                            ),
                        itemCount: slots.length,
                        itemBuilder: (context, index) {
                          final slot = slots[index];
                          final resolvedSlot = _resolveLatestImage(slot);
                          return _SlotTile(
                            slot: resolvedSlot,
                            onTap: () => _openSlotEditor(context, resolvedSlot),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  MachineInventorySlotEntity _resolveLatestImage(
    MachineInventorySlotEntity slot,
  ) {
    if (!slot.isAssigned || slot.imageUrl.startsWith('http')) return slot;
    for (final med in catalog) {
      if (med.medicineId == slot.medicineId &&
          med.imageUrl.startsWith('http')) {
        return slot.copyWith(imageUrl: med.imageUrl);
      }
    }
    return slot;
  }

  List<MachineInventorySlotEntity> _extractSlots(AdminInventoryState state) {
    if (state is AdminInventoryLoaded) return state.slots;
    if (state is AdminInventoryActionLoading) return state.slots;
    if (state is AdminInventoryActionSuccess) return state.slots;
    if (state is AdminInventoryError) return state.slots;
    return const [];
  }

  void _openSlotEditor(BuildContext context, MachineInventorySlotEntity slot) {
    final cubit = context.read<AdminInventoryCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AdminSlotEditorSheet(
        slot: slot,
        catalog: catalog,
        onSave: (updated) {
          cubit.assignOrUpdateSlot(adminId: adminId, slot: updated);
        },
        onClear: () {
          cubit.clearSlot(
            machineId: machine.machineId,
            adminId: adminId,
            slotId: slot.slotId,
          );
        },
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  final MachineInventorySlotEntity slot;
  final VoidCallback onTap;

  const _SlotTile({required this.slot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _slotAccentColor();
    final bgColor = !slot.isAssigned
        ? const Color(0xFFF3F6F4)
        : color.withValues(alpha: 0.1);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: slot.isAssigned ? color : AppTheme.borderSubtle,
            width: slot.isAssigned ? 1.4 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  slot.slotId,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: slot.isAssigned ? color : AppTheme.textSecondary,
                  ),
                ),
                if (slot.isAssigned)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${slot.stock}',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Center(
                child: slot.isAssigned
                    ? AppMedicineImage(
                        imageUrl: slot.imageUrl,
                        height: 30,
                        fit: BoxFit.contain,
                        iconSize: 22,
                      )
                    : const Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: AppTheme.textSecondary,
                      ),
              ),
            ),
            Text(
              slot.isAssigned ? slot.name : 'فارغة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: slot.isAssigned
                    ? AppTheme.primaryDark
                    : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _slotAccentColor() {
    if (!slot.isAssigned) return AppTheme.textSecondary;
    if (slot.isEmpty) return AppTheme.dangerRed;
    if (slot.isLowStock) return const Color(0xFFD97706);
    return AppTheme.primaryGreen;
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
