import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/admin_machine_entity.dart';
import '../../domain/entities/admin_order_entity.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_orders_state.dart';

enum _AnalyticsPeriod { day, month, year }

class AdminOrdersTab extends StatefulWidget {
  final String adminId;
  final List<AdminMachineEntity> machines;

  const AdminOrdersTab({
    super.key,
    required this.adminId,
    required this.machines,
  });

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  static const List<String> _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  _AnalyticsPeriod _period = _AnalyticsPeriod.month;
  DateTime _selectedDate = DateTime.now();

  void _shiftPeriod(int delta) {
    setState(() {
      switch (_period) {
        case _AnalyticsPeriod.day:
          _selectedDate = _selectedDate.add(Duration(days: delta));
          break;
        case _AnalyticsPeriod.month:
          _selectedDate = DateTime(
            _selectedDate.year,
            _selectedDate.month + delta,
            1,
          );
          break;
        case _AnalyticsPeriod.year:
          _selectedDate = DateTime(
            _selectedDate.year + delta,
            _selectedDate.month,
            1,
          );
          break;
      }
    });
  }

  Future<void> _pickExactDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primaryGreen,
            onPrimary: Colors.white,
            onSurface: AppTheme.primaryDark,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  String get _periodTitle {
    switch (_period) {
      case _AnalyticsPeriod.day:
        return '${_selectedDate.day} ${_arabicMonths[_selectedDate.month - 1]} ${_selectedDate.year}';
      case _AnalyticsPeriod.month:
        return '${_arabicMonths[_selectedDate.month - 1]} ${_selectedDate.year}';
      case _AnalyticsPeriod.year:
        return 'سنة ${_selectedDate.year}';
    }
  }

  List<AdminOrderEntity> _filterByPeriod(List<AdminOrderEntity> orders) {
    return orders.where((o) {
      final d = o.createdAt;
      if (d == null) return false;
      switch (_period) {
        case _AnalyticsPeriod.day:
          return d.year == _selectedDate.year &&
              d.month == _selectedDate.month &&
              d.day == _selectedDate.day;
        case _AnalyticsPeriod.month:
          return d.year == _selectedDate.year && d.month == _selectedDate.month;
        case _AnalyticsPeriod.year:
          return d.year == _selectedDate.year;
      }
    }).toList();
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminOrdersCubit, AdminOrdersState>(
      listener: (context, state) {
        if (state is AdminOrdersError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.dangerRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AdminOrdersLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen),
            ),
          );
        }

        final allMachineOrders = _extractOrders(state);
        final selectedMachineId = _extractSelectedMachineId(state);
        final periodOrders = _filterByPeriod(allMachineOrders);

        final totalRevenue = periodOrders.fold<double>(
          0.0,
          (sum, o) => sum + o.finalTotal,
        );
        final totalUnits = periodOrders.fold<int>(
          0,
          (sum, o) => sum + o.totalItemsCount,
        );

