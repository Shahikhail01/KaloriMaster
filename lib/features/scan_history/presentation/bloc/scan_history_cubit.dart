import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/scan_history.dart';
import '../../domain/repositories/scan_history_repository.dart';

part 'scan_history_state.dart';

/// BLoC Cubit for managing scan history
/// Handles retrieving, storing, and managing scanned menus
class ScanHistoryCubit extends Cubit<ScanHistoryState> {
  final ScanHistoryRepository repository;

  ScanHistoryCubit({required this.repository})
      : super(const ScanHistoryInitial());

  /// Load all scan history
  Future<void> loadAllScans() async {
    emit(const ScanHistoryLoading());
    final result = await repository.getAllScanHistory();

    result.fold(
      (failure) => emit(ScanHistoryError(failure.toString())),
      (scans) {
        if (scans.isEmpty) {
          emit(const ScanHistoryEmpty());
        } else {
          emit(ScanHistoryLoaded(scans));
        }
      },
    );
  }

  /// Load recent scans (default: last 10)
  Future<void> loadRecentScans({int limit = 10}) async {
    emit(const ScanHistoryLoading());
    final result = await repository.getRecentScans(limit: limit);

    result.fold(
      (failure) => emit(ScanHistoryError(failure.toString())),
      (scans) {
        if (scans.isEmpty) {
          emit(const ScanHistoryEmpty());
        } else {
          emit(ScanHistoryLoaded(scans));
        }
      },
    );
  }

  /// Search scans by restaurant name
  Future<void> searchByRestaurant(String restaurantName) async {
    emit(const ScanHistoryLoading());
    final result = await repository.getScansByRestaurant(restaurantName);

    result.fold(
      (failure) => emit(ScanHistoryError(failure.toString())),
      (scans) {
        if (scans.isEmpty) {
          emit(const ScanHistoryEmpty());
        } else {
          emit(ScanHistoryLoaded(scans));
        }
      },
    );
  }

  /// Check if a restaurant has been visited before
  Future<void> checkIfVisited(String restaurantName) async {
    final result = await repository.hasVisitedRestaurant(restaurantName);

    result.fold(
      (failure) => false,
      (visited) => visited,
    );
  }

  /// Save a new scan to history
  Future<void> saveScan(ScanHistory scan) async {
    emit(const ScanHistoryLoading());
    final result = await repository.saveScanHistory(scan);

    result.fold(
      (failure) => emit(ScanHistoryError(failure.toString())),
      (_) {
        emit(ScanHistorySaved(scan));
        loadAllScans();
      },
    );
  }

  /// Delete a scan from history
  Future<void> deleteScan(String scanId) async {
    final result = await repository.deleteScanHistory(scanId);

    result.fold(
      (failure) => emit(ScanHistoryError(failure.toString())),
      (_) {
        emit(ScanHistoryDeleted(scanId));
        loadAllScans();
      },
    );
  }

  /// Rename the restaurant for a scan
  Future<void> renameRestaurant(String scanId, String newName) async {
    final result = await repository.renameRestaurant(scanId, newName);

    result.fold(
      (failure) => emit(ScanHistoryError(failure.toString())),
      (_) {
        emit(ScanHistoryRenamed(scanId, newName));
        loadAllScans();
      },
    );
  }
}
