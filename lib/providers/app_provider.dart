import 'package:flutter/material.dart';

class AppProvider with ChangeNotifier {
  bool isInitialized = false;

  void initialize() {
    isInitialized = true;
    notifyListeners();
  }
}
