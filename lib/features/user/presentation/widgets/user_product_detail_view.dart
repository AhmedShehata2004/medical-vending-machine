import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_medicine_image.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../cubit/user_cart_cubit.dart';
import '../widgets/guest_login_dialog.dart';

class UserProductDetailView extends StatefulWidget {
  final UserMedicineSlotEntity slot;
  final UserMachineEntity machine;
  final bool isGuest;

  const UserProductDetailView({
    super.key,
    required this.slot,
    required this.machine,
    required this.isGuest,
  });

  @override
  State<UserProductDetailView> createState() => _UserProductDetailViewState();
}

class _UserProductDetailViewState extends State<UserProductDetailView> {
  int _quantity = 1;

  Future<void> _onAddToCart() async {
    if (widget.isGuest) {
      await showGuestLoginDialog(context);
      return;
    }

    final cartCubit = sl<UserCartCubit>();
    if (cartCubit.hasMachineConflict(widget.machine.machineId)) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تبديل ماكينة السلة'),
            content: Text(
              'سلتك بها منتجات من "${cartCubit.state.activeMachine?.name}". هل تريد تفريغها وبدء طلب جديد من "${widget.machine.name}"؟',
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
      if (replace != true || !mounted) return;
      cartCubit.addToCart(
        slot: widget.slot,
        machine: widget.machine,
        quantity: _quantity,
        replaceExistingMachineCart: true,
      );
    } else {
      cartCubit.addToCart(
        slot: widget.slot,
        machine: widget.machine,
        quantity: _quantity,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة "${widget.slot.name}" إلى السلة'),
        backgroundColor: AppTheme.primaryGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.slot.price * _quantity;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTheme.scaffoldBackground,
        appBar: AppBar(title: const Text('تفاصيل الدواء')),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 230,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFFFFF), Color(0xFFE7EFEA)],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: Center(
                          child: Hero(
                            tag:
                                'user_med_${widget.slot.machineId}_${widget.slot.slotId}',
                            child: AppMedicineImage(
                              imageUrl: widget.slot.imageUrl,
                              height: 170,
                              fit: BoxFit.contain,
                              iconSize: 70,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _InfoChip(label: widget.slot.category),
                          _InfoChip(label: 'خانة ${widget.slot.slotId}'),
                          _InfoChip(label: 'متاح: ${widget.slot.stock}'),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.slot.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      if (widget.slot.activeIngredient.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'المادة الفعالة: ${widget.slot.activeIngredient}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppTheme.primaryGreen,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.machine.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryDark,
                                    ),
                                  ),
                                  Text(
                                    widget.machine.address,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الكمية المطلوبة',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          Row(
                            children: [
                              _QtyBtn(
                                icon: Icons.remove,
                                onTap: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  '$_quantity',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              _QtyBtn(
                                icon: Icons.add,
                                onTap: _quantity < widget.slot.stock
                                    ? () => setState(() => _quantity++)
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _onAddToCart,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إضافة إلى السلة'),
                        Text('${total.toStringAsFixed(0)} ج.م'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.softBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryDark,
        ),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _QtyBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: onTap != null ? AppTheme.primaryDark : Colors.grey.shade300,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}