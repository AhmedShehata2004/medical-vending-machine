import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/user_order_entity.dart';
import '../cubit/user_cart_cubit.dart';
import '../cubit/user_cart_state.dart';

class UserCheckoutView extends StatefulWidget {
  final UserEntity user;

  const UserCheckoutView({super.key, required this.user});

  @override
  State<UserCheckoutView> createState() => _UserCheckoutViewState();
}

class _UserCheckoutViewState extends State<UserCheckoutView> {
  // 0: Scan QR, 1: Payment, 2: Summary
  int _currentStep = 0;
  bool _qrVerified = false;
  bool _isScanningQr = false;
  bool _torchOn = false;
  bool _saveCardInfo = true;
  bool _showFailureScreen = false;
  String _selectedMethod = 'Visa';

  late final TextEditingController _holderCtrl;
  late final TextEditingController _cardNumCtrl;
  late final TextEditingController _cvvCtrl;
  late final TextEditingController _expiryCtrl;

  @override
  void initState() {
    super.initState();
    _holderCtrl = TextEditingController(
      text: widget.user.cardHolder.isNotEmpty
          ? widget.user.cardHolder
          : widget.user.fullName,
    );
    _cardNumCtrl = TextEditingController(
      text: widget.user.cardNumber.isNotEmpty
          ? widget.user.cardNumber
          : '4532 8810 2290 6522',
    );
    _cvvCtrl = TextEditingController(text: '428');
    _expiryCtrl = TextEditingController(
      text: widget.user.cardExpiry.isNotEmpty ? widget.user.cardExpiry : '12/28',
    );
  }

  @override
  void dispose() {
    _holderCtrl.dispose();
    _cardNumCtrl.dispose();
    _cvvCtrl.dispose();
    _expiryCtrl.dispose();
    super.dispose();
  }

