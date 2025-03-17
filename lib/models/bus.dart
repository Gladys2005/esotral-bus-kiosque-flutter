class Bus {
  final String? id;
  final String? idSotral;
  final String? immatriculation;
  final String? modele;
  final String? marque;

  Bus({
    this.id,
    this.idSotral,
    this.immatriculation,
    this.modele,
    this.marque,
  });

  // Factory method to create a Bus object from JSON
  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: json['id'] as String,
      idSotral: json['id_sotral'] as String,
      immatriculation: json['immatriculation'] as String,
      modele: json['modele'] as String,
      marque: json['marque'] as String,
    );
  }

  // Method to convert a Bus object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_sotral': idSotral,
      'immatriculation': immatriculation,
      'modele': modele,
      'marque': marque,
    };
  }
}
