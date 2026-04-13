import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/menu.dart';

abstract class MenuRepository {
  Future<Either<Failure, Menu>> scanMenu(Uint8List imageBytes);
  Future<Either<Failure, List<Menu>>> getCachedMenus();
  Future<Either<Failure, Menu>> getMenuById(String id);
  Future<Either<Failure, void>> deleteMenu(String id);
}
