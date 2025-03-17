class AcademicYear {
  final String beginYear;
  final String endYear;

  AcademicYear({required this.beginYear, required this.endYear});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcademicYear &&
          runtimeType == other.runtimeType &&
          beginYear == other.beginYear &&
          endYear == other.endYear;

  @override
  int get hashCode => beginYear.hashCode ^ endYear.hashCode;

  @override
  String toString() => "$beginYear - $endYear"; // For better debugging.
}
