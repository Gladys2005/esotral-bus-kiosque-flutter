class PuceData {
  final String? id;
  final String? tagIdPuce;
  final String? numeroPuce;
  final String? numeroPhone;
  final bool? status;


  PuceData({
    this.id,
    this.tagIdPuce,
    this.numeroPuce,
    this.numeroPhone,
    this.status,
  });

  // Factory method to create a PuceData object from JSON
  factory PuceData.fromJson(Map<String, dynamic> json) {
    return PuceData(
      id: json['id'] as String,
      tagIdPuce: json['tag_id_puce'] as String,
      numeroPuce: json['numero_puce'] as String,
      numeroPhone: json['numero_phone'] as String,
      status: json['status'] as bool
    );
  }

  // Method to convert a PuceData object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tag_id_puce': tagIdPuce,
      'numero_puce': numeroPuce,
      'numero_phone': numeroPhone,
      'status': status
    };
  }
}
