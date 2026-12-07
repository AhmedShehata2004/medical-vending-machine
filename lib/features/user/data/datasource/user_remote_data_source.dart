import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../../domain/entities/user_order_entity.dart';
import '../../domain/repositories/user_checkout_repository.dart';
import '../models/user_machine_model.dart';
import '../models/user_medicine_slot_model.dart';
import '../models/user_order_model.dart';

abstract class UserRemoteDataSource {
  Stream<List<UserMachineModel>> watchActiveMachines();

  Stream<List<UserMedicineSlotModel>> watchMachineAvailableMedicines(
    String machineId,
  );

  Future<List<CrossMachineSearchResultEntity>> searchMedicineAcrossMachines({
    required String query,
    required List<UserMachineEntity> machines,
  });

  Future<UserOrderModel> processAtomicCheckout({
    required String idempotencyOrderId,
    required UserEntity user,
    required UserMachineEntity machine,
    required List<CartItemEntity> items,
    required String paymentMethod,
    required String cardNumberMasked,
  });

  Stream<List<UserOrderModel>> watchUserOrders(String userId);

  Future<SavedUserCart> fetchUserCart(String userId);

  Future<void> saveUserCart({
    required String userId,
    required UserMachineEntity? machine,
    required List<CartItemEntity> items,
  });

  Future<UserEntity> updateUserProfile(UserEntity updatedUser);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirebaseFirestore firestore;

  UserRemoteDataSourceImpl({required this.firestore});

  CollectionReference<Map<String, dynamic>> get _machinesRef =>
      firestore.collection('machines');

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      firestore.collection('orders');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      firestore.collection('users');

