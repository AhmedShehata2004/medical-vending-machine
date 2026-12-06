import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../../domain/repositories/user_store_repository.dart';
import 'user_store_state.dart';

class UserStoreCubit extends Cubit<UserStoreState> {
  final UserStoreRepository repository;
  final LocationService locationService;

  StreamSubscription<List<UserMachineEntity>>? _machinesSub;
  StreamSubscription<List<UserMedicineSlotEntity>>? _inventorySub;

  UserStoreCubit({
    required this.repository,
    required this.locationService,
  }) : super(const UserStoreState());

  Future<void> initStore() async {
    emit(state.copyWith(isLoadingMachines: true, clearError: true));

    final currentLoc = await locationService.getCurrentLocation();
    final usedFallback = currentLoc == LocationService.defaultLocation;

    if (isClosed) return;
    emit(state.copyWith(
      userLocation: currentLoc,
      isUsingDefaultLocation: usedFallback,
    ));

    _machinesSub?.cancel();
    _machinesSub = repository.watchActiveMachines().listen(
      (rawMachines) {
        if (isClosed) return;

        final withDistances = rawMachines.map((m) {
          final dist =
              locationService.calculateDistanceInMeters(currentLoc, m.location);
          return m.copyWith(distanceInMeters: dist);
        }).toList()
          ..sort((a, b) => a.distanceInMeters.compareTo(b.distanceInMeters));

        UserMachineEntity? nextSelected = state.selectedMachine;
        if (nextSelected != null) {
          final stillActive = withDistances
              .where((m) => m.machineId == nextSelected!.machineId)
              .toList();
          nextSelected =
              stillActive.isNotEmpty ? stillActive.first : null;
        }
        nextSelected ??= withDistances.isNotEmpty ? withDistances.first : null;

        final machineChanged =
            nextSelected?.machineId != state.selectedMachine?.machineId;

        emit(state.copyWith(
          isLoadingMachines: false,
          machines: withDistances,
          selectedMachine: nextSelected,
          clearSelectedMachine: nextSelected == null,
          availableMedicines:
              nextSelected == null ? const [] : state.availableMedicines,
        ));

        if (nextSelected != null &&
            (machineChanged || _inventorySub == null)) {
          _watchInventoryFor(nextSelected.machineId);
        }
      },
      onError: (e) {
        if (isClosed) return;
        emit(state.copyWith(
          isLoadingMachines: false,
          errorMessage: 'تعذر تحميل الماكينات القريبة: $e',
        ));
      },
    );
  }

  void _watchInventoryFor(String machineId) {
    _inventorySub?.cancel();
    emit(state.copyWith(isLoadingInventory: true, clearError: true));

    _inventorySub =
        repository.watchMachineAvailableMedicines(machineId).listen(
      (slots) {
        if (isClosed) return;
        slots.sort((a, b) => a.slotId.compareTo(b.slotId));
        emit(state.copyWith(
          isLoadingInventory: false,
          availableMedicines: slots,
        ));
      },
      onError: (e) {
        if (isClosed) return;
        emit(state.copyWith(
          isLoadingInventory: false,
          errorMessage: 'تعذر تحميل أدوية الماكينة: $e',
        ));
      },
    );
  }

  void selectMachine(UserMachineEntity machine) {
    if (state.selectedMachine?.machineId == machine.machineId) return;
    emit(state.copyWith(
      selectedMachine: machine,
      selectedCategory: 'الكل',
      clearError: true,
    ));
    _watchInventoryFor(machine.machineId);
  }

  void setCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<void> searchAcrossMachines(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(
        crossMachineResults: const [],
        isSearchingAcrossMachines: false,
      ));
      return;
    }

    emit(state.copyWith(isSearchingAcrossMachines: true, clearError: true));
    final result = await repository.searchMedicineAcrossMachines(
      query: trimmed,
      machines: state.machines,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        isSearchingAcrossMachines: false,
        errorMessage: failure.message,
      )),
      (matches) => emit(state.copyWith(
        isSearchingAcrossMachines: false,
        crossMachineResults: matches,
      )),
    );
  }

  Future<void> refreshGps() async {
    final loc = await locationService.getCurrentLocation();
    if (isClosed) return;
    final usedFallback = loc == LocationService.defaultLocation;

    final updatedMachines = state.machines.map((m) {
      final dist = locationService.calculateDistanceInMeters(loc, m.location);
      return m.copyWith(distanceInMeters: dist);
    }).toList()
      ..sort((a, b) => a.distanceInMeters.compareTo(b.distanceInMeters));

    emit(state.copyWith(
      userLocation: loc,
      isUsingDefaultLocation: usedFallback,
      machines: updatedMachines,
    ));
  }

  @override
  Future<void> close() {
    _machinesSub?.cancel();
    _inventorySub?.cancel();
    return super.close();
  }
}