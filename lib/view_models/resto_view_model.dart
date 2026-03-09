import 'package:flutter/foundation.dart';
import '../services/resto_api_service.dart';
import '../models/resto_model.dart';
import 'session_provider.dart';

enum AuthState { idle, loading, success, error }

class RestoViewModel extends ChangeNotifier {
  final RestoApiService _apiService;
  final SessionProvider _sessionProvider;

  RestoViewModel({
    required RestoApiService apiService,
    required SessionProvider sessionProvider,
  })  : _apiService = apiService,
        _sessionProvider = sessionProvider;

  AuthState _state = AuthState.idle;
  String? _errorMessage;

  AuthState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == AuthState.loading;

  void _setLoading() {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _state = AuthState.error;
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess() {
    _state = AuthState.success;
    _errorMessage = null;
    notifyListeners();
  }

  void reset() {
    _state = AuthState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Login ────────────────────────────────────────────────────────────────────

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading();
    try {
      final Resto resto = await _apiService.loginResto(
        email: email,
        password: password,
      );
      _sessionProvider.setSession(resto);
      _setSuccess();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  // ── Register ─────────────────────────────────────────────────────────────────

  Future<bool> register({
    required String nom,
    required String tel,
    required String email,
    required String password,
  }) async {
    _setLoading();
    try {
      final result = await _apiService.registerResto(
        nom: nom,
        tel: tel,
        email: email,
        password: password,
      );

      // After a successful registration we try to auto-login so the session is
      // populated and the user lands on the Dashboard.
      final Resto resto = await _apiService.loginResto(
        email: email,
        password: password,
      );
      _sessionProvider.setSession(resto);
      _setSuccess();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────────

  void logout() {
    _sessionProvider.clearSession();
    reset();
  }
}
