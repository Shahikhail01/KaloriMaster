import 'package:equatable/equatable.dart';
import 'menu_item.dart';

class Menu extends Equatable {
  final String id;
  final String restaurantName;
  final List<MenuItem> items;
  final DateTime scannedAt;

  const Menu({
    required this.id,
    required this.restaurantName,
    required this.items,
    required this.scannedAt,
  });

  @override
  List<Object?> get props => [id];
}
