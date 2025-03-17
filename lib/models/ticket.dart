
class Ticket {
  final String? dateheureVente; // Changed to String
  final String? typeLigneId;
  final String? libelleTypeLigne;
  final int? nombre;

  Ticket({
    this.dateheureVente,
    this.typeLigneId,
    this.libelleTypeLigne,
    this.nombre,
  });

  // Factory constructor to create a Ticket instance from JSON
  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      dateheureVente: json['dateheure_vente'], // Keep as a String
      typeLigneId: json['type_ligne_id'],
      libelleTypeLigne: json['libelle_type_ligne'],
      nombre: int.tryParse(json['nombre'] ?? '0') ?? 0,
    );
  }

  // Method to convert a Ticket instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'dateheure_vente': dateheureVente,
      'type_ligne_id': typeLigneId,
      'libelle_type_ligne': libelleTypeLigne,
      'nombre': nombre?.toString() ?? '0',
    };
  }

  // Static function to format the date string if needed
  static String? formatDate(String? dateString) {
    if (dateString == null || dateString.length != 14) return dateString;

    // Insert hyphens and colons at the specified positions
    return '${dateString.substring(0, 4)}-${dateString.substring(4, 6)}-${dateString.substring(6, 8)} '
        '${dateString.substring(8, 10)}:${dateString.substring(10, 12)}:${dateString.substring(12, 14)}';
  }


}
