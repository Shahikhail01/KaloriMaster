import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/permissions_service.dart';
import '../../../../core/services/shared_prefs_service.dart';
import '../../domain/entities/permission_item.dart';
import 'permissions_state.dart';

class PermissionsCubit extends Cubit<PermissionsState> {
  final PermissionsService _permissionsService;
  final SharedPrefsService _prefsService;

  PermissionsCubit(this._permissionsService, this._prefsService)
      : super(PermissionsInitial());

  Future<void> loadPermissions() async {
    emit(PermissionsLoading());
    final cameraGranted = await _permissionsService.isCameraGranted();
    final permissions = [
      PermissionItem(
        title: 'Camera',
        description: 'Required to scan restaurant menus and food items.',
        iconPath: 'camera_alt',
        isGranted: cameraGranted,
        isRequired: true,
      ),
    ];
    emit(PermissionsLoaded(permissions));
  }

  Future<void> requestPermissions() async {
    final cameraGranted = await _permissionsService.requestCameraPermission();
    if (cameraGranted) {
      await _prefsService.setPermissionsDone();
      emit(PermissionsAllGranted());
    } else {
      emit(PermissionsError(
          'Camera permission is required to use KaloriMaster.'));
    }
  }

  Future<void> openSettings() async {
    await _permissionsService.openSettings();
  }
}
