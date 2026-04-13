import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../domain/usecases/get_nutrition_info_usecase.dart';
import 'nutrition_state.dart';

class NutritionCubit extends Cubit<NutritionState> {
  final GetNutritionInfoUseCase _getInfo;
  final GetNutritionBatchUseCase _getBatch;

  NutritionCubit(this._getInfo, this._getBatch) : super(NutritionInitial());

  Future<void> loadNutritionForItems(List<String> foodNames) async {
    if (foodNames.isEmpty) return;
    emit(NutritionLoading());

    final result = await _getBatch(GetNutritionBatchParams(foodNames));
    result.fold(
      (failure) => emit(NutritionError(failure.message)),
      (infos) {
        final map = {
          ..._currentNutritionMap,
          for (final i in infos) i.foodName.toLowerCase(): i,
        };
        emit(NutritionLoaded(map));
      },
    );
  }

  Future<void> lookupSingle(String foodName) async {
    emit(NutritionLoading());
    final result = await _getInfo(GetNutritionParams(foodName));
    result.fold(
      (failure) => emit(NutritionError(failure.message)),
      (info) => emit(
        NutritionLoaded({
          ..._currentNutritionMap,
          info.foodName.toLowerCase(): info,
        }),
      ),
    );
  }

  Map<String, NutritionInfo> get _currentNutritionMap {
    final currentState = state;
    if (currentState is NutritionLoaded) {
      return currentState.nutritionMap;
    }
    return const {};
  }
}
