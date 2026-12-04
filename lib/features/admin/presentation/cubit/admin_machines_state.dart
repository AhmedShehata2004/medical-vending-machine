import 'package:equatable/equatable.dart';
import '../../domain/entities/admin_machine_entity.dart';

abstract class AdminMachinesState extends Equatable {
  const AdminMachinesState();

  @override
  List<Object?> get props => [];
}

class AdminMachinesInitial extends AdminMachinesState {
  const AdminMachinesInitial();
}

class AdminMachinesLoading extends AdminMachinesState {
  const AdminMachinesLoading();
}

class AdminMachinesLoaded extends AdminMachinesState {
  final List<AdminMachineEntity> machines;

  const AdminMachinesLoaded({required this.machines});

  AdminMachinesLoaded copyWith({List<AdminMachineEntity>? machines}) {
    return AdminMachinesLoaded(machines: machines ?? this.machines);
  }

  @override
  List<Object?> get props => [machines];
}

class AdminMachineActionLoading extends AdminMachinesState {
  final List<AdminMachineEntity> machines;
  final String actionLabel;

  const AdminMachineActionLoading({
    required this.machines,
    required this.actionLabel,
  });

  @override
  List<Object?> get props => [machines, actionLabel];
}

class AdminMachineActionSuccess extends AdminMachinesState {
  final List<AdminMachineEntity> machines;
  final String message;

  const AdminMachineActionSuccess({
    required this.machines,
    required this.message,
  });

  @override
  List<Object?> get props => [machines, message];
}

class AdminMachinesError extends AdminMachinesState {
  final String message;
  final List<AdminMachineEntity> machines;

  const AdminMachinesError({
    required this.message,
    this.machines = const [],
  });

  @override
  List<Object?> get props => [message, machines];
}