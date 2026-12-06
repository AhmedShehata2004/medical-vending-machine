import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/user_machine_entity.dart';

class UserMachineModel extends UserMachineEntity {
  const UserMachineModel({
    required super.machineId,
    required super.adminId,
    required super.name,
    required super.address,
    required super.location,
    required super.status,
    required super.qrSecret,
    super.distanceInMeters = 0.0,
  });

  factory UserMachineModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final geo = data['location'] as GeoPoint?;

    return UserMachineModel(
      machineId: data['machineId'] as String? ?? doc.id,
      adminId: data['adminId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      address: data['address'] as String? ?? '',
      location: geo != null
          ? LatLng(geo.latitude, geo.longitude)
          : const LatLng(30.0444, 31.2357),
      status: data['status'] as String? ?? 'active',
      qrSecret: data['qrSecret'] as String? ?? '',
    );
  }
}