import 'package:equatable/equatable.dart';
import '../../../menu_scanner/domain/entities/menu.dart';

/// Scan history entry - stores metadata about a scanned menu
/// Used for restaurant library, history, and "visited before" detection
class ScanHistory extends Equatable {
  final String id;
  final String restaurantName;
  final Menu menu; // full menu with all items
  final DateTime scannedAt;
  final String? imageUrl; // optional thumbnail of the menu scan
  final String? notes; // optional user notes
  final DateTime createdAt;
  final DateTime updatedAt;

  const ScanHistory({
    required this.id,
    required this.restaurantName,
    required this.menu,
    required this.scannedAt,
    this.imageUrl,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get total items scanned in this menu
  int get itemCount => menu.items.length;

  /// Get names of all items in this scan
  List<String> get itemNames => menu.items.map((item) => item.name).toList();

  /// Check if this restaurant has been scanned before
  /// (useful for "Visited Before" badge)
  /// This would typically be called from a repository context
  bool get isRepeatRestaurant => false; // logic handled at repo level

  /// Rename the restaurant
  ScanHistory renameRestaurant(String newName) {
    return copyWith(restaurantName: newName);
  }

  /// Update notes
  ScanHistory updateNotes(String newNotes) {
    return copyWith(notes: newNotes);
  }

  ScanHistory copyWith({
    String? id,
    String? restaurantName,
    Menu? menu,
    DateTime? scannedAt,
    String? imageUrl,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScanHistory(
      id: id ?? this.id,
      restaurantName: restaurantName ?? this.restaurantName,
      menu: menu ?? this.menu,
      scannedAt: scannedAt ?? this.scannedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        restaurantName,
        menu,
        scannedAt,
        imageUrl,
        notes,
        createdAt,
        updatedAt,
      ];
}
