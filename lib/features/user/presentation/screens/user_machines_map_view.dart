import 'dart:async';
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
  Timer? _debounce;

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
    _debounce?.cancel();
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      widget.storeCubit.searchAcrossMachines('');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      widget.storeCubit.searchAcrossMachines(trimmed);
    });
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
                onPressed: () async {
                  await widget.storeCubit.enableGpsAndRefresh();
                  if (!mounted) return;
                  _mapController.move(widget.storeCubit.state.userLocation, 14);
                },
              ),
            ],
          ),
          body: BlocBuilder<UserStoreCubit, UserStoreState>(
            builder: (context, state) {
              final query = _searchCtrl.text.trim();
              final hasSearch = query.isNotEmpty;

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
                            onPressed: () =>
                                widget.storeCubit.enableGpsAndRefresh(),
                            child: const Text('تفعيل'),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onChanged: _onSearchChanged,
                      onSubmitted: (q) =>
                          widget.storeCubit.searchAcrossMachines(q),
                      decoration: InputDecoration(
                        hintText: 'ابحث باسم دواء أو ماكينة في الخريطة...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: hasSearch
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _onSearchChanged('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 220,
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
                                  width: 36,
                                  height: 36,
                                  child: const Icon(
                                    Icons.person_pin_circle_rounded,
                                    color: Colors.blue,
                                    size: 34,
                                  ),
                                ),
                                ...state.machines.map((m) {
                                  final isSelected =
                                      state.selectedMachine?.machineId ==
                                          m.machineId;
                                  return Marker(
                                    point: m.location,
                                    width: 130,
                                    height: 66,
                                    alignment: Alignment.topCenter,
                                    child: GestureDetector(
                                      onTap: () => _selectAndReturn(m),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? AppTheme.primaryDark
                                                  : Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: isSelected
                                                    ? AppTheme.primaryDark
                                                    : AppTheme.primaryGreen,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.15),
                                                  blurRadius: 4,
                                                ),
                                              ],
                                            ),
                                            child: Text(
                                              m.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppTheme.primaryDark,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.location_pin,
                                            size: isSelected ? 36 : 30,
                                            color: isSelected
                                                ? AppTheme.primaryDark
                                                : AppTheme.dangerRed,
                                          ),
                                        ],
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
                            ? _buildCombinedSearchResults(state, query)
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

  Widget _buildCombinedSearchResults(UserStoreState state, String query) {
    final lower = query.toLowerCase();
    final matchingMachines = state.machines
        .where(
          (m) =>
              m.name.toLowerCase().contains(lower) ||
              m.address.toLowerCase().contains(lower),
        )
        .toList();
    final medResults = state.crossMachineResults;

    if (matchingMachines.isEmpty && medResults.isEmpty) {
      return const Center(
        child: Text(
          'لم يتم العثور على ماكينات أو أدوية مطابقة',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        if (medResults.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'أدوية متوفرة في الماكينات:',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
          ...medResults.map(
            (res) => Container(
              margin: const EdgeInsets.only(bottom: 10),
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
                          '${res.machine.name}${res.machine.formattedDistance.isNotEmpty ? ' • ${res.machine.formattedDistance}' : ''}',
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
            ),
          ),
        ],
        if (matchingMachines.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 8),
            child: Text(
              'ماكينات مطابقة:',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
          ...matchingMachines.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildMachineTile(
                m,
                state.selectedMachine?.machineId == m.machineId,
              ),
            ),
          ),
        ],
      ],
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
        return _buildMachineTile(m, isSelected);
      },
    );
  }

  Widget _buildMachineTile(UserMachineEntity m, bool isSelected) {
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(isSelected ? 'مختارة' : 'اختيار'),
          ),
        ],
      ),
    );
  }
}