  String get _maskedCardNumber {
    final raw = _cardNumCtrl.text.trim();
    if (raw.isEmpty) return '**** **** **** 6522';
    if (raw.contains('*')) return raw;
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) {
      return '**** **** **** ${digits.substring(digits.length - 4)}';
    }
    return raw;
  }

  Future<void> _simulateQrScan() async {
    setState(() => _isScanningQr = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _isScanningQr = false;
      _qrVerified = true;
      _currentStep = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartCubit = sl<UserCartCubit>();

    return BlocProvider.value(
      value: cartCubit,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            title: Text(
              _stepAppBarTitle,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
              ),
            ),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: AppTheme.primaryDark,
              ),
              onPressed: () {
                if (_showFailureScreen) {
                  setState(() => _showFailureScreen = false);
                  cartCubit.clearError();
                  return;
                }
                if (_currentStep > 0 && cartCubit.state.completedOrder == null) {
                  setState(() => _currentStep--);
                } else {
                  if (cartCubit.state.completedOrder != null) {
                    cartCubit.clearCompletedOrder();
                  }
                  context.pop();
                }
              },
            ),
          ),
          body: BlocConsumer<UserCartCubit, UserCartState>(
            listener: (context, state) {
              if (state.errorMessage != null && state.completedOrder == null) {
                setState(() => _showFailureScreen = true);
              }
            },
            builder: (context, state) {
              if (state.completedOrder != null) {
                return _buildSuccessScreen(context, state.completedOrder!);
              }

              if (_showFailureScreen && state.errorMessage != null) {
                return _buildFailureScreen(
                  context,
                  errorMessage: state.errorMessage!,
                  onRetry: () {
                    setState(() => _showFailureScreen = false);
                    cartCubit.clearError();
                  },
                );
              }

              if (state.isEmpty || state.activeMachine == null) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'السلة فارغة حالياً',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => context.pop(),
                        style: ElevatedButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('العودة'),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CheckoutStepper(
                      currentStep: _currentStep,
                      allCompleted: false,
                    ),
                    const SizedBox(height: 22),
                    if (_currentStep == 0)
                      _buildScanQrStep(state)
                    else if (_currentStep == 1)
                      _buildPaymentStep()
                    else
                      _buildReviewStep(context, state, cartCubit),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String get _stepAppBarTitle {
    if (_showFailureScreen) return 'حالة الطلب';
    switch (_currentStep) {
      case 0:
        return 'مسح كود الماكينة';
      case 1:
        return 'بيانات الدفع';
      default:
        return 'مراجعة وتأكيد الطلب';
    }
  }

  Widget _buildScanQrStep(UserCartState state) {
    final machine = state.activeMachine!;
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 330,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1F2937), Color(0xFF111827)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 18,
                left: 16,
                right: 16,
                child: Column(
                  children: [
                    const Text(
                      'امسح كود QR الموجود على الماكينة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${machine.name} • ${machine.machineId}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 175,
                height: 175,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _qrVerified
                        ? AppTheme.primaryGreen
                        : const Color(0xFF38BDF8),
                    width: 3,
                  ),
                ),
                child: _isScanningQr
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryGreen,
                        ),
                      )
                    : Icon(
                        _qrVerified
                            ? Icons.verified_rounded
                            : Icons.qr_code_2_rounded,
                        size: 125,
                        color: _qrVerified
                            ? AppTheme.primaryGreen
                            : AppTheme.primaryDark,
                      ),
              ),
              Positioned(
                bottom: 18,
                child: GestureDetector(
                  onTap: () => setState(() => _torchOn = !_torchOn),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _torchOn ? AppTheme.primaryGreen : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _torchOn
                          ? Icons.flashlight_on_rounded
                          : Icons.flashlight_off_rounded,
                      color: _torchOn ? Colors.white : AppTheme.primaryDark,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF6FAF7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppTheme.primaryGreen,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  machine.address,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isScanningQr ? null : _simulateQrScan,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              _isScanningQr
                  ? 'جاري التحقق من كود الماكينة...'
                  : 'تأكيد المسح والمتابعة',
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentStep() {
    const methods = [
      ('Visa', Icons.credit_card_rounded, Color(0xFF1D4ED8)),
      ('Mastercard', Icons.credit_score_rounded, Color(0xFFEA580C)),
      ('PayPal', Icons.account_balance_wallet_rounded, Color(0xFF0284C7)),
      ('Apple Pay', Icons.phone_iphone_rounded, Color(0xFF111827)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر طريقة الدفع المفضلة:',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: methods.map((m) {
            final isSelected = _selectedMethod == m.$1;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedMethod = m.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryGreen.withValues(alpha: 0.08)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : AppTheme.borderSubtle,
                      width: isSelected ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(m.$2, color: m.$3, size: 22),
                      const SizedBox(height: 4),
                      Text(
                        m.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        _SoftInputField(
          controller: _holderCtrl,
          hint: 'اسم حامل البطاقة',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 12),
        _SoftInputField(
          controller: _cardNumCtrl,
          hint: 'رقم البطاقة',
          icon: Icons.credit_card_rounded,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SoftInputField(
                controller: _cvvCtrl,
                hint: 'CVV',
                icon: Icons.lock_outline_rounded,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SoftInputField(
                controller: _expiryCtrl,
                hint: 'تاريخ الانتهاء (MM/YY)',
                icon: Icons.calendar_today_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Checkbox(
              value: _saveCardInfo,
              activeColor: AppTheme.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (v) => setState(() => _saveCardInfo = v ?? true),
            ),
            const Text(
              'حفظ بيانات البطاقة للطلبات القادمة',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => setState(() => _currentStep = 2),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'تأكيد والمتابعة',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewStep(
    BuildContext context,
    UserCartState state,
    UserCartCubit cartCubit,
  ) {
    final machine = state.activeMachine!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملخص الطلب',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            children: [
              ...state.items.map(
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${i.name} (خانة ${i.slotId}) × ${i.quantity}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                      Text(
                        '${i.totalPrice.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'المجموع الفرعي',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    '${state.finalTotal.toStringAsFixed(0)} ج.م',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الخصم',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    '0 ج.م',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'الإجمالي النهائي',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  Text(
                    '${state.finalTotal.toStringAsFixed(0)} ج.م',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'يرجى تأكيد تفاصيل طلبك',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'طريقة الدفع',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _currentStep = 1),
                    child: const Row(
                      children: [
                        Text(
                          'تعديل',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: AppTheme.primaryGreen,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _selectedMethod.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _maskedCardNumber,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'موقع ماكينة الصرف',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${machine.name} • ${machine.address}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: state.isProcessingCheckout
                ? null
                : () {
                    cartCubit.processCheckout(
                      user: widget.user,
                      paymentMethod: '$_selectedMethod (Mock)',
                      cardNumberMasked: _maskedCardNumber,
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: state.isProcessingCheckout
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    'تأكيد الطلب والدفع (${state.finalTotal.toStringAsFixed(0)} ج.م)',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessScreen(BuildContext context, UserOrderEntity order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
      child: Column(
        children: [
          const _CheckoutStepper(currentStep: 3, allCompleted: true),
          const SizedBox(height: 26),
          Image.asset(
            'assets/images/success_pay.png',
            height: 210,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 18),
          const Text(
            'تم الدفع بنجاح! 🎉',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'طلبك متاح الآن للاستلام من ماكينة الصرف الذكية أمامك.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FAF7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              children: [
                Text(
                  'رقم الطلب: ${order.orderId}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const Divider(height: 20),
                ...order.items.map(
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${i.name} (خانة ${i.slotId}) × ${i.quantity}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          '${i.totalPrice.toStringAsFixed(0)} ج.م',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الإجمالي المدفوع',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${order.finalTotal.toStringAsFixed(0)} ج.م',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                sl<UserCartCubit>().clearCompletedOrder();
                context.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'العودة للرئيسية',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFailureScreen(
    BuildContext context, {
    required String errorMessage,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/images/failed_pay.jfif',
                height: 195,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'عذراً! فشلت عملية الطلب',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'حاول مرة أخرى',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                sl<UserCartCubit>().clearError();
                context.pop();
              },
              child: const Text(
                'العودة للرئيسية',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutStepper extends StatelessWidget {
  final int currentStep;
  final bool allCompleted;

  const _CheckoutStepper({
    required this.currentStep,
    required this.allCompleted,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['مسح QR', 'الدفع', 'الملخص', 'الاستلام'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(labels.length, (idx) {
        final isCompleted = allCompleted || idx < currentStep;
        final isCurrent = !allCompleted && idx == currentStep;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.primaryGreen
                    : isCurrent
                        ? AppTheme.primaryDark
                        : const Color(0xFFE2E8F0),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      )
                    : Text(
                        '${idx + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isCurrent
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              labels[idx],
              style: TextStyle(
                fontSize: 11.5,
                fontWeight:
                    (isCompleted || isCurrent) ? FontWeight.w800 : FontWeight.w500,
                color: (isCompleted || isCurrent)
                    ? AppTheme.primaryDark
                    : AppTheme.textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SoftInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;

  const _SoftInputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8F7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
          prefixIcon: Icon(icon, size: 19, color: AppTheme.primaryGreen),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
