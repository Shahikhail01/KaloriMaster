import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/scan_history.dart';

/// Repository interface for scan history management
/// Handles storing scanned menus and providing history/library features
abstract class ScanHistoryRepository {
  /// Get all scan history records
  Future<Either<Failure, List<ScanHistory>>> getAllScanHistory();

  /// Get scan history by restaurant name (exact or contains)
  Future<Either<Failure, List<ScanHistory>>> getScansByRestaurant(
      String restaurantName);

  /// Get a single scan history record
  Future<Either<Failure, ScanHistory?>> getScanHistoryById(String id);

  /// Save a scan to history
  Future<Either<Failure, void>> saveScanHistory(ScanHistory scanHistory);

  /// Delete a scan from history
  Future<Either<Failure, void>> deleteScanHistory(String id);

  /// Update restaurant name for a scan
  Future<Either<Failure, void>> renameRestaurant(String scanId, String newName);

  /// Get scan count (for "Visited Before" badge)
  Future<Either<Failure, int>> getScanCountByRestaurant(String restaurantName);

  /// Check if restaurant has been scanned before
  Future<Either<Failure, bool>> hasVisitedRestaurant(String restaurantName);

  /// Get recently scanned restaurants (last N scans)
  Future<Either<Failure, List<ScanHistory>>> getRecentScans({int limit = 10});
}
