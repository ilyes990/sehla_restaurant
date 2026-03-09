class Resto {
  final int id;
  final String nom;
  final String tel;
  final String email;

  Resto({
    required this.id,
    required this.nom,
    required this.tel,
    required this.email,
  });

  factory Resto.fromJson(Map<String, dynamic> json) {
    return Resto(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nom: json['nom']?.toString() ?? '',
      tel: json['tel']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'tel': tel,
      'email': email,
    };
  }
}
