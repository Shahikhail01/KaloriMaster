import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/menu.dart';
import '../../domain/repositories/menu_repository.dart';
import '../datasources/menu_local_datasource.dart';
import '../datasources/menu_remote_datasource.dart';

class MenuRepositoryImpl implements MenuRepository {
  final MenuRemoteDataSource _remote;
  final MenuLocalDataSource _local;

  MenuRepositoryImpl(this._remote, this._local);

  @override
  Future<Either<Failure, Menu>> scanMenu(Uint8List imageBytes) async {
    try {
      final menu = await _remote.scanMenu(imageBytes);
      await _local.cacheMenu(menu);
      return Right(menu);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Menu>>> getCachedMenus() async {
    try {
      final menus = await _local.getCachedMenus();
      return Right(menus);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Menu>> getMenuById(String id) async {
    try {
      final menu = await _local.getMenuById(id);
      if (menu == null) return const Left(CacheFailure('Menu not found'));
      return Right(menu);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMenu(String id) async {
    try {
      await _local.deleteMenu(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
