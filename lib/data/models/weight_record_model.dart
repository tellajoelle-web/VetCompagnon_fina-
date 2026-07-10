class WeightRecordedBy {
  final String id;
  final String fullName;
  final String role;

  const WeightRecordedBy({
    required this.id,
    required this.fullName,
    required this.role,
  });

  factory WeightRecordedBy.fromJson(Map<String, dynamic> json) {
    return WeightRecordedBy(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ??
          json['fullName']?.toString() ??
          '',
      role: json['role']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'role': role,
      };
}

class WeightRecord {
  final String id;
  final double weight;
  final String date;
  final WeightRecordedBy? recordedBy;

  const WeightRecord({
    required this.id,
    required this.weight,
    required this.date,
    this.recordedBy,
  });

  factory WeightRecord.fromJson(Map<String, dynamic> json) {
    return WeightRecord(
      id: json['id']?.toString() ?? '',
      weight: _parseDouble(json['weight']) ?? 0.0,
      date: json['date']?.toString() ?? '',
      recordedBy: json['recorded_by'] is Map<String, dynamic>
          ? WeightRecordedBy.fromJson(
              json['recorded_by'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'weight': weight,
        'date': date,
        if (recordedBy != null) 'recorded_by': recordedBy!.toJson(),
      };

  WeightRecord copyWith({
    String? id,
    double? weight,
    String? date,
    WeightRecordedBy? recordedBy,
  }) {
    return WeightRecord(
      id: id ?? this.id,
      weight: weight ?? this.weight,
      date: date ?? this.date,
      recordedBy: recordedBy ?? this.recordedBy,
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
