import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/usecases/scan_menu_usecase.dart';
import 'scanner_state.dart';

class ScannerCubit extends Cubit<ScannerState> {
  final ScanMenuUseCase _scanMenuUseCase;
  final ImagePicker _picker = ImagePicker();

  ScannerCubit(this._scanMenuUseCase) : super(ScannerInitial());

  void cameraReady() => emit(ScannerCameraReady());

  /// Scan captured image from camera
  Future<void> scanImage(String imagePath) async {
    emit(ScannerScanning());
    try {
      final XFile file = XFile(imagePath);
      final bytes = await file.readAsBytes();
      final result = await _scanMenuUseCase(ScanMenuParams(bytes));

      result.fold(
        (failure) => emit(ScannerError(failure.message)),
        (menu) => emit(ScannerSuccess(menu)),
      );
    } catch (e) {
      emit(ScannerError('Failed to process image: $e'));
    }
  }

  /// Pick from device gallery / file picker and run OCR via Cloud Vision API.
  Future<void> pickFromGallery() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    emit(ScannerScanning());
    final bytes = await file.readAsBytes();
    final result = await _scanMenuUseCase(ScanMenuParams(bytes));
    result.fold(
      (failure) => emit(ScannerError(failure.message)),
      (menu) => emit(ScannerSuccess(menu)),
    );
  }
}
