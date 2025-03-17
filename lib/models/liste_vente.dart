class ListeVente {
  final String? venteId;
  final String? dateheureVente;
  final String? tagId;
  final String? nomClient;
  final String? prenomsClient;
  final String? numeroPuce;
  final String? numPhoneClient;
  final String? numClientPayeur;
  final String? nombre;
  final String? typeLigneId;
  final String? typeLigneLibelle;
  final String? modePaiement;
  final String? agentId;
  final String? loginAgent;
  final String? nomAgent;
  final String? prenomsAgent;
  final String? courseId;
  final String? missionKiosqueDetailId;

  ListeVente({
    this.venteId,
    this.dateheureVente,
    this.tagId,
    this.nomClient,
    this.prenomsClient,
    this.numeroPuce,
    this.numPhoneClient,
    this.numClientPayeur,
    this.nombre,
    this.typeLigneId,
    this.typeLigneLibelle,
    this.modePaiement,
    this.agentId,
    this.loginAgent,
    this.nomAgent,
    this.prenomsAgent,
    this.courseId,
    this.missionKiosqueDetailId,
  });

  // Factory method to create an instance from a JSON map
  factory ListeVente.fromJson(Map<String, dynamic> json) {
    return ListeVente(
      venteId: json['vente_id'] as String?,
      dateheureVente: json['dateheure_vente'] as String?,
      tagId: json['tag_id'] as String?,
      nomClient: json['nom_client'] as String?,
      prenomsClient: json['prenoms_client'] as String?,
      numeroPuce: json['numero_puce'] as String?,
      numPhoneClient: json['num_phone_client'] as String?,
      numClientPayeur: json['num_client_payeur'] as String?,
      nombre: json['nombre'] as String?,
      typeLigneId: json['type_ligne_id'] as String?,
      typeLigneLibelle: json['type_ligne_libelle'] as String?,
      modePaiement: json['mode_paiement'] as String?,
      agentId: json['agent_id'] as String?,
      loginAgent: json['login_agent'] as String?,
      nomAgent: json['nom_agent'] as String?,
      prenomsAgent: json['prenoms_agent'] as String?,
      courseId: json['course_id'] as String?,
      missionKiosqueDetailId: json['mission_kiosque_detail_id'] as String?,
    );
  }

  // Method to convert the instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'vente_id': venteId,
      'dateheure_vente': dateheureVente,
      'tag_id': tagId,
      'nom_client': nomClient,
      'prenoms_client': prenomsClient,
      'numero_puce': numeroPuce,
      'num_phone_client': numPhoneClient,
      'num_client_payeur': numClientPayeur,
      'nombre': nombre,
      'type_ligne_id': typeLigneId,
      'type_ligne_libelle': typeLigneLibelle,
      'mode_paiement': modePaiement,
      'agent_id': agentId,
      'login_agent': loginAgent,
      'nom_agent': nomAgent,
      'prenoms_agent': prenomsAgent,
      'course_id': courseId,
      'mission_kiosque_detail_id': missionKiosqueDetailId,
    };
  }
}
