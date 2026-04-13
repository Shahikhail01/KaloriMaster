part of 'scan_history_cubit.dart';

abstract class ScanHistoryState extends Equatable {
  const ScanHistoryState();

  @override
  List<Object?> get props => [];
}

class ScanHistoryInitial extends ScanHistoryState {
  const ScanHistoryInitial();
}

class ScanHistoryLoading extends ScanHistoryState {
  const ScanHistoryLoading();
}

class ScanHistoryLoaded extends ScanHistoryState {
  final List<ScanHistory> scans;

  const ScanHistoryLoaded(this.scans);

  @override
  List<Object?> get props => [scans];
}

class ScanHistoryEmpty extends ScanHistoryState {
  const ScanHistoryEmpty();
}

class ScanHistoryError extends ScanHistoryState {
  final String message;

  const ScanHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class ScanHistorySaved extends ScanHistoryState {
  final ScanHistory scan;

  const ScanHistorySaved(this.scan);

  @override
  List<Object?> get props => [scan];
}

class ScanHistoryDeleted extends ScanHistoryState {
  final String scanId;

  const ScanHistoryDeleted(this.scanId);

  @override
  List<Object?> get props => [scanId];
}

class ScanHistoryRenamed extends ScanHistoryState {
  final String scanId;
  final String newName;

  const ScanHistoryRenamed(this.scanId, this.newName);

  @override
  List<Object?> get props => [scanId, newName];
}
