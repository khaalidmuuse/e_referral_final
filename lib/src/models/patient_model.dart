class Patient {
  final String id;
  final String fullName;
  final int age;
  final String gender;
  final String? phoneNumber;
  final String? email;
  final String? address;
  final String? emergencyContact;
  final String? emergencyPhone;
  final String? medicalHistory;
  final String? allergies;
  final String? currentMedications;
  final String? bloodType;
  final DateTime? dateOfBirth;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  const Patient({
    required this.id,
    required this.fullName,
    required this.age,
    required this.gender,
    this.phoneNumber,
    this.email,
    this.address,
    this.emergencyContact,
    this.emergencyPhone,
    this.medicalHistory,
    this.allergies,
    this.currentMedications,
    this.bloodType,
    this.dateOfBirth,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  /// Create Patient instance from JSON map
  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    age: json['age'] as int,
    gender: json['gender'] as String,
    phoneNumber: json['phoneNumber'] as String?,
    email: json['email'] as String?,
    address: json['address'] as String?,
    emergencyContact: json['emergencyContact'] as String?,
    emergencyPhone: json['emergencyPhone'] as String?,
    medicalHistory: json['medicalHistory'] as String?,
    allergies: json['allergies'] as String?,
    currentMedications: json['currentMedications'] as String?,
    bloodType: json['bloodType'] as String?,
    dateOfBirth: json['dateOfBirth'] != null 
        ? DateTime.parse(json['dateOfBirth'] as String)
        : null,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] != null 
        ? DateTime.parse(json['updatedAt'] as String)
        : null,
    isActive: json['isActive'] as bool? ?? true,
  );

  /// Convert Patient instance to JSON map
  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'age': age,
    'gender': gender,
    'phoneNumber': phoneNumber,
    'email': email,
    'address': address,
    'emergencyContact': emergencyContact,
    'emergencyPhone': emergencyPhone,
    'medicalHistory': medicalHistory,
    'allergies': allergies,
    'currentMedications': currentMedications,
    'bloodType': bloodType,
    'dateOfBirth': dateOfBirth?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'isActive': isActive,
  };

  /// Create a copy of this Patient with updated fields
  Patient copyWith({
    String? id,
    String? fullName,
    int? age,
    String? gender,
    String? phoneNumber,
    String? email,
    String? address,
    String? emergencyContact,
    String? emergencyPhone,
    String? medicalHistory,
    String? allergies,
    String? currentMedications,
    String? bloodType,
    DateTime? dateOfBirth,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) => Patient(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    age: age ?? this.age,
    gender: gender ?? this.gender,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    email: email ?? this.email,
    address: address ?? this.address,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    emergencyPhone: emergencyPhone ?? this.emergencyPhone,
    medicalHistory: medicalHistory ?? this.medicalHistory,
    allergies: allergies ?? this.allergies,
    currentMedications: currentMedications ?? this.currentMedications,
    bloodType: bloodType ?? this.bloodType,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isActive: isActive ?? this.isActive,
  );

  /// Get patient's initials
  String get initials {
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return fullName[0].toUpperCase();
  }

  /// Get age group
  String get ageGroup {
    if (age < 18) return 'Pediatric';
    if (age < 65) return 'Adult';
    return 'Senior';
  }

  /// Check if patient has allergies
  bool get hasAllergies => allergies != null && allergies!.isNotEmpty;

  /// Check if patient has medical history
  bool get hasMedicalHistory => medicalHistory != null && medicalHistory!.isNotEmpty;

  /// Get display name for gender
  String get genderDisplayName {
    switch (gender.toLowerCase()) {
      case 'm':
      case 'male':
        return 'Male';
      case 'f':
      case 'female':
        return 'Female';
      case 'o':
      case 'other':
        return 'Other';
      default:
        return gender;
    }
  }

  @override
  String toString() => 'Patient(id: $id, fullName: $fullName, age: $age)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Patient && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
