import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  String _name = '';
  String get name => _name;

  void updateName(String value) {
    _name = value;
    notifyListeners();
  }

  String? get trimmedName => _name.trim().isEmpty ? null : _name.trim();
}
