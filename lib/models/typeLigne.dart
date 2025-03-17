class TypeLigne {
  final String id;
  final String libelle;
  final String tarifCourse;
  final String tauxAmende;

  TypeLigne({
    required this.id,
    required this.libelle,
    required this.tarifCourse,
    required this.tauxAmende,
  });

  // Factory constructor to create an instance from JSON
  factory TypeLigne.fromJson(Map<String, dynamic> json) {
    return TypeLigne(
      id: json['id'],
      libelle: json['libelle'],
      tarifCourse: json['tarif_course'],
      tauxAmende: json['taux_amende'],
    );
  }

  // Method to convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'libelle': libelle,
      'tarif_course': tarifCourse,
      'taux_amende': tauxAmende,
    };
  }
}