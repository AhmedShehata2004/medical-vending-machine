import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';
import '../models/admin_machine_model.dart';
import '../models/admin_medicine_model.dart';
import '../models/admin_order_model.dart';
import '../models/machine_inventory_slot_model.dart';

abstract class AdminRemoteDataSource {
  Stream<List<AdminMachineModel>> watchAdminMachines(String adminId);
  Future<List<AdminMachineModel>> getAdminMachines(String adminId);
  Future<AdminMachineModel> getMachineById(String machineId, String adminId);
  Future<AdminMachineModel> createMachine(AdminMachineModel machine);
  Future<AdminMachineModel> updateMachine(
    AdminMachineModel machine,
    String currentAdminId,
  );
  Future<void> updateMachineStatus({
    required String machineId,
    required String adminId,
    required String status,
  });
  Future<void> deleteMachine({
    required String machineId,
    required String adminId,
  });

  Future<List<AdminMedicineModel>> getAllMedicines();
  Future<AdminMedicineModel> addMedicine(
    AdminMedicineModel medicine,
    String currentAdminId,
  );
  Future<AdminMedicineModel> updateMedicine(
    AdminMedicineModel medicine,
    String currentAdminId,
  );
  Future<String> deleteMedicine({
    required String medicineId,
    required String currentAdminId,
  });

  Future<List<MachineInventorySlotModel>> getMachineInventory({
    required String machineId,
    required String adminId,
  });
  Future<MachineInventorySlotModel> assignOrUpdateSlot({
    required String adminId,
    required MachineInventorySlotModel slot,
  });
  Future<void> restockSlot({
    required String machineId,
    required String adminId,
    required String slotId,
    required int newStock,
  });
  Future<void> clearSlot({
    required String machineId,
    required String adminId,
    required String slotId,
  });

  Future<List<AdminOrderModel>> getAdminOrders({
    required String adminId,
    String? machineId,
    String? dispenseStatus,
  });
  Future<AdminOrderModel> getOrderById({
    required String orderId,
    required String adminId,
  });
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  final FirebaseFirestore firestore;

  static const _validStatuses = {'active', 'maintenance', 'offline'};

  AdminRemoteDataSourceImpl({required this.firestore});

  CollectionReference<Map<String, dynamic>> get _machinesRef =>
      firestore.collection('machines');

  CollectionReference<Map<String, dynamic>> get _medicinesRef =>
      firestore.collection('medicines');

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      firestore.collection('orders');

  CollectionReference<Map<String, dynamic>> _inventoryRef(String machineId) =>
      _machinesRef.doc(machineId).collection('inventory');

  Future<AdminMachineModel> _verifyMachineOwnership(
    String machineId,
    String adminId,
  ) async {
    final doc = await _machinesRef.doc(machineId).get();
    if (!doc.exists) {
      throw const ServerException(message: 'الماكينة غير موجودة');
    }
    final machine = AdminMachineModel.fromFirestore(doc);
    if (!machine.isOwnedBy(adminId)) {
      throw const PermissionException(
        message: 'لا تملك صلاحية الوصول إلى هذه الماكينة',
      );
    }
    return machine;
  }

