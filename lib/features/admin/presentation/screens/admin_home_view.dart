import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/features/admin/presentation/widgets/admin_catalog_tab.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/screens/login_screen.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/admin_machine_entity.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../cubit/admin_machines_cubit.dart';
import '../cubit/admin_machines_state.dart';
import '../cubit/admin_medicine_catalog_cubit.dart';
import '../cubit/admin_medicine_catalog_state.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_orders_state.dart';
import '../widgets/admin_floating_navbar.dart';
import '../widgets/admin_header_bar.dart';
import 'admin_machines_tab.dart';
import 'admin_matrix_view.dart';
import 'admin_orders_tab.dart';

class AdminHomeView extends StatefulWidget {
  final UserEntity admin;

  const AdminHomeView({super.key, required this.admin});

  @override
  State<AdminHomeView> createState() => _AdminHomeViewState();
}

class _AdminHomeViewState extends State<AdminHomeView> {
  int _currentIndex = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final adminId = widget.admin.uid;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AdminMachinesCubit>()..watchMachines(adminId),
        ),
        BlocProvider(
          create: (_) => sl<AdminMedicineCatalogCubit>()..loadCatalog(),
        ),
        BlocProvider(
          create: (_) => sl<AdminOrdersCubit>()..loadOrders(adminId: adminId),
        ),
      ],
      child: Builder(
        builder: (innerContext) {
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
                    await Future.wait([
                      innerContext
                          .read<AdminMachinesCubit>()
                          .loadMachines(adminId),
                      innerContext
                          .read<AdminMedicineCatalogCubit>()
                          .loadCatalog(),
                      innerContext
                          .read<AdminOrdersCubit>()
                          .loadOrders(adminId: adminId),
                    ]);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(innerContext),
                        const SizedBox(height: 20),
                        _buildCurrentTab(innerContext, adminId),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: AdminFloatingNavBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                    _searchQuery = '';
                  });
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final machinesState = context.watch<AdminMachinesCubit>().state;
    final ordersState = context.watch<AdminOrdersCubit>().state;

    final machines = _extractMachines(machinesState);
    final activeCount = machines.where((m) => m.isActive).length;

    int ordersCount = 0;
    double revenue = 0;
    if (ordersState is AdminOrdersLoaded) {
      ordersCount = ordersState.orders.length;
      revenue = ordersState.totalRevenue;
    } else if (ordersState is AdminOrderDetailLoaded) {
      ordersCount = ordersState.orders.length;
      revenue = ordersState.orders.fold(0.0, (s, o) => s + o.finalTotal);
    }

    final showSearch = _currentIndex == 0 || _currentIndex == 1;
    final hint = _currentIndex == 0
        ? 'ابحث باسم الماكينة أو العنوان...'
        : 'ابحث باسم الدواء أو المادة الفعالة...';

    return AdminHeaderBar(
      adminName: widget.admin.fullName,
      photoUrl: widget.admin.photoUrl,
      activeMachinesCount: activeCount,
      totalOrdersCount: ordersCount,
      totalRevenue: revenue,
      searchHint: hint,
      searchQuery: _searchQuery,
      onSearchChanged:
          showSearch ? (q) => setState(() => _searchQuery = q) : null,
      onProfileTap: () => setState(() => _currentIndex = 3),
    );
  }

  Widget _buildCurrentTab(BuildContext context, String adminId) {
    final machines = _extractMachines(context.watch<AdminMachinesCubit>().state);
    final catalog =
        _extractCatalog(context.watch<AdminMedicineCatalogCubit>().state);

    switch (_currentIndex) {
      case 0:
        return AdminMachinesTab(
          adminId: adminId,
          searchQuery: _searchQuery,
          onOpenMatrix: (machine) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminMatrixView(
                  machine: machine,
                  adminId: adminId,
                  catalog: catalog,
                ),
              ),
            );
          },
        );
      case 1:
        return AdminCatalogTab(
          currentAdminId: adminId,
          searchQuery: _searchQuery,
        );
      case 2:
        return AdminOrdersTab(adminId: adminId, machines: machines);
      default:
        return _buildAdminProfileTab(context);
    }
  }

  Widget _buildAdminProfileTab(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'بيانات حساب الأدمن',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 14),
          _ProfileRow(label: 'الاسم', value: widget.admin.fullName),
          _ProfileRow(label: 'البريد الإلكتروني', value: widget.admin.email),
          _ProfileRow(label: 'معرف الأدمن (UID)', value: widget.admin.uid),
          _ProfileRow(label: 'الصلاحية', value: 'أدمن (${widget.admin.role})'),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<AuthCubit>().logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded, color: AppTheme.dangerRed),
              label: const Text(
                'تسجيل الخروج',
                style: TextStyle(
                  color: AppTheme.dangerRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.dangerRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<AdminMachineEntity> _extractMachines(AdminMachinesState state) {
    if (state is AdminMachinesLoaded) return state.machines;
    if (state is AdminMachineActionLoading) return state.machines;
    if (state is AdminMachineActionSuccess) return state.machines;
    if (state is AdminMachinesError) return state.machines;
    return const [];
  }

  List<AdminMedicineEntity> _extractCatalog(AdminMedicineCatalogState state) {
    if (state is AdminCatalogLoaded) return state.medicines;
    if (state is AdminMedicineImageUploading) return state.medicines;
    if (state is AdminMedicineImageUploaded) return state.medicines;
    if (state is AdminCatalogActionLoading) return state.medicines;
    if (state is AdminCatalogActionSuccess) return state.medicines;
    if (state is AdminCatalogError) return state.medicines;
    return const [];
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.left,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}