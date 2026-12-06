import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/admin_machine_entity.dart';

class AdminMachineFormSheet extends StatefulWidget {
  final String adminId;
  final AdminMachineEntity? machineToEdit;
  final ValueChanged<AdminMachineEntity> onSave;

  const AdminMachineFormSheet({
    super.key,
    required this.adminId,
    required this.onSave,
    this.machineToEdit,
  });

  @override
  State<AdminMachineFormSheet> createState() => _AdminMachineFormSheetState();
}

class _AdminMachineFormSheetState extends State<AdminMachineFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final MapController _mapController = MapController();

  late final TextEditingController _idCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;

  late LatLng _selectedLocation;
  late String _status;
  bool _isLocating = false;

  bool get _isEditing => widget.machineToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.machineToEdit;
    final generatedId =
        'MCH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    _idCtrl = TextEditingController(text: existing?.machineId ?? generatedId);
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _addressCtrl = TextEditingController(text: existing?.address ?? '');
    _selectedLocation = existing?.location ?? LocationService.defaultLocation;
    _status = existing?.status ?? 'active';
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentGps() async {
    setState(() => _isLocating = true);
    final current = await LocationService().getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _selectedLocation = current;
      _isLocating = false;
    });
    _mapController.move(current, 15.5);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id = _idCtrl.text.trim();
    final machine = AdminMachineEntity(
      machineId: id,
      adminId: widget.machineToEdit?.adminId ?? widget.adminId,
      name: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      location: _selectedLocation,
      status: _status,
      qrSecret: widget.machineToEdit?.qrSecret.isNotEmpty == true
          ? widget.machineToEdit!.qrSecret
          : 'QR_$id',
      createdAt: widget.machineToEdit?.createdAt,
    );

    widget.onSave(machine);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                  _isEditing ? 'تعديل بيانات الماكينة' : 'إضافة ماكينة بيع جديدة',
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
                    labelText: 'كود الماكينة (مثال: MCH-1)',
                    prefixIcon: Icon(Icons.qr_code_2_rounded),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'كود الماكينة مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الماكينة',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'اسم الماكينة مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'العنوان بالتفصيل',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'العنوان مطلوب' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'حالة الماكينة',
                    prefixIcon: Icon(Icons.toggle_on_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'active', child: Text('شغالة (Active)')),
                    DropdownMenuItem(
                      value: 'maintenance',
                      child: Text('تحت الصيانة (Maintenance)'),
                    ),
                    DropdownMenuItem(value: 'offline', child: Text('متوقفة (Offline)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _status = val);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'حدد موقع الماكينة على الخريطة (OSM):',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isLocating ? null : _useCurrentGps,
                      icon: _isLocating
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_rounded, size: 16),
                      label: const Text('موقعي الحالي'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 195,
                    width: double.infinity,
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _selectedLocation,
                        initialZoom: 14.5,
                        onTap: (_, point) {
                          setState(() => _selectedLocation = point);
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.medical.vending.machine',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedLocation,
                              width: 44,
                              height: 44,
                              child: const Icon(
                                Icons.location_pin,
                                color: AppTheme.dangerRed,
                                size: 42,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'الإحداثيات: ${_selectedLocation.latitude.toStringAsFixed(5)}, ${_selectedLocation.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(_isEditing ? 'حفظ التعديلات' : 'إضافة الماكينة'),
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