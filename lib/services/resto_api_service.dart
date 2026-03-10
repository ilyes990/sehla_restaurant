import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/commande_model.dart';
import '../models/plat_model.dart';
import '../models/resto_model.dart';

class RestoApiService {
  static const String _baseUrl = 'https://sahladelivery.com/resto';

  /// The single source-of-truth URL for all plats operations.
  static const String _platsUrl = 'https://sahladelivery.com/les_plats';

  // ── Auth ─────────────────────────────────────────────────────────────────────

  /// POST /resto_api.php — Register a new restaurant
  Future<Map<String, dynamic>> registerResto({
    required String nom,
    required String tel,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/resto_api.php');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'tel': tel,
        'email': email,
        'password': password,
      }),
    );
    return _handleResponse(response);
  }

  /// POST /resto_api.php?action=login — Login an existing restaurant
  Future<Resto> loginResto({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/resto_api.php?action=login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      // The API nests the restaurant data inside a "restaurant" key
      final restoData = json['restaurant'] as Map<String, dynamic>?;
      if (restoData != null) {
        return Resto.fromJson(restoData);
      }
      // Fallback: try to parse the root object directly
      return Resto.fromJson(json);
    } else {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(json['message'] ?? 'Erreur de connexion');
    }
  }

  // ── Plats ─────────────────────────────────────────────────────────────────────

  /// GET /les_plats/api_plats.php — Fetch ALL plats from the backend.
  /// Filtering by restaurant is done in the ViewModel (fetchMyPlats).
  Future<List<Plat>> fetchAllPlats() async {
    final uri = Uri.parse('$_platsUrl/api_plats.php');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .map((e) => Plat.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } else {
      throw Exception('Erreur lors du chargement des plats');
    }
  }

  /// POST /les_plats/api_plats.php — Create a new plat
  Future<Map<String, dynamic>> createPlat({
    required String nom,
    required double prix,
    required int idResto,
  }) async {
    final uri = Uri.parse('$_platsUrl/api_plats.php');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prix': prix,
        'id_resto': idResto,
      }),
    );
    return _handleResponse(response);
  }

  /// PUT /les_plats/api_plats.php?id={id} — Update an existing plat
  Future<Map<String, dynamic>> updatePlat({
    required int id,
    required String nom,
    required double prix,
    required int idResto,
  }) async {
    final uri = Uri.parse('$_platsUrl/api_plats.php?id=${id.toString()}');
    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': '${nom.toString()}',
        'prix': '${prix.toString()}',
        'id_resto': '${idResto.toString()}',
      }),
    );
    return _handleResponse(response);
  }

  /// DELETE /les_plats/api_plats.php?id={id} — Delete a plat
  Future<Map<String, dynamic>> deletePlat(int id) async {
    final uri = Uri.parse('$_platsUrl?id=$id');
    final response = await http.delete(uri);
    return _handleResponse(response);
  }

  // ── Commandes ───────────────────────────────────────────────────────────────

  /// GET /les_plats/api_commandes.php?id_resto={id} — Fetch orders for a restaurant
  Future<List<Commande>> fetchCommandes(int idResto) async {
    final uri = Uri.parse('$_platsUrl/api_commandes.php?id_resto=$idResto');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .map((e) => Commande.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } else {
      throw Exception('Erreur lors du chargement des commandes');
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Map<String, dynamic> _handleResponse(http.Response response) {
    final Map<String, dynamic> json =
        jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json;
    }
    throw Exception(json['message'] ?? 'Une erreur est survenue');
  }
}
