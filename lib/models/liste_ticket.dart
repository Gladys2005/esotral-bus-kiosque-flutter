class ScanDetails {
  final String? id;
  final String? dateheureScan;
  final String? codeQr;
  final String? tagId;
  final String? numeroPhone;
  final String? numeroPuce;
  final String? nom;
  final String? prenoms;

  ScanDetails({
    this.id,
    this.dateheureScan,
    this.codeQr,
    this.tagId,
    this.numeroPhone,
    this.numeroPuce,
    this.nom,
    this.prenoms,
  });

  /// Factory method to create an instance from a JSON object
  factory ScanDetails.fromJson(Map<String, dynamic> json) {
    return ScanDetails(
      id: json['id'] as String?,
      dateheureScan: json['dateheure_scan'] as String?,
      codeQr: json['code_qr'] as String?,
      tagId: json['tag_id'] as String?,
      numeroPhone: json['numero_phone'] as String?,
      numeroPuce: json['numero_puce'] as String?,
      nom: json['nom'] as String?,
      prenoms: json['prenoms'] as String?,
    );
  }

  /// Converts the instance to a JSON object
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateheure_scan': dateheureScan,
      'code_qr': codeQr,
      'tag_id': tagId,
      'numero_phone': numeroPhone,
      'numero_puce': numeroPuce,
      'nom': nom,
      'prenoms': prenoms,
    };
  }
}
