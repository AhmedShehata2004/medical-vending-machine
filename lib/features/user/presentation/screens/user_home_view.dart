import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../cubit/user_cart_cubit.dart';
import '../cubit/user_orders_cubit.dart';
import '../cubit/user_profile_cubit.dart';
import '../cubit/user_store_cubit.dart';
import '../cubit/user_store_state.dart';
import '../widgets/guest_login_dialog.dart';
import '../widgets/user_floating_navbar.dart';
import '../widgets/user_home_header.dart';
import '../widgets/user_medicine_card.dart';
import 'user_cart_tab.dart';
import 'user_orders_tab.dart';
import 'user_profile_tab.dart';

class UserHomeView extends StatefulWidget {
  final UserEntity? user;
  final bool isGuest;

  const UserHomeView({
    super.key,
    this.user,
    this.isGuest = false,
  });

  @override
  State<UserHomeView> createState() => _UserHomeViewState();
}

class _UserHomeViewState extends State<UserHomeView>
    with WidgetsBindingObserver {
  static const List<String> _categories = [
    'الكل',
    'مسكنات وخافض حرارة',
    'مضادات حيوية ومطهرات',
    'أدوية البرد والإنفلونزا والسعال',
    'أدوية الجهاز الهضمي والقولون',
    'فيتامينات ومكملات غذائية',
    'إسعافات أولية وضمادات',
  ];

  late final UserStoreCubit _storeCubit;
  int _currentIndex = 0;

  bool get _isGuestMode => widget.isGuest || widget.user == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _storeCubit = sl<UserStoreCubit>()..initStore();
    if (!_isGuestMode) {
      sl<UserCartCubit>().bindUser(widget.user!.uid);
    } else {
      sl<UserCartCubit>().unbindUser();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _storeCubit.refreshGps(
        selectNearest: _storeCubit.state.selectedMachine == null,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _storeCubit.close();
    super.dispose();
  }

  Future<void> _handleQuickAdd(
    BuildContext context,
    UserMedicineSlotEntity slot,
    UserMachineEntity machine,
  ) async {
    if (_isGuestMode) {
      await showGuestLoginDialog(context);
      return;
    }

    final cartCubit = context.read<UserCartCubit>();
    if (cartCubit.hasMachineConflict(machine.machineId)) {
      final replace = await showAppBlurredDialog<bool>(
        context: context,
        builder: (dialogCtx) => AppDialogCard(
          icon: Icons.swap_horiz_rounded,
          accentColor: AppTheme.primaryDark,
          title: 'تبديل ماكينة السلة',
          message:
              'سلتك بها منتجات من "${cartCubit.state.activeMachine?.name}". هل تريد تفريغها وبدء طلب جديد من "${machine.name}"؟',
          secondaryActionLabel: 'إلغاء',
          onSecondaryAction: () => Navigator.of(dialogCtx).pop(false),
          primaryActionLabel: 'تفريغ والإضافة',
          onPrimaryAction: () => Navigator.of(dialogCtx).pop(true),
        ),
      );
      if (replace != true || !context.mounted) return;
      cartCubit.addToCart(
        slot: slot,
        machine: machine,
        replaceExistingMachineCart: true,
      );
    } else {
      cartCubit.addToCart(slot: slot, machine: machine);
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة "${slot.name}" إلى السلة'),
        backgroundColor: AppTheme.primaryGreen,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _storeCubit),
        BlocProvider.value(value: sl<UserCartCubit>()),
        BlocProvider(
          create: (_) {
            final cubit = sl<UserOrdersCubit>();
            if (!_isGuestMode) cubit.watchOrders(widget.user!.uid);
            return cubit;
          },
        ),
        if (!_isGuestMode)
          BlocProvider(
            create: (_) => UserProfileCubit(
              repository: sl<UserProfileRepository>(),
              initialUser: widget.user!,
            ),
          ),
      ],
      child: Builder(
        builder: (innerContext) {
          final cartCount = innerContext.select<UserCartCubit, int>(
            (c) => c.state.totalItemsCount,
          );

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: AppTheme.scaffoldBackground,
              extendBody: true,
              body: SafeArea(
                bottom: false,
                child: RefreshIndicator(
                  color: AppTheme.primaryGreen,
                  onRefresh: () async {
                    await _storeCubit.initStore();
                    if (!_isGuestMode && innerContext.mounted) {
                      innerContext
                          .read<UserOrdersCubit>()
                          .watchOrders(widget.user!.uid);
                    }
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
                    child: _buildBody(innerContext),
                  ),
                ),
              ),
              bottomNavigationBar: UserFloatingNavBar(
                currentIndex: _currentIndex,
                cartCount: cartCount,
                onTap: (index) async {
                  if (_isGuestMode && index != 0) {
                    await showGuestLoginDialog(innerContext);
                    return;
                  }
                  setState(() => _currentIndex = index);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_currentIndex) {
      case 1:
        return UserCartTab(
          onExplorePressed: () => setState(() => _currentIndex = 0),
          onCheckoutPressed: () {
            final activeUser = _isGuestMode
                ? null
                : context.read<UserProfileCubit>().currentUser;
            if (activeUser == null) return;
            context.push(AppRoutes.userCheckout, extra: activeUser);
          },
          onSearchNearbyMedicine: (medQuery) {
            context.push(
              AppRoutes.userMachinesMap,
              extra: UserMachinesMapRouteArgs(
                storeCubit: _storeCubit,
                initialMedicineQuery: medQuery,
              ),
            );
          },
        );
      case 2:
        return const UserOrdersTab();
      case 3:
        return const UserProfileTab();
      default:
        return _buildHomeStoreTab(context);
    }
  }

  Widget _buildHomeStoreTab(BuildContext context) {
    final currentUser = _isGuestMode
        ? null
        : context.watch<UserProfileCubit>().currentUser;

    return BlocBuilder<UserStoreCubit, UserStoreState>(
      builder: (context, state) {
        final filtered = state.filteredMedicines;
        final isNearestAuto = !state.isUsingDefaultLocation &&
            state.selectedMachine != null &&
            state.machines.isNotEmpty &&
            state.machines.first.machineId == state.selectedMachine!.machineId;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserHomeHeader(
              userName: currentUser?.fullName ?? 'زائر',
              photoUrl: currentUser?.photoUrl ?? '',
              selectedMachine: state.selectedMachine,
              searchQuery: state.searchQuery,
              onSearchChanged: _storeCubit.setSearchQuery,
              onMachinePickerTap: () {
                context.push(
                  AppRoutes.userMachinesMap,
                  extra: UserMachinesMapRouteArgs(storeCubit: _storeCubit),
                );
              },
              onProfileTap: () async {
                if (_isGuestMode) {
                  await showGuestLoginDialog(context);
                  return;
                }
                setState(() => _currentIndex = 3);
              },
            ),
            if (state.isUsingDefaultLocation) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.65),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_searching_rounded,
                        size: 19,
                        color: Color(0xFFB45309),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'فعّل الموقع (GPS) لتحديد أقرب ماكينة وحساب المسافة تلقائياً',
                        style: TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _storeCubit.enableGpsAndRefresh(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'تفعيل',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (isNearestAuto) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.my_location_rounded,
                          size: 14,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'الأقرب لك ⭐ • ${state.selectedMachine!.formattedDistance}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _storeCubit.clearSelectedMachineToShowMap(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: const Text(
                      'عرض الخريطة',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // If no machine selected yet -> show embedded OSM Map with ALL machines right in Home!
            if (state.isLoadingMachines)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                ),
              )
            else if (state.selectedMachine == null)
              _buildHomeAllMachinesMapSection(state)
            else ...[
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = state.selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => _storeCubit.setCategory(cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryDark
                              : const Color(0xFFF0F4F1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryDark
                                : AppTheme.borderSubtle,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الأدوية المتاحة (${filtered.length})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  if (state.searchQuery.trim().isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        context.push(
                          AppRoutes.userMachinesMap,
                          extra: UserMachinesMapRouteArgs(
                            storeCubit: _storeCubit,
                            initialMedicineQuery: state.searchQuery,
                          ),
                        );
                      },
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('ابحث في كل الماكينات'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.isLoadingInventory)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.primaryGreen),
                  ),
                )
              else if (filtered.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 38,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.medical_services_outlined,
                        size: 48,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'لا توجد أدوية مطابقة في هذه الماكينة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.push(
                            AppRoutes.userMachinesMap,
                            extra: UserMachinesMapRouteArgs(
                              storeCubit: _storeCubit,
                              initialMedicineQuery: state.searchQuery,
                            ),
                          );
                        },
                        icon: const Icon(Icons.map_rounded, size: 18),
                        label: const Text('تصفح باقي الماكينات على الخريطة'),
                      ),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final slot = filtered[index];
                    final machine = state.selectedMachine!;
                    return UserMedicineCard(
                      slot: slot,
                      onTap: () {
                        context.push(
                          AppRoutes.userProductDetail,
                          extra: UserProductDetailRouteArgs(
                            slot: slot,
                            machine: machine,
                            isGuest: _isGuestMode,
                          ),
                        );
                      },
                      onAddTap: () => _handleQuickAdd(context, slot, machine),
                    );
                  },
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHomeAllMachinesMapSection(UserStoreState state) {
    final mapCenter = state.machines.isNotEmpty
        ? state.machines.first.location
        : state.userLocation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'خريطة الماكينات (${state.machines.length} متاحة)',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                context.push(
                  AppRoutes.userMachinesMap,
                  extra: UserMachinesMapRouteArgs(storeCubit: _storeCubit),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                backgroundColor: AppTheme.softBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.open_in_full_rounded, size: 15),
              label: const Text(
                'توسيع',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.primaryGreen.withValues(alpha: 0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryDark.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: SizedBox(
              height: 260,
              width: double.infinity,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: mapCenter,
                  initialZoom: 12.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.medical.vending.machine',
                  ),
                  MarkerLayer(
                    markers: [
                      if (!state.isUsingDefaultLocation)
                        Marker(
                          point: state.userLocation,
                          width: 38,
                          height: 38,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_pin_circle_rounded,
                              color: Colors.blue,
                              size: 32,
                            ),
                          ),
                        ),
                      ...state.machines.map(
                        (m) => Marker(
                          point: m.location,
                          width: 138,
                          height: 68,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            onTap: () => _storeCubit.selectMachine(m),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppTheme.primaryGreen,
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.14),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    m.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryDark,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.location_pin,
                                  size: 32,
                                  color: AppTheme.dangerRed,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (state.machines.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'لا توجد ماكينات نشطة حالياً',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.machines.length,
            separatorBuilder: (_, _) => const SizedBox(height: 11),
            itemBuilder: (context, index) {
              final m = state.machines[index];
              final isNearest = !state.isUsingDefaultLocation && index == 0;
              return GestureDetector(
                onTap: () => _storeCubit.selectMachine(m),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isNearest
                          ? AppTheme.primaryGreen
                          : AppTheme.borderSubtle,
                      width: isNearest ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryDark.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: isNearest
                              ? const Color(0xFFECFDF5)
                              : AppTheme.softBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.local_pharmacy_rounded,
                          color: AppTheme.primaryGreen,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    m.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryDark,
                                    ),
                                  ),
                                ),
                                if (isNearest) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'الأقرب ⭐',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${m.address}${m.formattedDistance.isNotEmpty ? ' • ${m.formattedDistance}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: AppTheme.primaryGreen,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
