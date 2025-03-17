class Payment {
  final String? identifier;
  final double? montant;
  final String? numeroPhone;
  final DateTime? dateHeure;
  final String? typeAction;
  final String? typeLigne;
  final int? nombreTickets;

  Payment({
    this.identifier,
    this.montant,
    this.numeroPhone,
    this.dateHeure,
    this.typeAction,
    this.typeLigne,
    this.nombreTickets,
  });

  // Factory constructor to create a Payment instance from JSON
  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      identifier: json['identifier'] as String?,
      montant: (json['montant'] as num?)?.toDouble(),
      numeroPhone: json['numero_phone'] as String?,
      dateHeure: json['date_heure'] != null
          ? DateTime.parse(json['date_heure'])
          : null,
      typeAction: json['type_action'] as String?,
      typeLigne: json['type_ligne'] as String?,
      nombreTickets: json['nombre_tickets'] as int?,
    );
  }

  // Method to convert a Payment instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'montant': montant,
      'numero_phone': numeroPhone,
      'date_heure': dateHeure?.toIso8601String(),
      'type_action': typeAction,
      'type_ligne': typeLigne,
      'nombre_tickets': nombreTickets,
    };
  }
}
