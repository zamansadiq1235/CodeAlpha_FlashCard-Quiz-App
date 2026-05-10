import 'package:flutter/material.dart';

class SplashViewModel extends ChangeNotifier {
  bool _isLoading = true;
  bool _isNavigating = false;

  bool get isLoading => _isLoading;
  bool get isNavigating => _isNavigating;

  /// Call this after your real init work (e.g. auth check, asset loading).
  Future<void> initialize() async {
    // Simulate loading / auth check
    await Future.delayed(const Duration(milliseconds: 2800));
    _isLoading = false;
    notifyListeners();

    // Give Flutter one frame to rebuild before navigating
    await Future.delayed(const Duration(milliseconds: 400));
    _isNavigating = true;
    notifyListeners();
  }
}
