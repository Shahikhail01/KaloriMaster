// Stub for web: permission_handler is not used on web
class PermissionsService {
  Future<bool> requestCameraPermission() async => true;

  Future<bool> isCameraGranted() async => true;

  Future<void> openSettings() async {}
}
