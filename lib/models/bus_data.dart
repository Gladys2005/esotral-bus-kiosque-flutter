
class BusData {
  final String? id;
  final String? idBus;
  final String? immatriculation;
  final String? typeBusId;
  final String? marque;
  final String? modele;

  BusData({
    this.id,
    this.idBus,
    this.immatriculation,
    this.typeBusId,
    this.marque,
    this.modele,
  });

  // Factory method to create an instance from a JSON map
  factory BusData.fromJson(Map<String, dynamic> json) {
    return BusData(
      id: json['id'],
      idBus: json['id_bus'],
      immatriculation: json['immatriculation'],
      typeBusId: json['type_bus_id'],
      marque: json['marque'],
      modele: json['modele'],
    );
  }

  // Method to convert an instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_bus': idBus,
      'immatriculation': immatriculation,
      'type_bus_id': typeBusId,
      'marque': marque,
      'modele': modele,
    };
  }
}