        int activeUnitsCount = 0;
        int zeroSalesUnitsCount = 0;
        if (_period == _AnalyticsPeriod.month) {
          final daysCount = _daysInMonth(_selectedDate.year, _selectedDate.month);
          final sellingDays = periodOrders
              .where((o) => o.createdAt != null)
              .map((o) => o.createdAt!.day)
              .toSet();
          activeUnitsCount = sellingDays.length;
          zeroSalesUnitsCount = daysCount - activeUnitsCount;
        } else if (_period == _AnalyticsPeriod.year) {
          final sellingMonths = periodOrders
              .where((o) => o.createdAt != null)
              .map((o) => o.createdAt!.month)
              .toSet();
          activeUnitsCount = sellingMonths.length;
          zeroSalesUnitsCount = 12 - activeUnitsCount;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.machines.isNotEmpty) ...[
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChipPill(
                      label: 'كل الماكينات',
                      isSelected: selectedMachineId == null,
                      onTap: () => context
                          .read<AdminOrdersCubit>()
                          .filterByMachine(
                            adminId: widget.adminId,
                            machineId: null,
                          ),
                    ),
                    ...widget.machines.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChipPill(
                          label: m.name,
                          isSelected: selectedMachineId == m.machineId,
                          onTap: () => context
                              .read<AdminOrdersCubit>()
                              .filterByMachine(
                                adminId: widget.adminId,
                                machineId: m.machineId,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Segmented Period Selector (Day / Month / Year)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF3EF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  _PeriodTabButton(
                    label: 'يومي',
                    isSelected: _period == _AnalyticsPeriod.day,
                    onTap: () =>
                        setState(() => _period = _AnalyticsPeriod.day),
                  ),
                  _PeriodTabButton(
                    label: 'شهري',
                    isSelected: _period == _AnalyticsPeriod.month,
                    onTap: () =>
                        setState(() => _period = _AnalyticsPeriod.month),
                  ),
                  _PeriodTabButton(
                    label: 'سنوي',
                    isSelected: _period == _AnalyticsPeriod.year,
                    onTap: () =>
                        setState(() => _period = _AnalyticsPeriod.year),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Date Navigator Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _shiftPeriod(-1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppTheme.primaryDark,
                    ),
                    tooltip: 'السابق',
                  ),
                  GestureDetector(
                    onTap: () => _pickExactDate(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          _periodTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _shiftPeriod(1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.primaryDark,
                    ),
                    tooltip: 'التالي',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // KPI Summary Cards
            Row(
              children: [
                Expanded(
                  child: _KpiStatCard(
                    title: 'إجمالي المبيعات',
                    value: '${totalRevenue.toStringAsFixed(0)} ج.م',
                    icon: Icons.payments_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KpiStatCard(
                    title: 'عدد الطلبات',
                    value: '${periodOrders.length} طلب',
                    icon: Icons.receipt_long_rounded,
                    color: const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KpiStatCard(
                    title: 'العبوات المباعة',
                    value: '$totalUnits عبوة',
                    icon: Icons.medication_rounded,
                    color: const Color(0xFF7C3AED),
                  ),
                ),
              ],
            ),

            if (_period != _AnalyticsPeriod.day) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MiniStatusBadge(
                      icon: Icons.trending_up_rounded,
                      label: _period == _AnalyticsPeriod.month
                          ? 'أيام بها بيع: $activeUnitsCount يوم'
                          : 'شهور بها بيع: $activeUnitsCount شهر',
                      bgColor: const Color(0xFFECFDF5),
                      fgColor: AppTheme.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStatusBadge(
                      icon: Icons.event_busy_rounded,
                      label: _period == _AnalyticsPeriod.month
                          ? 'أيام بدون بيع: $zeroSalesUnitsCount يوم'
                          : 'شهور بدون بيع: $zeroSalesUnitsCount شهر',
                      bgColor: const Color(0xFFFEF3C7),
                      fgColor: const Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // Main Interactive Bar Chart
            _buildMainChartSection(periodOrders),
            const SizedBox(height: 16),

            // Top Medicines Breakdown Chart
            if (periodOrders.isNotEmpty) ...[
              _buildTopMedicinesChart(periodOrders),
              const SizedBox(height: 16),
            ],

            // Machine Comparison Chart (when viewing all machines)
            if (selectedMachineId == null && periodOrders.isNotEmpty) ...[
              _buildMachineComparisonChart(periodOrders),
              const SizedBox(height: 16),
            ],

            // Orders List Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'سجل الطلبات للفترة (${periodOrders.length})',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                if (periodOrders.isEmpty && _period == _AnalyticsPeriod.day)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'يوم بدون مبيعات',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (periodOrders.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: periodOrders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = periodOrders[index];
                  return _OrderCard(
                    order: order,
                    onTap: () => _showOrderDetails(context, order),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildMainChartSection(List<AdminOrderEntity> periodOrders) {
    final List<_BarData> bars = [];
    String chartTitle;
    String chartSubtitle;

    if (_period == _AnalyticsPeriod.day) {
      chartTitle = 'توزيع مبيعات اليوم حسب الوقت';
      chartSubtitle = 'كل عمود يمثل فترة 4 ساعات خلال اليوم';
      const labels = ['12ص-4ص', '4ص-8ص', '8ص-12م', '12م-4م', '4م-8م', '8م-12ص'];
      final totals = List<double>.filled(6, 0.0);
      final counts = List<int>.filled(6, 0);

      for (final o in periodOrders) {
        final h = o.createdAt?.hour ?? 0;
        final bucket = (h ~/ 4).clamp(0, 5);
        totals[bucket] += o.finalTotal;
        counts[bucket] += 1;
      }
      for (var i = 0; i < 6; i++) {
        bars.add(
          _BarData(
            label: labels[i],
            value: totals[i],
            orderCount: counts[i],
          ),
        );
      }
    } else if (_period == _AnalyticsPeriod.month) {
      chartTitle = 'مبيعات الشهر يوم بيوم';
      chartSubtitle = 'اضغط على أي يوم لمعرفة تفاصيله • النقاط الرمادية = لا يوجد بيع';
      final daysCount = _daysInMonth(_selectedDate.year, _selectedDate.month);
      final totals = List<double>.filled(daysCount, 0.0);
      final counts = List<int>.filled(daysCount, 0);

      for (final o in periodOrders) {
        final day = o.createdAt?.day;
        if (day != null && day >= 1 && day <= daysCount) {
          totals[day - 1] += o.finalTotal;
          counts[day - 1] += 1;
        }
      }
      for (var d = 1; d <= daysCount; d++) {
        bars.add(
          _BarData(
            label: '$d',
            value: totals[d - 1],
            orderCount: counts[d - 1],
            onTap: () {
              setState(() {
                _selectedDate = DateTime(
                  _selectedDate.year,
                  _selectedDate.month,
                  d,
                );
                _period = _AnalyticsPeriod.day;
              });
            },
          ),
        );
      }
    } else {
      chartTitle = 'مبيعات السنة شهر بشهر';
      chartSubtitle = 'اضغط على أي شهر لعرض تفاصيل أيامه';
      final totals = List<double>.filled(12, 0.0);
      final counts = List<int>.filled(12, 0);

      for (final o in periodOrders) {
        final m = o.createdAt?.month;
        if (m != null && m >= 1 && m <= 12) {
          totals[m - 1] += o.finalTotal;
          counts[m - 1] += 1;
        }
      }
      for (var m = 1; m <= 12; m++) {
        bars.add(
          _BarData(
            label: _arabicMonths[m - 1].substring(
              0,
              math.min(3, _arabicMonths[m - 1].length),
            ),
            value: totals[m - 1],
            orderCount: counts[m - 1],
            onTap: () {
              setState(() {
                _selectedDate = DateTime(_selectedDate.year, m, 1);
                _period = _AnalyticsPeriod.month;
              });
            },
          ),
        );
      }
    }

    final maxVal = bars.fold<double>(0.0, (m, b) => math.max(m, b.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDark.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: AppTheme.primaryGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  chartTitle,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            chartSubtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: bars.length,
              separatorBuilder: (_, _) => SizedBox(
                width: _period == _AnalyticsPeriod.month ? 6 : 12,
              ),
              itemBuilder: (context, idx) {
                final b = bars[idx];
                final hasSales = b.value > 0;
                final barHeight = maxVal > 0 && hasSales
                    ? ((b.value / maxVal) * 105).clamp(14.0, 105.0)
                    : 8.0;

                return GestureDetector(
                  onTap: b.onTap,
                  child: Tooltip(
                    message: hasSales
                        ? '${b.label}: ${b.value.toStringAsFixed(0)} ج.م (${b.orderCount} طلب)'
                        : '${b.label}: لا توجد مبيعات (0 ج.م)',
                    child: SizedBox(
                      width: _period == _AnalyticsPeriod.month
                          ? 28
                          : _period == _AnalyticsPeriod.year
                              ? 42
                              : 52,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            hasSales ? b.value.toStringAsFixed(0) : '0',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: hasSales
                                  ? AppTheme.primaryDark
                                  : Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            width: _period == _AnalyticsPeriod.month ? 16 : 24,
                            height: barHeight,
                            decoration: BoxDecoration(
                              gradient: hasSales
                                  ? const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppTheme.primaryGreen,
                                        AppTheme.primaryDark,
                                      ],
                                    )
                                  : null,
                              color: hasSales ? null : const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            b.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                                  hasSales ? FontWeight.w800 : FontWeight.w500,
                              color: hasSales
                                  ? AppTheme.primaryDark
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopMedicinesChart(List<AdminOrderEntity> periodOrders) {
    final qtyByMed = <String, int>{};
    final revByMed = <String, double>{};

    for (final o in periodOrders) {
      for (final item in o.items) {
        qtyByMed[item.name] = (qtyByMed[item.name] ?? 0) + item.quantity;
        revByMed[item.name] = (revByMed[item.name] ?? 0.0) + item.totalPrice;
      }
    }

    final sorted = revByMed.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(5).toList();
    if (top.isEmpty) return const SizedBox.shrink();
    final maxRev = top.first.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.medication_liquid_rounded,
                color: Color(0xFF7C3AED),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'الأدوية الأكثر مبيعاً في الفترة',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...top.map((e) {
            final ratio = maxRev > 0 ? (e.value / maxRev).clamp(0.05, 1.0) : 0.0;
            final units = qtyByMed[e.key] ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          e.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$units عبوة • ${e.value.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMachineComparisonChart(List<AdminOrderEntity> periodOrders) {
    final revByMachine = <String, double>{};
    final countByMachine = <String, int>{};

    for (final o in periodOrders) {
      final label = o.machineName.isNotEmpty ? o.machineName : o.machineId;
      revByMachine[label] = (revByMachine[label] ?? 0.0) + o.finalTotal;
      countByMachine[label] = (countByMachine[label] ?? 0) + 1;
    }

    final sorted = revByMachine.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (sorted.isEmpty) return const SizedBox.shrink();
    final maxRev = sorted.first.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.storefront_rounded,
                color: Color(0xFF0284C7),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'أداء الماكينات في هذه الفترة',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...sorted.map((e) {
            final ratio = maxRev > 0 ? (e.value / maxRev).clamp(0.05, 1.0) : 0.0;
            final ordersCount = countByMachine[e.key] ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          e.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$ordersCount طلب • ${e.value.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF0284C7),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  List<AdminOrderEntity> _extractOrders(AdminOrdersState state) {
    if (state is AdminOrdersLoaded) return state.orders;
    if (state is AdminOrderDetailLoading) return state.orders;
    if (state is AdminOrderDetailLoaded) return state.orders;
    if (state is AdminOrdersError) return state.orders;
    return const [];
  }

  String? _extractSelectedMachineId(AdminOrdersState state) {
    if (state is AdminOrdersLoaded) return state.selectedMachineId;
    if (state is AdminOrderDetailLoading) return state.selectedMachineId;
    if (state is AdminOrderDetailLoaded) return state.selectedMachineId;
    return null;
  }

  void _showOrderDetails(BuildContext context, AdminOrderEntity order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.scaffoldBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'تفاصيل الطلب #${order.orderId}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'العميل: ${order.userName.isNotEmpty ? order.userName : order.userId}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                'الماكينة: ${order.machineName.isNotEmpty ? order.machineName : order.machineId}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Divider(height: 22),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.name} (خانة ${item.slotId}) × ${item.quantity}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${item.totalPrice.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الدفع: ${order.paymentMethod} (${order.cardNumberMasked})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    '${order.finalTotal.toStringAsFixed(0)} ج.م',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_rounded,
            size: 46,
            color: Color(0xFFD97706),
          ),
          const SizedBox(height: 10),
          Text(
            'لا توجد مبيعات في $_periodTitle (0 ج.م)',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'جرّب اختيار يوم أو شهر آخر من الأعلى لمراجعة المبيعات.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _BarData {
  final String label;
  final double value;
  final int orderCount;
  final VoidCallback? onTap;

  const _BarData({
    required this.label,
    required this.value,
    required this.orderCount,
    this.onTap,
  });
}

class _PeriodTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryDark : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : AppTheme.primaryDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatusBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;

  const _MiniStatusBadge({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: fgColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final AdminOrderEntity order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateText = order.createdAt != null
        ? '${order.createdAt!.year}/${order.createdAt!.month}/${order.createdAt!.day} - ${order.createdAt!.hour}:${order.createdAt!.minute.toString().padLeft(2, '0')}'
        : '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFEDF3EF)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.machineName.isNotEmpty
                        ? order.machineName
                        : order.machineId,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'تم الصرف',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'العميل: ${order.userName.isNotEmpty ? order.userName : order.userEmail}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.totalItemsCount} أصناف • $dateText',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  '${order.finalTotal.toStringAsFixed(0)} ج.م',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDark : const Color(0xFFF0F4F1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryDark : AppTheme.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}
