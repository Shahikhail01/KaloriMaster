import 'package:hive_ce/hive.dart';
import '../../../menu_scanner/data/models/menu_model.dart';
import '../../domain/entities/scan_history.dart';

part 'scan_history_hive_model.g.dart';

@HiveType(typeId: 5)
class ScanHistoryHiveModel {
  @HiveField(0)
  String id;

  @HiveField(1)
  String restaurantName;

  @HiveField(2)
  MenuModel menu;

  @HiveField(3)
  DateTime scannedAt;

  @HiveField(4)
  String? imageUrl;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  DateTime updatedAt;

  ScanHistoryHiveModel({
    required this.id,
    required this.restaurantName,
    required this.menu,
    required this.scannedAt,
    this.imageUrl,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  ScanHistory toDomain() {
    return ScanHistory(
      id: id,
      restaurantName: restaurantName,
      menu: menu.toDomain(),
      scannedAt: scannedAt,
      imageUrl: imageUrl,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static ScanHistoryHiveModel fromDomain(ScanHistory entity) {
    return ScanHistoryHiveModel(
      id: entity.id,
      restaurantName: entity.restaurantName,
      menu: MenuModel.fromDomain(entity.menu),
      scannedAt: entity.scannedAt,
      imageUrl: entity.imageUrl,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
