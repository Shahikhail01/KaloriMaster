import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../menu_scanner/domain/repositories/menu_repository.dart';
import 'menu_display_state.dart';

class MenuDisplayCubit extends Cubit<MenuDisplayState> {
  final MenuRepository _menuRepository;

  MenuDisplayCubit(this._menuRepository) : super(MenuDisplayInitial());

  Future<void> loadCachedMenus() async {
    emit(MenuDisplayLoading());
    final result = await _menuRepository.getCachedMenus();
    result.fold(
      (failure) => emit(MenuDisplayError(failure.message)),
      (menus) => emit(MenuDisplayLoaded(menus)),
    );
  }

  Future<void> deleteMenu(String id) async {
    await _menuRepository.deleteMenu(id);
    await loadCachedMenus();
  }
}
