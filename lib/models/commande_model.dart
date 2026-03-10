class Commande {
  final CustomerInfo customer;
  final RestoInfo resto;
  final double prixTotal;
  final List<CommandePlat> plats;

  Commande({
    required this.customer,
    required this.resto,
    required this.prixTotal,
    required this.plats,
  });

  factory Commande.fromJson(Map<String, dynamic> json) {
    return Commande(
      customer: CustomerInfo.fromJson(json['info_customer'] ?? {}),
      resto: RestoInfo.fromJson(json['info_resto'] ?? {}),
      prixTotal:
          double.tryParse(json['prix_commande_totale']?.toString() ?? '0') ??
              0.0,
      plats: (json['les_plats'] as List? ?? [])
          .map((e) => CommandePlat.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CustomerInfo {
  final int id;
  final String nom;
  final String tel;
  final String location;

  CustomerInfo({
    required this.id,
    required this.nom,
    required this.tel,
    required this.location,
  });

  factory CustomerInfo.fromJson(Map<String, dynamic> json) {
    return CustomerInfo(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nom: json['nom']?.toString() ?? '',
      tel: json['tel']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
    );
  }
}

class RestoInfo {
  final int id;
  final String nom;
  final String tel;
  final String adresse;

  RestoInfo({
    required this.id,
    required this.nom,
    required this.tel,
    required this.adresse,
  });

  factory RestoInfo.fromJson(Map<String, dynamic> json) {
    return RestoInfo(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nom: json['nom']?.toString() ?? '',
      tel: json['tel']?.toString() ?? '',
      adresse: json['adresse']?.toString() ?? '',
    );
  }
}

class CommandePlat {
  final int id;
  final String nom;
  final int quantite;
  final double prix;
  final String note;

  CommandePlat({
    required this.id,
    required this.nom,
    required this.quantite,
    required this.prix,
    required this.note,
  });

  factory CommandePlat.fromJson(Map<String, dynamic> json) {
    return CommandePlat(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nom: json['nom']?.toString() ?? '',
      quantite: int.tryParse(json['quantite']?.toString() ?? '0') ?? 0,
      prix: double.tryParse(json['prix']?.toString() ?? '0') ?? 0.0,
      note: json['note']?.toString() ?? '',
    );
  }
}
