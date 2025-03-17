
class KiosqueData {
  final String? id;
  final String? nom;
  final String? quartier;
  final String? typeLigne;

  KiosqueData({
    this.id,
    this.nom,
    this.quartier,
    this.typeLigne
  });

  // Factory method to create an instance from a JSON map
  factory KiosqueData.fromJson(Map<String, dynamic> json) {
    return KiosqueData(
      id: json['id'],
      nom: json['nom'],
      quartier: json['quartier'],
      typeLigne: json['type_ligne']
    );
  }

  // Method to convert an instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'quartier': quartier,
      'type_ligne_id': typeLigne
    };
  }
}
