import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/admin_machine_entity.dart';

class AdminMachineCard extends StatelessWidget {
  final AdminMachineEntity machine;
  final VoidCallback onOpenMatrix;
  final VoidCallback onOpenMap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onStatusChanged;

  const AdminMachineCard({
    super.key,
    required this.machine,
    required this.onOpenMatrix,
    required this.onOpenMap,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statusInfo = _statusStyle(machine.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEDF3EF)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDark.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.softBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_pharmacy_rounded,
                  color: AppTheme.primaryDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      machine.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${machine.machineId} • ${machine.address}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: onStatusChanged,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'active', child: Text('شغالة')),
                  PopupMenuItem(value: 'maintenance', child: Text('صيانة')),
                  PopupMenuItem(value: 'offline', child: Text('متوقفة')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusInfo.bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusInfo.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusInfo.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: statusInfo.color,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: statusInfo.color,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onOpenMatrix,
                  icon: const Icon(Icons.grid_view_rounded, size: 17),
                  label: const Text(
                    'المصفوفة 5×5',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _IconActionButton(
                icon: Icons.location_on_outlined,
                color: AppTheme.primaryGreen,
                tooltip: 'الموقع على الخريطة',
                onTap: onOpenMap,
              ),
              const SizedBox(width: 6),
              _IconActionButton(
                icon: Icons.edit_outlined,
                color: Colors.blueGrey.shade700,
                tooltip: 'تعديل الماكينة',
                onTap: onEdit,
              ),
              const SizedBox(width: 6),
              _IconActionButton(
                icon: Icons.delete_outline_rounded,
                color: AppTheme.dangerRed,
                tooltip: 'حذف الماكينة',
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  ({String label, Color color, Color bgColor}) _statusStyle(String status) {
    switch (status) {
      case 'maintenance':
        return (
          label: 'صيانة',
          color: const Color(0xFFB45309),
          bgColor: const Color(0xFFFEF3C7),
        );
      case 'offline':
        return (
          label: 'متوقفة',
          color: AppTheme.dangerRed,
          bgColor: const Color(0xFFFEE2E2),
        );
      default:
        return (
          label: 'شغالة',
          color: AppTheme.primaryGreen,
          bgColor: AppTheme.softBackground,
        );
    }
  }
}

class _IconActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _IconActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
      ),
    );
  }
}