import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/features/user/data/datasource/user_remote_data_source.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../../domain/repositories/user_store_repository.dart';

class UserStoreRepositoryImpl implements UserStoreRepository {
  final UserRemoteDataSource remoteDataSource;

  UserStoreRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<UserMachineEntity>> watchActiveMachines() {
    return remoteDataSource.watchActiveMachines();
  }

  @override
  Stream<List<UserMedicineSlotEntity>> watchMachineAvailableMedicines(
    String machineId,
  ) {
    return remoteDataSource.watchMachineAvailableMedicines(machineId);
  }

  @override
  Future<Either<Failure, List<CrossMachineSearchResultEntity>>>
      searchMedicineAcrossMachines({
    required String query,
    required List<UserMachineEntity> machines,
  }) async {
    try {
      final results = await remoteDataSource
          .searchMedicineAcrossMachines(query: query, machines: machines)
          .timeout(const Duration(seconds: 12));
      return Right(results);
    } on SocketException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(
        NetworkFailure('الإنترنت ضعيف جداً، تعذر البحث في باقي الماكينات'),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'network-request-failed') {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message ?? 'حدث خطأ أثناء البحث'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}