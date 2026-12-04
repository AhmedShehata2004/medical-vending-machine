import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/admin_machine_entity.dart';

class AdminMachineModel extends AdminMachineEntity {
  const AdminMachineModel({
    required super.machineId,
    required super.adminId,
    required super.name,
    required super.address,
    required super.location,
    required super.status,
    required super.qrSecret,
    super.createdAt,
    super.updatedAt,
  });

  factory AdminMachineModel.fromEntity(AdminMachineEntity entity) {
    return AdminMachineModel(
      machineId: entity.machineId,
      adminId: entity.adminId,
      name: entity.name,
      address: entity.address,
      location: entity.location,
      status: entity.status,
      qrSecret: entity.qrSecret,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory AdminMachineModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final geo = data['location'] as GeoPoint?;

    return AdminMachineModel(
      machineId: data['machineId'] as String? ?? doc.id,
      adminId: data['adminId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      address: data['address'] as String? ?? '',
      location: geo != null
          ? LatLng(geo.latitude , geo.longitude)
          : const LatLng(30.0444, 31.2357),
      status: data['status'] as String? ?? 'active',
      qrSecret: data['qrSecret'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'machineId': machineId,
      'adminId': adminId,
      'name': name,
      'address': address,
      'location': GeoPoint(location.latitude, location.longitude),
      'status': status,
      'qrSecret': qrSecret,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'address': address,
      'location': GeoPoint(location.latitude, location.longitude),
      'status': status,
      'qrSecret': qrSecret,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}