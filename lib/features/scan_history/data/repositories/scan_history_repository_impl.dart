import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/scan_history.dart';
import '../../domain/repositories/scan_history_repository.dart';
import '../models/scan_history_hive_model.dart';

/// Local datasource for scan history (Hive-based)
abstract class ScanHistoryLocalDataSource {
  Future<List<ScanHistoryHiveModel>> getAllScanHistory();
  Future<ScanHistoryHiveModel?> getScanHistoryById(String id);
  Future<void> saveScanHistory(ScanHistoryHiveModel model);
  Future<void> deleteScanHistory(String id);
}

class ScanHistoryLocalDataSourceImpl implements ScanHistoryLocalDataSource {
  static const String boxName = 'scan_history';

  final HiveInterface hive;

  ScanHistoryLocalDataSourceImpl(this.hive);

  @override
  Future<List<ScanHistoryHiveModel>> getAllScanHistory() async {
    try {
      final box = await hive.openBox<ScanHistoryHiveModel>(boxName);
      return box.values.toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<ScanHistoryHiveModel?> getScanHistoryById(String id) async {
    try {
      final box = await hive.openBox<ScanHistoryHiveModel>(boxName);
      return box.get(id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> saveScanHistory(ScanHistoryHiveModel model) async {
    try {
      final box = await hive.openBox<ScanHistoryHiveModel>(boxName);
      await box.put(model.id, model);
    } catch (e) {
      throw Exception('Failed to save scan history: $e');
    }
  }

  @override
  Future<void> deleteScanHistory(String id) async {
    try {
      final box = await hive.openBox<ScanHistoryHiveModel>(boxName);
      await box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete scan history: $e');
    }
  }
}

/// Repository implementation for ScanHistoryRepository
class ScanHistoryRepositoryImpl implements ScanHistoryRepository {
  final ScanHistoryLocalDataSource localDataSource;

  ScanHistoryRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ScanHistory>>> getAllScanHistory() async {
    try {
      final models = await localDataSource.getAllScanHistory();
      final scans = models.map((m) => m.toDomain()).toList();
      // Sort by scannedAt descending (newest first)
      scans.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
      return Right(scans);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ScanHistory>>> getScansByRestaurant(
      String restaurantName) async {
    try {
      final allScans = await getAllScanHistory();
      return allScans.fold(
        (failure) => Left(failure),
        (scans) {
          final filtered = scans
              .where((scan) =>
                  scan.restaurantName
                      .toLowerCase()
                      .contains(restaurantName.toLowerCase()))
              .toList();
          return Right(filtered);
        },
      );
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ScanHistory?>> getScanHistoryById(String id) async {
    try {
      final model = await localDataSource.getScanHistoryById(id);
      return Right(model?.toDomain());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveScanHistory(ScanHistory scanHistory) async {
    try {
      final model = ScanHistoryHiveModel.fromDomain(scanHistory);
      await localDataSource.saveScanHistory(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteScanHistory(String id) async {
    try {
      await localDataSource.deleteScanHistory(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> renameRestaurant(
      String scanId, String newName) async {
    try {
      final existing = await getScanHistoryById(scanId);
      return existing.fold(
        (failure) => Left(failure),
        (scan) {
          if (scan == null) {
            return const Left(CacheFailure('Scan not found'));
          }
          final renamed = scan.renameRestaurant(newName);
          return saveScanHistory(renamed);
        },
      );
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getScanCountByRestaurant(
      String restaurantName) async {
    try {
      final scans = await getScansByRestaurant(restaurantName);
      return scans.fold(
        (failure) => const Right(0),
        (list) => Right(list.length),
      );
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> hasVisitedRestaurant(
      String restaurantName) async {
    try {
      final count = await getScanCountByRestaurant(restaurantName);
      return count.fold(
        (failure) => const Right(false),
        (count) => Right(count > 0),
      );
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ScanHistory>>> getRecentScans(
      {int limit = 10}) async {
    try {
      final allScans = await getAllScanHistory();
      return allScans.fold(
        (failure) => Left(failure),
        (scans) {
          // Already sorted newest first by getAllScanHistory
          return Right(scans.take(limit).toList());
        },
      );
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
