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
    return Plat(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nom: json['nom']?.toString() ?? '',
      prix: double.tryParse(json['prix']?.toString() ?? '0') ?? 0.0,
      idResto: int.tryParse(json['id_resto']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prix': prix,
      'id_resto': idResto,
    };
  }
}
