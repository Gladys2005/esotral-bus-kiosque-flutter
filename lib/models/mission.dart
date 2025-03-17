class Mission {
  final String? id;
  final String? missionBusId;
  final String? dateDebutPrevue;
  final String? dateheureFin;
  final String? dateheureDebut;
  final String? idLigne;
  final String? numLigne;
  final String? idPointA;
  final String? villePointA;
  final String? nomPointA;
  final String? typePointA;
  final String? idPointB;
  final String? villePointB;
  final String? nomPointB;
  final String? typePointB;
  final String? typeLigne;
  final String? suspendue;
  final String? annulation;
  final String? conducteur;
  final String? controleur;
  final String? billetiste;
  final String? idParamMissionBus;
  final String? idAnnulation;
  final String? etatMission;
  final String? idAffectation;

  Mission({
    this.id,
    this.missionBusId,
    this.dateDebutPrevue,
    this.dateheureFin,
    this.dateheureDebut,
    this.idLigne,
    this.numLigne,
    this.idPointA,
    this.villePointA,
    this.nomPointA,
    this.typePointA,
    this.idPointB,
    this.villePointB,
    this.nomPointB,
    this.typePointB,
    this.typeLigne,
    this.suspendue,
    this.annulation,
    this.conducteur,
    this.controleur,
    this.billetiste,
    this.idParamMissionBus,
    this.idAnnulation,
    this.etatMission,
    this.idAffectation,
  });

  /// Factory method to create an instance from a JSON map
  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['id'] as String?,
      missionBusId: json['mission_bus_id'] as String?,
      dateDebutPrevue: json['date_debut_prevue'] as String?,
      dateheureFin: json['dateheure_fin'] as String?,
      dateheureDebut: json['dateheure_debut'] as String?,
      idLigne: json['id_ligne'] as String?,
      numLigne: json['num_ligne'] as String?,
      idPointA: json['id_point_A'] as String?,
      villePointA: json['ville_point_A'] as String?,
      nomPointA: json['nom_point_A'] as String?,
      typePointA: json['type_point_A'] as String?,
      idPointB: json['id_point_B'] as String?,
      villePointB: json['ville_point_B'] as String?,
      nomPointB: json['nom_point_B'] as String?,
      typePointB: json['type_point_B'] as String?,
      typeLigne: json['type_ligne'] as String?,
      suspendue: json['suspendue'] as String?,
      annulation: json['annulation'] as String?,
      conducteur: json['conducteur'] as String?,
      controleur: json['controleur'] as String?,
      billetiste: json['billetiste'] as String?,
      idParamMissionBus: json['id_param_mission_bus'] as String?,
      idAnnulation: json['id_annulation'] as String?,
      etatMission: json['etat_mission'] as String?,
      idAffectation: json['id_affectation'] as String?,
    );
  }

  /// Method to convert an instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mission_bus_id': missionBusId,
      'date_debut_prevue': dateDebutPrevue,
      'dateheure_fin': dateheureFin,
      'dateheure_debut': dateheureDebut,
      'id_ligne': idLigne,
      'num_ligne': numLigne,
      'id_point_A': idPointA,
      'ville_point_A': villePointA,
      'nom_point_A': nomPointA,
      'type_point_A': typePointA,
      'id_point_B': idPointB,
      'ville_point_B': villePointB,
      'nom_point_B': nomPointB,
      'type_point_B': typePointB,
      'type_ligne': typeLigne,
      'suspendue': suspendue,
      'annulation': annulation,
      'conducteur': conducteur,
      'controleur': controleur,
      'billetiste': billetiste,
      'id_param_mission_bus': idParamMissionBus,
      'id_annulation': idAnnulation,
      'etat_mission': etatMission,
      'id_affectation': idAffectation,
    };
  }

  /// Utility method to format date strings (YYYYMMDDHHMMSS to readable format)
  static String? formatDate(String? dateString) {
    if (dateString == null || dateString.length != 14) {
      return null; // Return null for invalid inputs
    }
    try {
      return '${dateString.substring(0, 4)}-${dateString.substring(4, 6)}-${dateString.substring(6, 8)} '
          '${dateString.substring(8, 10)}:${dateString.substring(10, 12)}:${dateString.substring(12, 14)}';
    } catch (e) {
      return null; // Return null if formatting fails
    }
  }
}
