
class Participant {
  final String? idConducteur;
  final String? idControleur;
  final String? idBilletiste;

  Participant({
    this.idConducteur,
    this.idControleur,
    this.idBilletiste,
  });

  // Factory method to create an instance from a JSON map
  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      idConducteur: json['id_conducteur'] ?? '',
      idControleur: json['id_controleur'] ?? '',
      idBilletiste: json['id_billetiste'] ?? '',
    );
  }

  // Method to convert an instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id_conducteur': idConducteur,
      'id_controleur': idControleur,
      'id_billetiste': idBilletiste,
    };
  }
}
