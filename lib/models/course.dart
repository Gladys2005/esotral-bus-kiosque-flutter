
class Course {
  final String? id;
  final String? missionBusDetailId;
  final String? numeroCourse;
  final String? heureDebut;
  final String? heureFin;
  final String? pointDep;
  final String? pointArr;
  final String? suspendue;
  final String? annulation;

  Course({
    this.id,
    this.missionBusDetailId,
    this.numeroCourse,
    this.heureDebut,
    this.heureFin,
    this.pointDep,
    this.pointArr,
    this.suspendue,
    this.annulation,
  });

  // Factory method to create an instance from a JSON map
  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] ?? '',
      missionBusDetailId: json['mission_bus_detail_id'] ?? '',
      numeroCourse: json['numero_course'] ?? '',
      heureDebut: json['heure_debut'] ?? '',
      heureFin: json['heure_fin'] ?? '',
      pointDep: json['point_Dep'] ?? '',
      pointArr: json['point_Arr'] ?? '',
      suspendue: json['suspendue'] ?? '',
      annulation: json['annulation'] ?? '',
    );
  }

  // Method to convert an instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mission_bus_detail_id': missionBusDetailId,
      'numero_course': numeroCourse,
      'heure_debut': heureDebut,
      'heure_fin': heureFin,
      'point_Dep': pointDep,
      'point_Arr': pointArr,
      'suspendue': suspendue,
      'annulation': annulation,
    };
  }
}
