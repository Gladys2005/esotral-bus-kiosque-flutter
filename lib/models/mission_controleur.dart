class MissionControleur {
  final String? missionId;
  final String? statut;
  final String? date;
  final String? heureDepart;
  final String? heureArrivee;
  final String? nomConducteur;
  final String? ligne;
  final String? busImmatriculation;
  final String? idConducteur;
  final String? idLigne;

  MissionControleur({
    this.missionId,
    this.statut,
    this.date,
    this.heureDepart,
    this.heureArrivee,
    this.nomConducteur,
    this.ligne,
    this.busImmatriculation,
    this.idConducteur,
    this.idLigne,
  });

  factory MissionControleur.fromJson(Map<String, dynamic> json) {
    return MissionControleur(
      missionId: json['mission_id'] as String?,
      statut: json['statut'] as String?,
      date: json['date'] as String?,
      heureDepart: json['heure_depart'] as String?,
      heureArrivee: json['heure_arrivee'] as String?,
      nomConducteur: json['nom_conducteur'] as String?,
      ligne: json['ligne'] as String?,
      busImmatriculation: json['bus_immatriculation'] as String?,
      idConducteur: json['id_conducteur'] as String?,
      idLigne: json['id_ligne'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mission_id': missionId,
      'statut': statut,
      'date': date,
      'heure_depart': heureDepart,
      'heure_arrivee': heureArrivee,
      'nom_conducteur': nomConducteur,
      'ligne': ligne,
      'bus_immatriculation': busImmatriculation,
      'id_conducteur': idConducteur,
      'id_ligne': idLigne,
    };
  }
}
