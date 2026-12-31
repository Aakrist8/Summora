import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

/// Wraps the device step-counter sensor and step permissions.
///
/// On real phones this counts steps via the hardware step counter
/// (TYPE_STEP_COUNTER on Android, CMPedometer on iOS). Emulators and
/// desktops usually have no sensor — the stream then errors and the app
/// falls back to its manual "simulate a walk" controls.
class StepService {
  Stream<StepCount> get steps => Pedometer.stepCountStream;

  /// Returns a user-facing status message, or null when permission is granted
  /// (or the platform does not support the permission request).
  Future<String?> ensurePermission() async {
    try {
      final status = await Permission.activityRecognition.request();
      return status.isGranted ? null : 'Activity recognition permission not granted';
    } catch (_) {
      return null;
    }
  }
}
