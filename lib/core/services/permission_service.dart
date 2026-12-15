import 'package:permission_handler/permission_handler.dart';
import '../utils/result.dart';

class PermissionService {
  Future<Result<void>> requestCamera() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      return const Ok(null);
    }
    if (status.isPermanentlyDenied) {
      return const Err(PermissionDenied(permanentlyDenied: true));
    }
    final result = await Permission.camera.request();
    if (result.isGranted) {
      return const Ok(null);
    }
    return Err(
      PermissionDenied(permanentlyDenied: result.isPermanentlyDenied),
    );
  }

  Future<bool> openSettings() => openAppSettings();
}
