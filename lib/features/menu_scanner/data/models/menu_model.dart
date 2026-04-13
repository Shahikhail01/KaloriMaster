import '../../domain/entities/menu_item.dart';
import '../../domain/entities/menu.dart';

class MenuItemModel extends MenuItem {
  const MenuItemModel({
    required super.id,
    required super.name,
    super.description,
    super.price,
    super.estimatedCalories,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      estimatedCalories: json['estimatedCalories'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'estimatedCalories': estimatedCalories,
    };
  }
}

class MenuModel extends Menu {
  const MenuModel({
    required super.id,
    required super.restaurantName,
    required super.items,
    required super.scannedAt,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'] as String,
      restaurantName: json['restaurantName'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => MenuItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      scannedAt: DateTime.parse(json['scannedAt'] as String),
    );
  }

  factory MenuModel.fromDomain(Menu menu) {
    return MenuModel(
      id: menu.id,
      restaurantName: menu.restaurantName,
      items: menu.items,
      scannedAt: menu.scannedAt,
    );
  }

  /// Return self as domain entity (MenuModel IS a Menu)
  Menu toDomain() => this;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantName': restaurantName,
      'items': items.map((e) => (e as MenuItemModel).toJson()).toList(),
      'scannedAt': scannedAt.toIso8601String(),
    };
  }
}
