import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class UserMachineEntity extends Equatable {
  final String machineId;
  final String adminId;
  final String name;
  final String address;
  final LatLng location;
  final String status;
  final String qrSecret;
  final double distanceInMeters;

  const UserMachineEntity({
    required this.machineId,
    required this.adminId,
    required this.name,
    required this.address,
    required this.location,
    required this.status,
    required this.qrSecret,
    this.distanceInMeters = 0.0,
  });

  bool get isActive => status == 'active';

  String get formattedDistance {
    if (distanceInMeters <= 0) return '';
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toStringAsFixed(0)} متر';
    }
    return '${(distanceInMeters / 1000).toStringAsFixed(1)} كم';
  }

  UserMachineEntity copyWith({
    String? machineId,
    String? adminId,
    String? name,
    String? address,
    LatLng? location,
    String? status,
    String? qrSecret,
    double? distanceInMeters,
  }) {
    return UserMachineEntity(
      machineId: machineId ?? this.machineId,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      address: address ?? this.address,
      location: location ?? this.location,
      status: status ?? this.status,
      qrSecret: qrSecret ?? this.qrSecret,
      distanceInMeters: distanceInMeters ?? this.distanceInMeters,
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
        distanceInMeters,
      ];
}