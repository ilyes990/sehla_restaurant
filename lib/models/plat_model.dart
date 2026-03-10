class Plat {
  final int id;
  final String nom;
  final double prix;
  final int idResto;

  Plat({
    required this.id,
    required this.nom,
    required this.prix,
    required this.idResto,
  });

  factory Plat.fromJson(Map<String, dynamic> json) {
    // Robust parsing for ID, prioritizing 'id' as per user feedback
    final int parsedId = int.tryParse(json['id']?.toString() ?? '') ??
        int.tryParse(json['idplats']?.toString() ?? '') ??
        int.tryParse(json['id_plats']?.toString() ?? '') ??
        0;

    // Robust parsing for Resto ID
    final int parsedRestoId =
        int.tryParse(json['id_resto']?.toString() ?? '') ??
            int.tryParse(json['id_restaurant'] ?? '') ??
            int.tryParse(json['idResto'] ?? '') ??
            0;

    return Plat(
      id: parsedId,
      nom: json['nom']?.toString() ?? '',
      prix: double.tryParse(json['prix']?.toString() ?? '0') ?? 0.0,
      idResto: parsedRestoId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idplats':
          id, // Keep idplats for backward compatibility if needed in API calls
      'nom': nom,
      'prix': prix,
      'id_resto': idResto,
    };
  }
}
