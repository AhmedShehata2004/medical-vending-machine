import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';

class UserStoreState extends Equatable {
  final bool isLoadingMachines;
  final bool isLoadingInventory;
  final bool isSearchingAcrossMachines;
  final bool isUsingDefaultLocation;
  final LatLng userLocation;
  final List<UserMachineEntity> machines;
  final UserMachineEntity? selectedMachine;
  final List<UserMedicineSlotEntity> availableMedicines;
  final String selectedCategory;
  final String searchQuery;
  final List<CrossMachineSearchResultEntity> crossMachineResults;
  final String? errorMessage;

  const UserStoreState({
    this.isLoadingMachines = true,
    this.isLoadingInventory = false,
    this.isSearchingAcrossMachines = false,
    this.isUsingDefaultLocation = false,
    this.userLocation = const LatLng(30.0444, 31.2357),
    this.machines = const [],
    this.selectedMachine,
    this.availableMedicines = const [],
    this.selectedCategory = 'الكل',
    this.searchQuery = '',
    this.crossMachineResults = const [],
    this.errorMessage,
  });

  List<UserMedicineSlotEntity> get filteredMedicines {
    final q = searchQuery.trim().toLowerCase();
    return availableMedicines.where((item) {
      final matchesCategory =
          selectedCategory == 'الكل' || item.category == selectedCategory;
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.activeIngredient.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  UserStoreState copyWith({
    bool? isLoadingMachines,
    bool? isLoadingInventory,
    bool? isSearchingAcrossMachines,
    bool? isUsingDefaultLocation,
    LatLng? userLocation,
    List<UserMachineEntity>? machines,
    UserMachineEntity? selectedMachine,
    bool clearSelectedMachine = false,
    List<UserMedicineSlotEntity>? availableMedicines,
    String? selectedCategory,
    String? searchQuery,
    List<CrossMachineSearchResultEntity>? crossMachineResults,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UserStoreState(
      isLoadingMachines: isLoadingMachines ?? this.isLoadingMachines,
      isLoadingInventory: isLoadingInventory ?? this.isLoadingInventory,
      isSearchingAcrossMachines:
          isSearchingAcrossMachines ?? this.isSearchingAcrossMachines,
      isUsingDefaultLocation:
          isUsingDefaultLocation ?? this.isUsingDefaultLocation,
      userLocation: userLocation ?? this.userLocation,
      machines: machines ?? this.machines,
      selectedMachine: clearSelectedMachine
          ? null
          : (selectedMachine ?? this.selectedMachine),
      availableMedicines: availableMedicines ?? this.availableMedicines,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      crossMachineResults: crossMachineResults ?? this.crossMachineResults,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoadingMachines,
        isLoadingInventory,
        isSearchingAcrossMachines,
        isUsingDefaultLocation,
        userLocation,
        machines,
        selectedMachine,
        availableMedicines,
        selectedCategory,
        searchQuery,
        crossMachineResults,
        errorMessage,
      ];
}