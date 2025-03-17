class User {
  final int? id;
  final String? idSotral;
  final String? nom;
  final String? prenoms;
  final String? login;
  final String? type;
  final String? puce;

  User({
    this.id,
    this.idSotral,
    this.nom,
    this.prenoms,
    this.login,
    this.type,
    this.puce,
  });

  // Factory method to create a User object from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      idSotral: json['id_sotral'] as String,
      nom: json['nom'] as String,
      prenoms: json['prenoms'] as String,
      login: json['login'] as String,
      type: json['type'] as String,
      puce: json['puce'] as String,
    );
  }

  // Method to convert a User object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_sotral': idSotral,
      'nom': nom,
      'prenoms': prenoms,
      'login': login,
      'type': type,
      'puce': puce,
    };
  }
}
