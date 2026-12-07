import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/map_launcher_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../cubit/user_store_cubit.dart';
import '../cubit/user_store_state.dart';

class UserMachinesMapView extends StatefulWidget {
  final UserStoreCubit storeCubit;
  final String? initialMedicineQuery;

  const UserMachinesMapView({
    super.key,
    required this.storeCubit,
    this.initialMedicineQuery,
  });

  @override
  State<UserMachinesMapView> createState() => _UserMachinesMapViewState();
}

class _UserMachinesMapViewState extends State<UserMachinesMapView> {
  final MapController _mapController = MapController();
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialMedicineQuery ?? '');
    if (widget.initialMedicineQuery != null &&
        widget.initialMedicineQuery!.trim().isNotEmpty) {
      widget.storeCubit.searchAcrossMachines(widget.initialMedicineQuery!);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _selectAndReturn(UserMachineEntity machine) {
    widget.storeCubit.selectMachine(machine);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.storeCubit,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppTheme.scaffoldBackground,
          appBar: AppBar(
            title: const Text('خريطة الماكينات والبحث الذكي'),
            actions: [
              IconButton(
                tooltip: 'تحديث موقعي (GPS)',
                icon: const Icon(Icons.my_location_rounded),
                onPressed: () => widget.storeCubit.refreshGps(),
              ),
            ],
          ),
          body: BlocBuilder<UserStoreCubit, UserStoreState>(
            builder: (context, state) {
              final hasSearch = _searchCtrl.text.trim().isNotEmpty;

              return Column(
                children: [
                  if (state.isUsingDefaultLocation)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.gps_off_rounded,
                            size: 18,
                            color: Color(0xFFB45309),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'فعّل GPS لحساب المسافة الدقيقة لأقرب ماكينة',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => widget.storeCubit.refreshGps(),
                            child: const Text('تحديث'),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (q) =>
                          widget.storeCubit.searchAcrossMachines(q),
                      onChanged: (q) {
                        setState(() {});
                        if (q.trim().isEmpty) {
                          widget.storeCubit.searchAcrossMachines('');
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'ابحث عن دواء في كل الماكينات القريبة...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: hasSearch
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  widget.storeCubit.searchAcrossMachines('');
                                  setState(() {});
                                },
                              )
                            : IconButton(
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppTheme.primaryGreen,
                                ),
                                onPressed: () => widget.storeCubit
                                    .searchAcrossMachines(_searchCtrl.text),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 210,
                        width: double.infinity,
                        child: FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: state.selectedMachine?.location ??
                                state.userLocation,
                            initialZoom: 13.5,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.medical.vending.machine',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: state.userLocation,
                                  width: 34,
                                  height: 34,
                                  child: const Icon(
                                    Icons.person_pin_circle_rounded,
                                    color: Colors.blue,
                                    size: 32,
                                  ),
                                ),
                                ...state.machines.map((m) {
                                  final isSelected =
                                      state.selectedMachine?.machineId ==
                                          m.machineId;
                                  return Marker(
                                    point: m.location,
                                    width: 44,
                                    height: 44,
                                    child: GestureDetector(
                                      onTap: () => _selectAndReturn(m),
                                      child: Icon(
                                        Icons.location_pin,
                                        size: isSelected ? 44 : 36,
                                        color: isSelected
                                            ? AppTheme.primaryDark
                                            : AppTheme.dangerRed,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: state.isSearchingAcrossMachines
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryGreen,
                            ),
                          )
                        : hasSearch
                            ? _buildCrossSearchResults(state)
                            : _buildMachinesList(state),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCrossSearchResults(UserStoreState state) {
    if (state.crossMachineResults.isEmpty) {
      return const Center(
        child: Text(
          'لم يتم العثور على هذا الدواء في أي ماكينة نشطة حالياً',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: state.crossMachineResults.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final res = state.crossMachineResults[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Row(
            children: [
              AppMedicineImage(
                imageUrl: res.slot.imageUrl,
                width: 52,
                height: 52,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      res.slot.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    Text(
                      '${res.machine.name} • ${res.machine.formattedDistance}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${res.slot.price.toStringAsFixed(0)} ج.م • متاح ${res.slot.stock} (خانة ${res.slot.slotId})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _selectAndReturn(res.machine),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: const Text('اختيار'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMachinesList(UserStoreState state) {
    if (state.machines.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد ماكينات نشطة حالياً',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: state.machines.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final m = state.machines[index];
        final isSelected = state.selectedMachine?.machineId == m.machineId;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.softBackground : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppTheme.primaryDark : AppTheme.borderSubtle,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_pharmacy_rounded,
                color: AppTheme.primaryDark,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    Text(
                      '${m.address}${m.formattedDistance.isNotEmpty ? ' • ${m.formattedDistance}' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'الاتجاهات على الخريطة',
                icon: const Icon(
                  Icons.directions_outlined,
                  color: AppTheme.primaryGreen,
                ),
                onPressed: () {
                  MapLauncherService.openOsmLocation(
                    latitude: m.location.latitude,
                    longitude: m.location.longitude,
                  );
                },
              ),
              ElevatedButton(
                onPressed: () => _selectAndReturn(m),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: Text(isSelected ? 'مختارة' : 'اختيار'),
              ),
            ],
          ),
        );
      },
    );
  }
}