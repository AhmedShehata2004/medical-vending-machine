import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/map_launcher_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/admin_machine_entity.dart';
import '../cubit/admin_machines_cubit.dart';
import '../cubit/admin_machines_state.dart';
import '../widgets/admin_machine_card.dart';
import '../widgets/admin_machine_form_sheet.dart';

class AdminMachinesTab extends StatelessWidget {
  final String adminId;
  final String searchQuery;
  final ValueChanged<AdminMachineEntity> onOpenMatrix;

  const AdminMachinesTab({
    super.key,
    required this.adminId,
    required this.searchQuery,
    required this.onOpenMatrix,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminMachinesCubit, AdminMachinesState>(
      listener: (context, state) {
        if (state is AdminMachineActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.primaryGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is AdminMachinesError) {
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
        if (state is AdminMachinesLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryGreen),
          );
        }

        final allMachines = _extractMachines(state);
        final query = searchQuery.trim().toLowerCase();
        final filtered = query.isEmpty
            ? allMachines
            : allMachines.where((m) {
                return m.name.toLowerCase().contains(query) ||
                    m.address.toLowerCase().contains(query) ||
                    m.machineId.toLowerCase().contains(query);
              }).toList();

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ماكيناتي (${filtered.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openFormSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة ماكينة'),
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
            if (state is AdminMachineActionLoading) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(color: AppTheme.primaryGreen),
            ],
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              _buildEmptyState(context)
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final machine = filtered[index];
                  return AdminMachineCard(
                    machine: machine,
                    onOpenMatrix: () => onOpenMatrix(machine),
                    onOpenMap: () {
                      MapLauncherService.openOsmLocation(
                        latitude: machine.location.latitude,
                        longitude: machine.location.longitude,
                      );
                    },
                    onEdit: () => _openFormSheet(context, machine: machine),
                    onDelete: () => _confirmDelete(context, machine),
                    onStatusChanged: (newStatus) {
                      context.read<AdminMachinesCubit>().updateMachineStatus(
                        machineId: machine.machineId,
                        adminId: adminId,
                        status: newStatus,
                      );
                    },
                  );
                },
              ),
          ],
        );
      },
    );
  }

  List<AdminMachineEntity> _extractMachines(AdminMachinesState state) {
    if (state is AdminMachinesLoaded) return state.machines;
    if (state is AdminMachineActionLoading) return state.machines;
    if (state is AdminMachineActionSuccess) return state.machines;
    if (state is AdminMachinesError) return state.machines;
    return const [];
  }

  void _openFormSheet(BuildContext context, {AdminMachineEntity? machine}) {
    final cubit = context.read<AdminMachinesCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AdminMachineFormSheet(
        adminId: adminId,
        machineToEdit: machine,
        onSave: (saved) {
          if (machine == null) {
            cubit.createMachine(saved);
          } else {
            cubit.updateMachine(machine: saved, currentAdminId: adminId);
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, AdminMachineEntity machine) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('حذف الماكينة'),
        content: Text(
          'هل أنت متأكد من حذف "${machine.name}" مع جميع خاناتها (5×5)؟',
        ),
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
              context.read<AdminMachinesCubit>().deleteMachine(
                machineId: machine.machineId,
                adminId: adminId,
              );
            },
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.storefront_outlined,
            size: 52,
            color: AppTheme.primaryGreen,
          ),
          const SizedBox(height: 12),
          const Text(
            'لا توجد ماكينات مسجلة باسمك حتى الآن',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'اضغط على "إضافة ماكينة" لتسجيل أول ماكينة وتحديد موقعها على خرائط جوجل.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
