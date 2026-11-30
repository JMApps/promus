import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vibration/vibration.dart';

class FortressCountState extends ChangeNotifier {
  final int defValue;
  int _countValue;

  FortressCountState(this.defValue) : _countValue = defValue;

  int get countValue => _countValue;
  bool get isFinished => _countValue == 0;

  Future<void> decrement() async {
    if (isFinished) return;
    _countValue--;
    HapticFeedback.lightImpact;
    notifyListeners();
    if (isFinished) {
      await Vibration.vibrate(duration: 500);
    }
  }

  Future<void> resetCount() async {
    if (!isFinished) return;
    _countValue = defValue;
    notifyListeners();
    await Vibration.vibrate(duration: 50);
  }
}