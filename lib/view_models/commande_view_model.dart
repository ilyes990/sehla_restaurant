import 'package:flutter/foundation.dart';
import '../models/commande_model.dart';
import '../services/resto_api_service.dart';

enum CommandeState { idle, loading, success, error }

class CommandeViewModel extends ChangeNotifier {
  final RestoApiService _apiService;

  CommandeViewModel({required RestoApiService apiService})
      : _apiService = apiService;

  List<Commande> _commandes = [];
  CommandeState _state = CommandeState.idle;
  String? _errorMessage;

  List<Commande> get commandes => List.unmodifiable(_commandes);
  CommandeState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == CommandeState.loading;

  void _setLoading() {
    _state = CommandeState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _state = CommandeState.error;
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess() {
    _state = CommandeState.success;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchCommandes(int idResto) async {
    _setLoading();
    try {
      _commandes = await _apiService.fetchCommandes(idResto);
      _setSuccess();
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}
