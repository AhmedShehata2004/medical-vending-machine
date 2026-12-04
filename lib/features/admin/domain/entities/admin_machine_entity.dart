import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';


class AdminMachineEntity extends Equatable {
  final String machineId;
  final String adminId;
  final String name;
  final String address;
  final LatLng location;
  final String status; // 'active' | 'maintenance' | 'offline'
  final String qrSecret;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminMachineEntity({
    required this.machineId,
    required this.adminId,
    required this.name,
    required this.address,
    required this.location,
    required this.status,
    required this.qrSecret,
    this.createdAt,
    this.updatedAt,
  });

  bool get isActive => status == 'active';
  bool isOwnedBy(String uid) => adminId == uid;

  AdminMachineEntity copyWith({
    String? machineId,
    String? adminId,
    String? name,
    String? address,
    LatLng? location,
    String? status,
    String? qrSecret,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AdminMachineEntity(
      machineId: machineId ?? this.machineId,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      address: address ?? this.address,
      location: location ?? this.location,
      status: status ?? this.status,
      qrSecret: qrSecret ?? this.qrSecret,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        machineId,
        adminId,
        name,
        address,
        location,
        status,
        qrSecret,
        createdAt,
        updatedAt,
      ];
}