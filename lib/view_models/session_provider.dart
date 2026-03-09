import 'package:flutter/foundation.dart';
import '../models/resto_model.dart';

/// Holds the currently authenticated restaurant session.
class SessionProvider extends ChangeNotifier {
  Resto? _currentResto;

  Resto? get currentResto => _currentResto;

  int? get restoId => _currentResto?.id;

  bool get isLoggedIn => _currentResto != null;

  void setSession(Resto resto) {
    _currentResto = resto;
    notifyListeners();
  }

  void clearSession() {
    _currentResto = null;
    notifyListeners();
  }
}
