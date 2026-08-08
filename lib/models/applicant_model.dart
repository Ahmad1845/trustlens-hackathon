class ApplicantModel {
  final String? id;
  final String? createdAt;
  final String name;
  final String cnic;
  final double income;
  final String employmentType;
  final String purpose;
  final double expectedVolume;
  final String city;
  final String? riskLevel;
  final double? confidenceScore;
  final String? reasoning;
  final bool? eddRecommended;
  final String status;

  ApplicantModel({
    this.id,
    this.createdAt,
    required this.name,
    required this.cnic,
    required this.income,
    required this.employmentType,
    required this.purpose,
    required this.expectedVolume,
    required this.city,
    this.riskLevel,
    this.confidenceScore,
    this.reasoning,
    this.eddRecommended = false,
    this.status = 'pending',
  });

  factory ApplicantModel.fromJson(Map<String, dynamic> json) {
    return ApplicantModel(
      id: json['id'] as String?,
      createdAt: json['created_at'] as String?,
      name: json['name'] as String,
      cnic: json['cnic'] as String,
      income: (json['income'] as num).toDouble(),
      employmentType: json['employment_type'] as String,
      purpose: json['purpose'] as String,
      expectedVolume: (json['expected_volume'] as num).toDouble(),
      city: json['city'] as String,
      riskLevel: json['risk_level'] as String?,
      confidenceScore: json['confidence_score'] != null ? (json['confidence_score'] as num).toDouble() : null,
      reasoning: json['reasoning'] as String?,
      eddRecommended: json['edd_recommended'] as bool?,
      status: json['status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      'name': name,
      'cnic': cnic,
      'income': income,
      'employment_type': employmentType,
      'purpose': purpose,
      'expected_volume': expectedVolume,
      'city': city,
      if (riskLevel != null) 'risk_level': riskLevel,
      if (confidenceScore != null) 'confidence_score': confidenceScore,
      if (reasoning != null) 'reasoning': reasoning,
      if (eddRecommended != null) 'edd_recommended': eddRecommended,
      'status': status,
    };
  }

  ApplicantModel copyWith({
    String? id,
    String? createdAt,
    String? name,
    String? cnic,
    double? income,
    String? employmentType,
    String? purpose,
    double? expectedVolume,
    String? city,
    String? riskLevel,
    double? confidenceScore,
    String? reasoning,
    bool? eddRecommended,
    String? status,
  }) {
    return ApplicantModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      name: name ?? this.name,
      cnic: cnic ?? this.cnic,
      income: income ?? this.income,
      employmentType: employmentType ?? this.employmentType,
      purpose: purpose ?? this.purpose,
      expectedVolume: expectedVolume ?? this.expectedVolume,
      city: city ?? this.city,
      riskLevel: riskLevel ?? this.riskLevel,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      reasoning: reasoning ?? this.reasoning,
      eddRecommended: eddRecommended ?? this.eddRecommended,
      status: status ?? this.status,
    );
  }
}
