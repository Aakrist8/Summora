import 'package:summora/data/repositories/app_controller.dart';

/// Local-only sign-in for this version: there is no server account yet,
/// so continuing simply stores your display name on this device.
class AuthService {
  Future<void> signInLocally(AppController controller, {String? name}) async {
    controller.completeOnboarding(name: name);
  }
}
