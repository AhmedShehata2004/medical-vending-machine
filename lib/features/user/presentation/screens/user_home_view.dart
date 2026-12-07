import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../cubit/user_cart_cubit.dart';
import '../cubit/user_cart_state.dart';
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

class _UserHomeViewState extends State<UserHomeView> {
  static const List<String> _categories = [
    'الكل',
    'مسكنات وخافض حرارة',
    'مضادات حيوية ومطهرات',
    'أدوية البرد والإنفلونزا والسعال',
    'أدوية الجهاز الهضمي والقولون',
    'فيتامينات ومكملات غذائية',
    'إسعافات أولية وضمادات',
  ];

  int _currentIndex = 0;

  bool get _isGuestMode => widget.isGuest || widget.user == null;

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
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تبديل ماكينة السلة'),
            content: Text(
              'سلتك بها منتجات من "${cartCubit.state.activeMachine?.name}". هل تريد تفريغها وبدء طلب جديد من "${machine.name}"؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogCtx).pop(true),
                child: const Text('تفريغ والإضافة'),
              ),
            ],
          ),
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
        BlocProvider(create: (_) => sl<UserStoreCubit>()..initStore()),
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
                  child: _buildBody(innerContext),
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
    final storeCubit = context.read<UserStoreCubit>();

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
                storeCubit: storeCubit,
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
        final storeCubit = context.read<UserStoreCubit>();
        final filtered = state.filteredMedicines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserHomeHeader(
              userName: currentUser?.fullName ?? 'زائر',
              photoUrl: currentUser?.photoUrl ?? '',
              selectedMachine: state.selectedMachine,
              searchQuery: state.searchQuery,
              onSearchChanged: storeCubit.setSearchQuery,
              onMachinePickerTap: () {
                context.push(
                  AppRoutes.userMachinesMap,
                  extra: UserMachinesMapRouteArgs(storeCubit: storeCubit),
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
            const SizedBox(height: 18),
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
                    onTap: () => storeCubit.setCategory(cat),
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
                          color:
                              isSelected ? Colors.white : AppTheme.textPrimary,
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
                          storeCubit: storeCubit,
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
            if (state.isLoadingMachines || state.isLoadingInventory)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                ),
              )
            else if (filtered.isEmpty || state.selectedMachine == null)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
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
                    Text(
                      state.selectedMachine == null
                          ? 'لا توجد ماكينات نشطة متاحة حالياً'
                          : 'لا توجد أدوية مطابقة في هذه الماكينة',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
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
                            storeCubit: storeCubit,
                            initialMedicineQuery: state.searchQuery,
                          ),
                        );
                      },
                      icon: const Icon(Icons.map_rounded, size: 18),
                      label: const Text('تصفح الماكينات على الخريطة'),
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
        );
      },
    );
  }
}