  @override
  Stream<List<UserMachineModel>> watchActiveMachines() {
    return _machinesRef
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snap) => snap.docs.map(UserMachineModel.fromFirestore).toList());
  }

  @override
  Stream<List<UserMedicineSlotModel>> watchMachineAvailableMedicines(
    String machineId,
  ) {
    return _machinesRef
        .doc(machineId)
        .collection('inventory')
        .where('stock', isGreaterThan: 0)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => UserMedicineSlotModel.fromFirestore(doc, machineId))
              .toList(),
        );
  }

  @override
  Future<List<CrossMachineSearchResultEntity>> searchMedicineAcrossMachines({
    required String query,
    required List<UserMachineEntity> machines,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final results = <CrossMachineSearchResultEntity>[];

    for (final machine in machines.where((m) => m.isActive)) {
      final invSnap = await _machinesRef
          .doc(machine.machineId)
          .collection('inventory')
          .where('stock', isGreaterThan: 0)
          .get();

      for (final doc in invSnap.docs) {
        final slot =
            UserMedicineSlotModel.fromFirestore(doc, machine.machineId);
        final matches = slot.name.toLowerCase().contains(normalized) ||
            slot.activeIngredient.toLowerCase().contains(normalized) ||
            slot.category.toLowerCase().contains(normalized);

        if (matches) {
          results.add(
            CrossMachineSearchResultEntity(slot: slot, machine: machine),
          );
        }
      }
    }

    results.sort(
      (a, b) => a.machine.distanceInMeters.compareTo(b.machine.distanceInMeters),
    );
    return results;
  }

  @override
  Future<UserOrderModel> processAtomicCheckout({
    required String idempotencyOrderId,
    required UserEntity user,
    required UserMachineEntity machine,
    required List<CartItemEntity> items,
    required String paymentMethod,
    required String cardNumberMasked,
  }) async {
    if (items.isEmpty) {
      throw const ValidationException(message: 'سلة المشتريات فارغة');
    }

    final orderRef = _ordersRef.doc(idempotencyOrderId);
    final machineRef = _machinesRef.doc(machine.machineId);

    final qtyBySlot = <String, int>{};
    final cartItemBySlot = <String, CartItemEntity>{};
    for (final item in items) {
      qtyBySlot[item.slotId] = (qtyBySlot[item.slotId] ?? 0) + item.quantity;
      cartItemBySlot[item.slotId] = item;
    }

    return firestore.runTransaction<UserOrderModel>((transaction) async {
      // 1. Idempotency check: if already created on a previous timed-out retry, return it
      final existingOrderSnap = await transaction.get(orderRef);
      if (existingOrderSnap.exists) {
        return UserOrderModel.fromFirestore(existingOrderSnap);
      }

      // 2. Read machine document first (All reads BEFORE any writes)
      final machineSnap = await transaction.get(machineRef);
      if (!machineSnap.exists) {
        throw const MachineUnavailableException(
          message: 'هذه الماكينة لم تعد موجودة، يرجى اختيار ماكينة أخرى',
        );
      }
      final liveMachine = UserMachineModel.fromFirestore(machineSnap);
      if (!liveMachine.isActive) {
        throw const MachineUnavailableException(
          message: 'هذه الماكينة تحت الصيانة أو متوقفة حالياً',
        );
      }

      // 3. Read all requested inventory slot documents first
      final slotRefs = <String, DocumentReference<Map<String, dynamic>>>{};
      final slotSnaps = <String, DocumentSnapshot<Map<String, dynamic>>>{};

      for (final slotId in qtyBySlot.keys) {
        final ref = machineRef.collection('inventory').doc(slotId);
        slotRefs[slotId] = ref;
        slotSnaps[slotId] = await transaction.get(ref);
      }

      // 4. Validate stock & price for every slot
      final orderItems = <UserOrderItemEntity>[];
      double computedTotal = 0.0;

      for (final entry in qtyBySlot.entries) {
        final slotId = entry.key;
        final requestedQty = entry.value;
        final cartItem = cartItemBySlot[slotId]!;
        final snap = slotSnaps[slotId]!;

        if (!snap.exists || snap.data() == null) {
          throw InsufficientStockException(
            slotId: slotId,
            medicineName: cartItem.name,
            availableStock: 0,
            message: 'عذراً، نفذت كمية "${cartItem.name}" من هذه الماكينة',
          );
        }

        final liveSlot =
            UserMedicineSlotModel.fromFirestore(snap, liveMachine.machineId);

        if (liveSlot.stock < requestedQty) {
          throw InsufficientStockException(
            slotId: slotId,
            medicineName: cartItem.name,
            availableStock: liveSlot.stock,
            message: liveSlot.stock == 0
                ? 'عذراً، نفذت كمية "${cartItem.name}" للتو من هذه الماكينة'
                : 'الكمية المتاحة من "${cartItem.name}" أصبحت ${liveSlot.stock} فقط',
          );
        }

        if ((liveSlot.price - cartItem.price).abs() > 0.01) {
          throw PriceChangedException(
            slotId: slotId,
            medicineName: cartItem.name,
            oldPrice: cartItem.price,
            newPrice: liveSlot.price,
            message:
                'تغيّر سعر "${cartItem.name}" إلى ${liveSlot.price.toStringAsFixed(0)} ج.م، تم تحديث السلة يرجى التأكيد قبل الدفع',
          );
        }

        final itemTotal = liveSlot.price * requestedQty;
        computedTotal += itemTotal;
        orderItems.add(
          UserOrderItemEntity(
            medicineId: liveSlot.medicineId,
            slotId: slotId,
            name: liveSlot.name,
            price: liveSlot.price,
            quantity: requestedQty,
            totalPrice: itemTotal,
          ),
        );
      }

      // 5. Execute all writes atomically
      for (final entry in qtyBySlot.entries) {
        final slotId = entry.key;
        final requestedQty = entry.value;
        final currentStock =
            (slotSnaps[slotId]!.data()!['stock'] as num?)?.toInt() ?? 0;

        transaction.update(slotRefs[slotId]!, {
          'stock': currentStock - requestedQty,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      final orderModel = UserOrderModel(
        orderId: idempotencyOrderId,
        userId: user.uid,
        adminId: liveMachine.adminId,
        machineId: liveMachine.machineId,
        userName: user.fullName,
        userEmail: user.email,
        machineName: liveMachine.name,
        machineAddress: liveMachine.address,
        items: orderItems,
        finalTotal: computedTotal,
        paymentMethod: paymentMethod,
        cardNumberMasked: cardNumberMasked,
        dispenseStatus: 'dispensed',
        createdAt: DateTime.now(),
      );

      transaction.set(orderRef, orderModel.toCreateMap());
      return orderModel;
    });
  }

  @override
  Stream<List<UserOrderModel>> watchUserOrders(String userId) {
    return _ordersRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final orders = snap.docs.map(UserOrderModel.fromFirestore).toList();
      orders.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return orders;
    });
  }

  @override
  Future<SavedUserCart> fetchUserCart(String userId) async {
    final doc = await _usersRef.doc(userId).get();
    final data = doc.data();
    if (data == null || data['savedCart'] is! Map) {
      return const SavedUserCart();
    }

    final cartMap = Map<String, dynamic>.from(data['savedCart'] as Map);
    final rawItems = (cartMap['items'] as List?) ?? const [];
    final items = rawItems.whereType<Map>().map((raw) {
      final map = Map<String, dynamic>.from(raw);
      return CartItemEntity(
        slotId: (map['slotId'] ?? '').toString(),
        medicineId: (map['medicineId'] ?? '').toString(),
        machineId: (map['machineId'] ?? '').toString(),
        name: (map['name'] ?? '').toString(),
        activeIngredient: (map['activeIngredient'] ?? '').toString(),
        category: (map['category'] ?? '').toString(),
        imageUrl: (map['imageUrl'] ?? '').toString(),
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
        maxAvailableStock: (map['maxAvailableStock'] as num?)?.toInt() ?? 1,
      );
    }).where((i) => i.slotId.isNotEmpty && i.quantity > 0).toList();

    if (items.isEmpty) {
      return const SavedUserCart();
    }

    UserMachineEntity? machine;
    if (cartMap['machine'] is Map) {
      final m = Map<String, dynamic>.from(cartMap['machine'] as Map);
      machine = UserMachineEntity(
        machineId: (m['machineId'] ?? '').toString(),
        adminId: (m['adminId'] ?? '').toString(),
        name: (m['name'] ?? '').toString(),
        address: (m['address'] ?? '').toString(),
        location: LatLng(
          (m['lat'] as num?)?.toDouble() ?? 30.0444,
          (m['lng'] as num?)?.toDouble() ?? 31.2357,
        ),
        status: (m['status'] ?? 'active').toString(),
        qrSecret: (m['qrSecret'] ?? '').toString(),
      );
    }

    return SavedUserCart(machine: machine, items: items);
  }

  @override
  Future<void> saveUserCart({
    required String userId,
    required UserMachineEntity? machine,
    required List<CartItemEntity> items,
  }) async {
    if (items.isEmpty || machine == null) {
      await _usersRef.doc(userId).set({
        'savedCart': {
          'machine': null,
          'items': const [],
          'updatedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      return;
    }

    await _usersRef.doc(userId).set({
      'savedCart': {
        'machine': {
          'machineId': machine.machineId,
          'adminId': machine.adminId,
          'name': machine.name,
          'address': machine.address,
          'lat': machine.location.latitude,
          'lng': machine.location.longitude,
          'status': machine.status,
          'qrSecret': machine.qrSecret,
        },
        'items': items
            .map(
              (i) => {
                'slotId': i.slotId,
                'medicineId': i.medicineId,
                'machineId': i.machineId,
                'name': i.name,
                'activeIngredient': i.activeIngredient,
                'category': i.category,
                'imageUrl': i.imageUrl,
                'price': i.price,
                'quantity': i.quantity,
                'maxAvailableStock': i.maxAvailableStock,
              },
            )
            .toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
  }

  @override
  Future<UserEntity> updateUserProfile(UserEntity updatedUser) async {
    final maskedCard = _maskCardNumber(updatedUser.cardNumber);
    final sanitized = updatedUser.copyWith(cardNumber: maskedCard);

    await _usersRef.doc(sanitized.uid).set({
      'firstName': sanitized.firstName,
      'lastName': sanitized.lastName,
      'phone': sanitized.phone,
      'address': sanitized.address,
      'photoUrl': sanitized.photoUrl,
      'cardNumber': maskedCard,
      'cardHolder': sanitized.cardHolder,
      'cardExpiry': sanitized.cardExpiry,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return sanitized;
  }

  String _maskCardNumber(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) return '';
    if (clean.contains('*') || clean.contains('•')) return clean;
    final digits = clean.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) {
      return '**** **** **** ${digits.substring(digits.length - 4)}';
    }
    return clean;
  }
}