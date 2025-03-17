class TicketType {
  final String? typeLigneId;
  final String? libelleTypeLigne;
  final String? nbre;

  TicketType({
    this.typeLigneId,
    this.libelleTypeLigne,
    this.nbre,
  });

  // Factory constructor to create a TicketType from JSON
  factory TicketType.fromJson(Map<String, dynamic> json) {
    return TicketType(
      typeLigneId: json['type_ligne_id'],
      libelleTypeLigne: json['libelle_type_ligne'],
      nbre: json['nbre'],
    );
  }

  // Method to convert a TicketType instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'type_ligne_id': typeLigneId,
      'libelle_type_ligne': libelleTypeLigne,
      'nbre': nbre,
    };
  }

  // Static method to parse a list of TicketType from JSON
  static List<TicketType> listFromJson(List<dynamic> jsonList) {
    return jsonList.map((json) => TicketType.fromJson(json)).toList();
  }
}
