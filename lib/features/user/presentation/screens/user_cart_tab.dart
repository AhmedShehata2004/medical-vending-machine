import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../cubit/user_cart_cubit.dart';
import '../cubit/user_cart_state.dart';

class UserCartTab extends StatelessWidget {
  final VoidCallback onExplorePressed;
  final VoidCallback onCheckoutPressed;
  final ValueChanged<String> onSearchNearbyMedicine;

  const UserCartTab({
    super.key,
    required this.onExplorePressed,
    required this.onCheckoutPressed,
    required this.onSearchNearbyMedicine,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCartCubit, UserCartState>(
      builder: (context, state) {
        if (state.isEmpty) {
          return _buildEmptyCart(context, state);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'سلة الأدوية (${state.totalItemsCount})',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.read<UserCartCubit>().clearCart(),
                  icon: const Icon(
                    Icons.delete_sweep_rounded,
                    size: 18,
                    color: AppTheme.dangerRed,
                  ),
                  label: const Text(
                    'تفريغ السلة',
                    style: TextStyle(
                      color: AppTheme.dangerRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (state.activeMachine != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.softBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppTheme.primaryDark,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'الاستلام من: ${state.activeMachine!.name}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (state.errorMessage != null) ...[
              const SizedBox(height: 10),
              _buildAlertBox(
                message: state.errorMessage!,
                nearbyQuery: state.outOfStockMedicineQuery,
              ),
            ],
            const SizedBox(height: 14),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = state.items[index];
                return Container(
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
                  child: Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: AppMedicineImage(
                          imageUrl: item.imageUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            Text(
                              'خانة ${item.slotId} • المتاح ${item.maxAvailableStock}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.totalPrice.toStringAsFixed(0)} ج.م',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              _SmallCircleBtn(
                                icon: Icons.remove,
                                onTap: () => context
                                    .read<UserCartCubit>()
                                    .updateQuantity(
                                      item.slotId,
                                      item.quantity - 1,
                                    ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              _SmallCircleBtn(
                                icon: Icons.add,
                                onTap: () {
                                  if (item.quantity < item.maxAvailableStock) {
                                    context
                                        .read<UserCartCubit>()
                                        .updateQuantity(
                                          item.slotId,
                                          item.quantity + 1,
                                        );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'الحد الأقصى المتاح في الخانة هو ${item.maxAvailableStock}',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => context
                                .read<UserCartCubit>()
                                .removeItem(item.slotId),
                            child: const Text(
                              'حذف',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.dangerRed,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الإجمالي النهائي',
                        style: TextStyle(
                          fontSize: 14.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        '${state.finalTotal.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: onCheckoutPressed,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('إتمام الطلب والدفع'),
                          Text('${state.finalTotal.toStringAsFixed(0)} ج.م'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAlertBox({required String message, String? nearbyQuery}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF92400E),
            ),
          ),
          if (nearbyQuery != null && nearbyQuery.isNotEmpty) ...[
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => onSearchNearbyMedicine(nearbyQuery),
              icon: const Icon(Icons.search_rounded, size: 16),
              label: Text('ابحث عن "$nearbyQuery" في ماكينة قريبة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context, UserCartState state) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final minHeight = (screenHeight - 210).clamp(380.0, 760.0);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6FBF8), Color(0xFFD9F0E3)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: AppTheme.primaryGreen.withValues(alpha: 0.16),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (state.errorMessage != null) ...[
              _buildAlertBox(
                message: state.errorMessage!,
                nearbyQuery: state.outOfStockMedicineQuery,
              ),
              const SizedBox(height: 24),
            ],
            Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                size: 58,
                color: Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'سلة التسوق فارغة',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'تصفح الأقسام والأدوية المتاحة في ماكينة الصرف الذكية وأضف ما تحتاجه الآن.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: onExplorePressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 34),
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'تصفح الأقسام والأدوية',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SmallCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppTheme.primaryDark,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: Colors.white),
      ),
    );
  }
}