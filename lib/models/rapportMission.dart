class RapportMission {
  final String? nbTicketImpValides;
  final String? nbTicketNumValides;
  final String? nbTicketImpControles;
  final String? nbTicketNumControles;
  final String? nbTicketImpFraude;
  final String? nbTicketNumFraude;

  RapportMission({
    this.nbTicketImpValides,
    this.nbTicketNumValides,
    this.nbTicketImpControles,
    this.nbTicketNumControles,
    this.nbTicketImpFraude,
    this.nbTicketNumFraude,
  });

  /// Convert JSON data to the model
  factory RapportMission.fromJson(Map<String, dynamic> json) {
    return RapportMission(
      nbTicketImpValides: json['nbTicketImpValides'] as String?,
      nbTicketNumValides: json['nbTicketNumValides'] as String?,
      nbTicketImpControles: json['nbTicketImpControles'] as String?,
      nbTicketNumControles: json['nbTicketNumControles'] as String?,
      nbTicketImpFraude: json['nbTicketImpFraude'] as String?,
      nbTicketNumFraude: json['nbTicketNumFraude'] as String?,
    );
  }

  /// Convert the model to JSON
  Map<String, dynamic> toJson() {
    return {
      'nbTicketImpValides': nbTicketImpValides,
      'nbTicketNumValides': nbTicketNumValides,
      'nbTicketImpControles': nbTicketImpControles,
      'nbTicketNumControles': nbTicketNumControles,
      'nbTicketImpFraude': nbTicketImpFraude,
      'nbTicketNumFraude': nbTicketNumFraude,
    };
  }
}



class RapportMissionEspece {
  final String? agentId;
  final String? nbTicketImp;
  final String? totalMontantTicketImp;
  final String? nbTicketNum;
  final String? totalMontantTicketNum;
  final String? nbPaiementFraude;
  final String? totalMontantPaiementFraude;

  RapportMissionEspece({
    this.agentId,
    this.nbTicketImp,
    this.totalMontantTicketImp,
    this.nbTicketNum,
    this.totalMontantTicketNum,
    this.nbPaiementFraude,
    this.totalMontantPaiementFraude,
  });


  factory RapportMissionEspece.fromJson(Map<String, dynamic> json) {
    return RapportMissionEspece(
      agentId: json['agent_id'] as String?,
      nbTicketImp: json['nbTicketImp'] as String?,
      totalMontantTicketImp: json['totalMontantTicketImp'] as String?,
      nbTicketNum: json['nbTicketNum'] as String?,
      totalMontantTicketNum: json['totalMontantTicketNum'] as String?,
      nbPaiementFraude: json['nbPaiementFraude'] as String?,
      totalMontantPaiementFraude: json['totalMontantPaiementFraude'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agent_id': agentId,
      'nbTicketImp': nbTicketImp,
      'totalMontantTicketImp': totalMontantTicketImp,
      'nbTicketNum': nbTicketNum,
      'totalMontantTicketNum': totalMontantTicketNum,
      'nbPaiementFraude': nbPaiementFraude,
      'totalMontantPaiementFraude': totalMontantPaiementFraude,
    };
  }
}

class InfoVenteTicket {
  final String? typeLigne;
  final String? nbTicketImpEspece;
  final String? nbTicketImpFlzmny;
  final String? nbTicketNumEspece;
  final String? nbTicketNumFlztmny;

  InfoVenteTicket({
    this.typeLigne,
    this.nbTicketImpEspece,
    this.nbTicketImpFlzmny,
    this.nbTicketNumEspece,
    this.nbTicketNumFlztmny,
  });

  factory InfoVenteTicket.fromJson(Map<String, dynamic> json) {
    return InfoVenteTicket(
      typeLigne: json['type_ligne'] as String?,
      nbTicketImpEspece: json['nbTicketImp_espece'] as String?,
      nbTicketImpFlzmny: json['nbTicketImp_flzmny'] as String?,
      nbTicketNumEspece: json['nbTicketNum_espece'] as String?,
      nbTicketNumFlztmny: json['nbTicketNum_flztmny'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type_ligne': typeLigne,
      'nbTicketImp_espece': nbTicketImpEspece,
      'nbTicketImp_flzmny': nbTicketImpFlzmny,
      'nbTicketNum_espece': nbTicketNumEspece,
      'nbTicketNum_flztmny': nbTicketNumFlztmny,
      };
    }
  }