  String _sanitizeImageUrl(String imageUrl) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('data:image')) return '';

    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw const ValidationException(
        message: 'رابط الصورة يجب أن يكون رابط إنترنت صالح (https)',
      );
    }
    return trimmed;
  }

  void _validateSlotId(String slotId) {
    if (!MachineInventorySlotEntity.allSlotIds.contains(slotId)) {
      throw ValidationException(message: 'رقم الخانة غير صالح: $slotId');
    }
  }

  @override
  Stream<List<AdminMachineModel>> watchAdminMachines(String adminId) {
    return _machinesRef
        .where('adminId', isEqualTo: adminId)
        .snapshots()
        .map((snapshot) {
      final machines = snapshot.docs
          .map(AdminMachineModel.fromFirestore)
          .toList();
      machines.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return machines;
    });
  }

  @override
  Future<List<AdminMachineModel>> getAdminMachines(String adminId) async {
    final snapshot = await _machinesRef
        .where('adminId', isEqualTo: adminId)
        .get();

    final machines = snapshot.docs
        .map(AdminMachineModel.fromFirestore)
        .toList();

    machines.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return machines;
  }

  @override
  Future<AdminMachineModel> getMachineById(
    String machineId,
    String adminId,
  ) async {
    return _verifyMachineOwnership(machineId, adminId);
  }

  @override
  Future<AdminMachineModel> createMachine(AdminMachineModel machine) async {
    if (machine.machineId.trim().isEmpty || machine.adminId.trim().isEmpty) {
      throw const ValidationException(
        message: 'بيانات الماكينة أو معرف الأدمن غير مكتملة',
      );
    }
    if (!_validStatuses.contains(machine.status)) {
      throw const ValidationException(message: 'حالة الماكينة غير صالحة');
    }

    final docRef = _machinesRef.doc(machine.machineId);
    await docRef.set(machine.toCreateMap());
    final saved = await docRef.get();
    return AdminMachineModel.fromFirestore(saved);
  }

  @override
  Future<AdminMachineModel> updateMachine(
    AdminMachineModel machine,
    String currentAdminId,
  ) async {
    await _verifyMachineOwnership(machine.machineId, currentAdminId);
    if (!_validStatuses.contains(machine.status)) {
      throw const ValidationException(message: 'حالة الماكينة غير صالحة');
    }

    final docRef = _machinesRef.doc(machine.machineId);
    await docRef.update(machine.toUpdateMap());
    final updated = await docRef.get();
    return AdminMachineModel.fromFirestore(updated);
  }

  @override
  Future<void> updateMachineStatus({
    required String machineId,
    required String adminId,
    required String status,
  }) async {
    await _verifyMachineOwnership(machineId, adminId);
    if (!_validStatuses.contains(status)) {
      throw const ValidationException(message: 'حالة الماكينة غير صالحة');
    }

    await _machinesRef.doc(machineId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteMachine({
    required String machineId,
    required String adminId,
  }) async {
    await _verifyMachineOwnership(machineId, adminId);

    final slotsSnapshot = await _inventoryRef(machineId).get();
    final batch = firestore.batch();

    for (final slotDoc in slotsSnapshot.docs) {
      batch.delete(slotDoc.reference);
    }
    batch.delete(_machinesRef.doc(machineId));
    await batch.commit();
  }

  @override
  Future<List<AdminMedicineModel>> getAllMedicines() async {
    final snapshot = await _medicinesRef.get();
    final medicines = snapshot.docs
        .map(AdminMedicineModel.fromFirestore)
        .toList();

    medicines.sort((a, b) => a.name.compareTo(b.name));
    return medicines;
  }

  @override
  Future<AdminMedicineModel> addMedicine(
    AdminMedicineModel medicine,
    String currentAdminId,
  ) async {
    if (currentAdminId.trim().isEmpty || currentAdminId == 'system') {
      throw const PermissionException(message: 'معرف الأدمن غير صالح');
    }
    if (medicine.medicineId.trim().isEmpty || medicine.name.trim().isEmpty) {
      throw const ValidationException(message: 'كود الدواء واسمه مطلوبان');
    }
    if (medicine.defaultPrice < 0) {
      throw const ValidationException(message: 'السعر لا يمكن أن يكون سالباً');
    }
    final cleanUrl = _sanitizeImageUrl(medicine.imageUrl);
    final enforcedModel = AdminMedicineModel.fromEntity(
      medicine.copyWith(createdByAdminId: currentAdminId, imageUrl: cleanUrl),
    );

    final docRef = _medicinesRef.doc(enforcedModel.medicineId);
    await docRef.set(enforcedModel.toCreateMap());
    final saved = await docRef.get();
    return AdminMedicineModel.fromFirestore(saved);
  }

  @override
  Future<AdminMedicineModel> updateMedicine(
    AdminMedicineModel medicine,
    String currentAdminId,
  ) async {
    final docRef = _medicinesRef.doc(medicine.medicineId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw const ServerException(message: 'الدواء غير موجود في الكتالوج');
    }

    final existing = AdminMedicineModel.fromFirestore(existingDoc);
    if (!existing.canEditOrDelete(currentAdminId)) {
      throw const PermissionException(
        message: 'لا يمكنك تعديل دواء أساسي أو دواء أضافه أدمن آخر',
      );
    }
    if (medicine.defaultPrice < 0) {
      throw const ValidationException(message: 'السعر لا يمكن أن يكون سالباً');
    }
    final cleanUrl = _sanitizeImageUrl(medicine.imageUrl);
    final cleanModel = AdminMedicineModel.fromEntity(
      medicine.copyWith(imageUrl: cleanUrl),
    );
    await docRef.update(cleanModel.toUpdateMap());
    final updated = await docRef.get();
    return AdminMedicineModel.fromFirestore(updated);
  }

  @override
  Future<String> deleteMedicine({
    required String medicineId,
    required String currentAdminId,
  }) async {
    final docRef = _medicinesRef.doc(medicineId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw const ServerException(message: 'الدواء غير موجود في الكتالوج');
    }

    final existing = AdminMedicineModel.fromFirestore(existingDoc);
    if (!existing.canEditOrDelete(currentAdminId)) {
      throw const PermissionException(
        message: 'لا يمكنك حذف دواء أساسي أو دواء أضافه أدمن آخر',
      );
    }

    await docRef.delete();
    return existing.imageUrl;
  }

  @override
  Future<List<MachineInventorySlotModel>> getMachineInventory({
    required String machineId,
    required String adminId,
  }) async {
    await _verifyMachineOwnership(machineId, adminId);

    final snapshot = await _inventoryRef(machineId).get();
    final mapBySlotId = <String, MachineInventorySlotModel>{};

    for (final doc in snapshot.docs) {
      final slot = MachineInventorySlotModel.fromFirestore(doc, machineId);
      mapBySlotId[slot.slotId] = slot;
    }

    return MachineInventorySlotEntity.allSlotIds.map((slotId) {
      return mapBySlotId[slotId] ??
          MachineInventorySlotModel.fromEntity(
            MachineInventorySlotEntity.empty(
              slotId: slotId,
              machineId: machineId,
            ),
          );
    }).toList();
  }

   @override
  Future<MachineInventorySlotModel> assignOrUpdateSlot({
    required String adminId,
    required MachineInventorySlotModel slot,
  }) async {
    await _verifyMachineOwnership(slot.machineId, adminId);
    _validateSlotId(slot.slotId);

    if (slot.price < 0) {
      throw const ValidationException(message: 'السعر لا يمكن أن يكون سالباً');
    }
    if (slot.maxCapacity <= 0 ||
        slot.stock < 0 ||
        slot.stock > slot.maxCapacity) {
      throw const ValidationException(
        message: 'الكمية يجب أن تكون بين 0 والحد الأقصى للخانة',
      );
    }

    final cleanUrl = _sanitizeImageUrl(slot.imageUrl);
    final cleanSlot = MachineInventorySlotModel.fromEntity(
      slot.copyWith(imageUrl: cleanUrl),
    );

    final docRef = _inventoryRef(slot.machineId).doc(slot.slotId);
    await docRef.set(cleanSlot.toMap());
    final saved = await docRef.get();
    return MachineInventorySlotModel.fromFirestore(saved, slot.machineId);
  }
  @override
  Future<void> restockSlot({
    required String machineId,
    required String adminId,
    required String slotId,
    required int newStock,
  }) async {
    await _verifyMachineOwnership(machineId, adminId);
    _validateSlotId(slotId);

    final docRef = _inventoryRef(machineId).doc(slotId);
    final doc = await docRef.get();
    if (!doc.exists) {
      throw const ServerException(
        message: 'هذه الخانة فارغة ولا تحتوي على دواء',
      );
    }

    final existing = MachineInventorySlotModel.fromFirestore(doc, machineId);
    if (newStock < 0 || newStock > existing.maxCapacity) {
      throw ValidationException(
        message: 'الكمية يجب أن تكون بين 0 و ${existing.maxCapacity}',
      );
    }

    await docRef.update({
      'stock': newStock,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> clearSlot({
    required String machineId,
    required String adminId,
    required String slotId,
  }) async {
    await _verifyMachineOwnership(machineId, adminId);
    _validateSlotId(slotId);
    await _inventoryRef(machineId).doc(slotId).delete();
  }

  @override
  Future<List<AdminOrderModel>> getAdminOrders({
    required String adminId,
    String? machineId,
    String? dispenseStatus,
  }) async {
    Query<Map<String, dynamic>> query = _ordersRef.where(
      'adminId',
      isEqualTo: adminId,
    );

    if (machineId != null && machineId.isNotEmpty) {
      query = query.where('machineId', isEqualTo: machineId);
    }
    if (dispenseStatus != null && dispenseStatus.isNotEmpty) {
      query = query.where('dispenseStatus', isEqualTo: dispenseStatus);
    }

    final snapshot = await query.get();
    final orders = snapshot.docs.map(AdminOrderModel.fromFirestore).toList();

    orders.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return orders;
  }

  @override
  Future<AdminOrderModel> getOrderById({
    required String orderId,
    required String adminId,
  }) async {
    final doc = await _ordersRef.doc(orderId).get();
    if (!doc.exists) {
      throw const ServerException(message: 'الطلب غير موجود');
    }

    final order = AdminOrderModel.fromFirestore(doc);
    if (order.adminId != adminId) {
      throw const PermissionException(message: 'لا تملك صلاحية عرض هذا الطلب');
    }
    return order;
  }
}
