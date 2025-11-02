import 'package:flutter/material.dart';

class AuthStateListener extends ChangeNotifier {
  bool? _isAuthenticated;

  bool? get isAuthenticated => _isAuthenticated;

  void updateAuthState(bool isAuthenticated) {
    if (_isAuthenticated != isAuthenticated) {
      _isAuthenticated = isAuthenticated;
      notifyListeners();
    }
  }
}
