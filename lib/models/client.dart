class Client {
  final String? id;
  final String? nom;
  final String? prenoms;
  final String? tagId;
  final String? numeroPuce;
  final String? numeroPhone;
  final String? numeroCarteEtudiant;
  final String? anneeAcademique;
  final String? dateExpiration;
  final String? status;

  Client({
    this.id,
    this.nom,
    this.prenoms,
    this.tagId,
    this.numeroPuce,
    this.numeroPhone,
    this.numeroCarteEtudiant,
    this.anneeAcademique,
    this.dateExpiration,
    this.status
  });

  // Factory method to create an instance from a JSON map
  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      nom: json['nom'],
      prenoms: json['prenoms'],
      tagId: json['tag_id'],
      numeroPuce: json['numero_puce'],
      numeroPhone: json['numero_phone'],
      numeroCarteEtudiant: json['numero_carte_etudiant'],
      anneeAcademique: json['annee_academique'],
      dateExpiration: formatDate(json['date_expiration']),
      status: json['status']
    );
  }

  // Method to convert an instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenoms': prenoms,
      'tag_id': tagId,
      'numero_puce': numeroPuce,
      'numero_phone': numeroPhone,
      'numero_carte_etudiant': numeroCarteEtudiant,
      'annee_academique': anneeAcademique,
      'date_expiration': dateExpiration,
      'status': status
    };
  }

  static String? formatDate(String? dateString) {
    if (dateString == null || dateString.length < 10) return dateString;

    // Prendre les 10 premiers caractères et les formater sous la forme "____/__/__"
    return '${dateString.substring(0, 4)}/${dateString.substring(4, 6)}/${dateString.substring(6, 8)}';
  }
}
