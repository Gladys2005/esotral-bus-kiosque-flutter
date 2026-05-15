class ResultatPmt {
  final String identifier;
  final int cause;
  final List<String> rsltIMP;
  final bool rsltNUM;
  final ReliquatPaiement rsltFRD;
  final bool servi;

  ResultatPmt({
    required this.identifier,
    required this.cause,
    required this.rsltIMP,
    required this.rsltNUM,
    required this.rsltFRD,
    required this.servi,
  });

  // Method to convert a Payment instance to JSON
  @override
  String toString() {
    return {
      'identifier': identifier,
      'cause': cause,
      'rsltIMP': rsltIMP.toString(),
      'rsltNUM': rsltNUM.toString(),
      'rsltFRD': rsltFRD.toJson().toString(),
      'servi': servi.toString()
    }.toString();
  }
}

class ReliquatPaiement {
  static const pmtCause_VTEIMP = 1;
  static const pmtCause_VTENUM = 2;
  static const pmtCause_FRAUDE = 3;

  final double montantRestant;
  final double montantARetourner;
  final int paymentID;

  ReliquatPaiement({
    required this.montantRestant,
    required this.montantARetourner,
    required this.paymentID,
  });

  // Factory constructor to create a Payment instance from JSON
  factory ReliquatPaiement.fromJson(Map<String, dynamic> json) {
    return ReliquatPaiement(
      montantRestant: json['montant_restant'] as double,
      montantARetourner: json['montant_a_retourner'] as double,
      paymentID: json['payment_ID'] as int,
    );
  }

  // Method to convert a Payment instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'montant_restant': montantRestant,
      'montant_a_retourner': montantARetourner,
      'payment_ID': paymentID,
    };
  }
}


class InfoAffVente {

  final String clientName;
  final String montant;
  final String nombreTickets;
  final String typeLigne;
  final String nbrUsed;
  final String typeTicket;
  final String moyenPayment;
  final String clientPhone;
  final String clientNumeroPuce;
  final String phonePayeur;

  InfoAffVente({
    required this.clientName,
    required this.montant,
    required this.nombreTickets,
    required this.typeLigne,
    required this.nbrUsed,
    required this.typeTicket,
    required this.moyenPayment,
    required this.clientPhone,
    required this.clientNumeroPuce,
    required this.phonePayeur,
  });

  // Factory constructor to create a Payment instance from JSON
  factory InfoAffVente.fromJson(Map<String, dynamic> json) {
    return InfoAffVente(
        clientName: json['clientName'] as String,
        montant: json['montant'] as String,
        nombreTickets: json['nombreTickets'] as String,
        typeLigne: json['typeLigne'] as String,
        nbrUsed: json['nbrUsed'] as String,
        typeTicket: json['typeTicket'] as String,
        moyenPayment: json['moyenPayment'] as String,
        clientPhone: json['clientPhone'] as String,
        clientNumeroPuce: json['clientNumeroPuce'] as String,
        phonePayeur: json['phonePayeur'] as String
    );
  }

  // Method to convert a Payment instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'clientName': clientName,
      'montant': montant,
      'nombreTickets': nombreTickets,
      'typeLigne': typeLigne,
      'nbrUsed': nbrUsed,
      'typeTicket': typeTicket,
      'moyenPayment': moyenPayment,
      'clientPhone': clientPhone,
      'clientNumeroPuce': clientNumeroPuce,
      'phonePayeur': phonePayeur,
    };
  }
}
