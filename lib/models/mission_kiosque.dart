

class MissionKiosque {
  final String? id;
  final String? kiosquierId;
  final String? kiosqueId;
  final String? kiosqueNom;
  final String? kiosqueQuartier;
  final String? kiosqueLocation;
  final String? dateDebutPrevue;
  final String? nbJours;
  final String? hrDeb;
  final String? hrFin;
  final String? missionKiosqueId;
  final String? suspendue;
  final String? annulation;

  MissionKiosque({
    this.id,
    this.kiosquierId,
    this.kiosqueId,
    this.kiosqueNom,
    this.kiosqueQuartier,
    this.kiosqueLocation,
    this.dateDebutPrevue,
    this.nbJours,
    this.hrDeb,
    this.hrFin,
    this.missionKiosqueId,
    this.suspendue,
    this.annulation
  });

  // Factory method to create a MissionKiosque object from JSON
  factory MissionKiosque.fromJson(Map<String, dynamic> json) {
    return MissionKiosque(
      id: json['id'] as String,
      kiosqueId: json['kiosque_id'] as String,
      kiosquierId: json['kiosquier_id'] as String,
      kiosqueNom: json['kiosque_nom'] as String,
      kiosqueQuartier: json['kiosque_quartier'] as String,
      kiosqueLocation: json['kiosque_location'] as String,
      dateDebutPrevue: json['date_debut_prevue'] as String,
      nbJours: json['nb_jours'] as String,
      hrDeb: json['hr_deb'] as String,
      hrFin: json['hr_fin'] as String,
      missionKiosqueId: json['mission_kiosque_id'] as String, 
      suspendue: json['suspendue'] as String,
      annulation: json['annulation'] as String
    );
  }

  // Method to convert a MissionKiosque object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kiosque_id': kiosqueId,
      'kiosquier_id': kiosquierId,
      'kiosque_nom': kiosqueNom,
      'kiosque_quartier': kiosqueQuartier,
      'kiosque_location': kiosqueLocation,
      'date_debut_prevue': dateDebutPrevue,
      'nb_jours': nbJours,
      'hr_deb': hrDeb,
      'hr_fin': hrFin,
      'mission_kiosque_id': missionKiosqueId,
      'suspendue': suspendue,
      'annulation': annulation
    };
  }

  static String? formatDate(String? dateString) {
    if (dateString == null || dateString.length != 14) return dateString;

    // Insert hyphens and colons at the specified positions
    return '${dateString.substring(0, 4)}-${dateString.substring(4, 6)}-${dateString.substring(6, 8)} ';
  }

  static String? formatHour(String? hourString) {
    if (hourString == null || hourString.length !=14) return hourString;

    // Insert hyphens and colons at the specified positions
    return 
        '${hourString.substring(8, 10)}:${hourString.substring(10, 12)}:${hourString.substring(12, 14)}';
  }
}
