class Reclamation {
  final String? identifier;
  final String? numeroPhone;
  final double? montant;
  final DateTime? dateheure;
  final DateTime? dateheureSOS;
  final DateTime? dateHeureVerification;
  final String? typeAction;
  final String? typeLigne;
  final int? nombreTickets;

  Reclamation({
    this.identifier,
    this.numeroPhone,
    this.montant,
    this.dateheure,
    this.dateheureSOS,
    this.dateHeureVerification,
    this.typeAction,
    this.typeLigne,
    this.nombreTickets,
  });

  // Factory constructor to create a Reclamation instance from JSON
  factory Reclamation.fromJson(Map<String, dynamic> json) {
    return Reclamation(
      identifier: json['identifier'] as String?,
      numeroPhone: json['numero_phone'] as String?,
      montant: (json['montant'] as num?)?.toDouble(),
      dateheure: json['dateheure'] != null
          ? DateTime.parse(json['dateheure'])
          : null,
      dateheureSOS: json['dateheure_SOS'] != null
          ? DateTime.parse(json['dateheure_SOS'])
          : null,
      dateHeureVerification: json['date_heure_verification'] != null
          ? DateTime.parse(json['date_heure_verification'])
          : null,
      typeAction: json['type_action'] as String?,
      typeLigne: json['type_ligne'] as String?,
      nombreTickets: json['nombre_tickets'] as int?,
    );
  }

  // Method to convert a Reclamation instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'numero_phone': numeroPhone,
      'montant': montant,
      'dateheure': dateheure?.toIso8601String(),
      'dateheure_SOS': dateheureSOS?.toIso8601String(),
      'date_heure_verification': dateHeureVerification?.toIso8601String(),
      'type_action': typeAction,
      'type_ligne': typeLigne,
      'nombre_tickets': nombreTickets,
    };
  }
}
