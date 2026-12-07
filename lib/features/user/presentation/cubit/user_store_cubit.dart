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
  StreamSubscription<bool>? _gpsStatusSub;
  bool _userManuallySelectedMachine = false;
  bool _hasRealGps = false;

  UserStoreCubit({
    required this.repository,
    required this.locationService,
  }) : super(const UserStoreState(isUsingDefaultLocation: true));

  Future<void> initStore() async {
    emit(state.copyWith(isLoadingMachines: true, clearError: true));

    _startGpsStatusListener();

    _machinesSub?.cancel();
    _machinesSub = repository.watchActiveMachines().listen(
      (rawMachines) {
        if (isClosed) return;
        _applyMachinesUpdate(
          rawMachines,
          state.userLocation,
          hasRealGps: _hasRealGps,
        );
      },
      onError: (e) {
        if (isClosed) return;
        emit(state.copyWith(
          isLoadingMachines: false,
          errorMessage: 'تعذر تحميل الماكينات القريبة: $e',
        ));
      },
    );

    await refreshGps(selectNearest: !_userManuallySelectedMachine);
  }

  void _startGpsStatusListener() {
    _gpsStatusSub?.cancel();
    _gpsStatusSub = locationService.watchLocationServiceStatus().listen(
      (enabled) {
        if (isClosed) return;
        if (!enabled) {
          _handleGpsDisabledImmediately();
        } else {
          refreshGps(
            selectNearest:
                !_userManuallySelectedMachine || state.selectedMachine == null,
          );
        }
      },
      onError: (_) {},
    );
  }

  void _handleGpsDisabledImmediately() {
    _hasRealGps = false;
    final clearedMachines = state.machines
        .map((m) => m.copyWith(distanceInMeters: 0.0))
        .toList();

    final shouldClearSelection = !_userManuallySelectedMachine;
    if (shouldClearSelection) {
      _inventorySub?.cancel();
      _inventorySub = null;
    }

    emit(state.copyWith(
      userLocation: LocationService.defaultLocation,
      isUsingDefaultLocation: true,
      machines: clearedMachines,
      clearSelectedMachine: shouldClearSelection,
      availableMedicines:
          shouldClearSelection ? const [] : state.availableMedicines,
      isLoadingInventory:
          shouldClearSelection ? false : state.isLoadingInventory,
    ));
  }

  void _applyMachinesUpdate(
    List<UserMachineEntity> rawMachines,
    LatLng referenceLocation, {
    required bool hasRealGps,
    bool forceSelectNearest = false,
  }) {
    final withDistances = rawMachines.map((m) {
      final dist = hasRealGps
          ? locationService.calculateDistanceInMeters(
              referenceLocation,
              m.location,
            )
          : 0.0;
      return m.copyWith(distanceInMeters: dist);
    }).toList();

    if (hasRealGps) {
      withDistances.sort(
        (a, b) => a.distanceInMeters.compareTo(b.distanceInMeters),
      );
    }

    UserMachineEntity? nextSelected;
    if (forceSelectNearest && hasRealGps) {
      nextSelected = withDistances.isNotEmpty ? withDistances.first : null;
    } else if (state.selectedMachine != null) {
      final stillActive = withDistances
          .where((m) => m.machineId == state.selectedMachine!.machineId)
          .toList();
      nextSelected = stillActive.isNotEmpty ? stillActive.first : null;
    } else if (hasRealGps && !_userManuallySelectedMachine) {
      nextSelected = withDistances.isNotEmpty ? withDistances.first : null;
    } else {
      // GPS is off and user hasn't picked a machine yet -> show Home Map with all machines
      nextSelected = null;
    }

    final machineChanged =
        nextSelected?.machineId != state.selectedMachine?.machineId;

    emit(state.copyWith(
      isLoadingMachines: false,
      machines: withDistances,
      selectedMachine: nextSelected,
      clearSelectedMachine: nextSelected == null,
      isLoadingInventory: nextSelected == null ? false : state.isLoadingInventory,
      availableMedicines:
          nextSelected == null ? const [] : state.availableMedicines,
    ));

    if (nextSelected != null && (machineChanged || _inventorySub == null)) {
      _watchInventoryFor(nextSelected.machineId);
    }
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
    _userManuallySelectedMachine = true;
    if (state.selectedMachine?.machineId == machine.machineId) return;
    emit(state.copyWith(
      selectedMachine: machine,
      selectedCategory: 'الكل',
      clearError: true,
    ));
    _watchInventoryFor(machine.machineId);
  }

  void clearSelectedMachineToShowMap() {
    _userManuallySelectedMachine = true;
    _inventorySub?.cancel();
    _inventorySub = null;
    emit(state.copyWith(
      clearSelectedMachine: true,
      availableMedicines: const [],
      isLoadingInventory: false,
    ));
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

  Future<void> refreshGps({bool selectNearest = true}) async {
    final res = await locationService.fetchLocationWithStatus();
    if (isClosed) return;

    if (!res.isRealGps) {
      _handleGpsDisabledImmediately();
      return;
    }

    _hasRealGps = true;
    emit(state.copyWith(
      userLocation: res.location,
      isUsingDefaultLocation: false,
    ));

    if (state.machines.isNotEmpty) {
      _applyMachinesUpdate(
        state.machines,
        res.location,
        hasRealGps: true,
        forceSelectNearest: selectNearest,
      );
    }
  }

  Future<void> enableGpsAndRefresh() async {
    await locationService.openLocationSettingsIfNeeded();
    await refreshGps(selectNearest: true);
  }

  @override
  Future<void> close() {
    _gpsStatusSub?.cancel();
    _machinesSub?.cancel();
    _inventorySub?.cancel();
    return super.close();
  }
}
