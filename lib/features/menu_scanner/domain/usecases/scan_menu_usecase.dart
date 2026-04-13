import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/menu.dart';
import '../repositories/menu_repository.dart';

class ScanMenuUseCase implements UseCase<Menu, ScanMenuParams> {
  final MenuRepository _repository;

  ScanMenuUseCase(this._repository);

  @override
  Future<Either<Failure, Menu>> call(ScanMenuParams params) {
    return _repository.scanMenu(params.imageBytes);
  }
}

class ScanMenuParams {
  final Uint8List imageBytes;
  ScanMenuParams(this.imageBytes);
}
