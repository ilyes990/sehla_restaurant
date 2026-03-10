import 'package:flutter/foundation.dart';

import '../models/plat_model.dart';
import '../services/resto_api_service.dart';

enum PlatState { idle, loading, success, error }

class PlatViewModel extends ChangeNotifier {
  final RestoApiService _apiService;

  PlatViewModel({required RestoApiService apiService})
      : _apiService = apiService;

  List<Plat> _plats = [];
  PlatState _state = PlatState.idle;
  String? _errorMessage;

  List<Plat> get plats => List.unmodifiable(_plats);
  PlatState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == PlatState.loading;

  void _setLoading() {
    _state = PlatState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _state = PlatState.error;
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess() {
    _state = PlatState.success;
    _errorMessage = null;
    notifyListeners();
  }

  void reset() {
    _state = PlatState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Fetch My Plats ──────────────────────────────────────────────────────────

  /// Fetches ALL plats from the API, then filters client-side to keep only
  /// those belonging to [currentRestoId].
  Future<void> fetchMyPlats(int currentRestoId) async {
    _setLoading();
    try {
      final allPlats = await _apiService.fetchAllPlats();
      _plats =
          allPlats.where((plat) => plat.idResto == currentRestoId).toList();
      _setSuccess();
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // ── Create ───────────────────────────────────────────────────────────────────

  Future<bool> createPlat({
    required String nom,
    required double prix,
    required int idResto,
  }) async {
    _setLoading();
    try {
      await _apiService.createPlat(nom: nom, prix: prix, idResto: idResto);
      // Re-fetch and filter after creation so the list is always up-to-date
      await fetchMyPlats(idResto);
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  // ── Update ───────────────────────────────────────────────────────────────────

  Future<bool> updatePlat({
    required int id,
    required String nom,
    required double prix,
    required int idResto,
  }) async {
    _setLoading();
    try {
      await _apiService.updatePlat(
          id: id, nom: nom, prix: prix, idResto: idResto);
      await fetchMyPlats(idResto);
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  // ── Delete ───────────────────────────────────────────────────────────────────

  Future<bool> deletePlat(int id, int idResto) async {
    _setLoading();
    try {
      await _apiService.deletePlat(id);
      await fetchMyPlats(idResto);
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }
}
