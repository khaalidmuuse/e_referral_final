// lib/src/models/healthcare_professional_model.dart
import 'dart:convert';

/// 🩺 Healthcare Professional Model
/// Represents a clinician, nurse, administrator, or technician with
/// extended role-based features and clean JSON serialization.
class HealthcareProfessional {
  final String id;
  final String name;
  final String role;
  final String email;
  final String? phoneNumber;
  final String facilityId;
  final String? department;
  final String? specialization;
  final String? licenseNumber;
  final bool isActive;
  final DateTime? lastActive;
  final int experienceYears;

  /// Optional: advanced attributes for modern systems
  final String? avatarUrl; // profile picture URL
  final List<String>? permissions; // optional custom permissions
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HealthcareProfessional({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.facilityId,
    this.phoneNumber,
    this.department,
    this.specialization,
    this.licenseNumber,
    this.isActive = true,
    this.lastActive,
    this.experienceYears = 0,
    this.avatarUrl,
    this.permissions,
    this.createdAt,
    this.updatedAt,
  });

  /// 🧠 Create instance from JSON map
  factory HealthcareProfessional.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is String) return DateTime.tryParse(value);
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      return null;
    }

    return HealthcareProfessional(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      facilityId: json['facilityId']?.toString() ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      department: json['department'] as String?,
      specialization: json['specialization'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      lastActive: parseDate(json['lastActive']),
      experienceYears: json['experienceYears'] is int
          ? json['experienceYears'] as int
          : int.tryParse(json['experienceYears']?.toString() ?? '0') ?? 0,
      avatarUrl: json['avatarUrl'] as String?,
      permissions: (json['permissions'] as List?)?.map((e) => e.toString()).toList(),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  /// 🔄 Convert to JSON map
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'email': email,
    'facilityId': facilityId,
    'phoneNumber': phoneNumber,
    'department': department,
    'specialization': specialization,
    'licenseNumber': licenseNumber,
    'isActive': isActive,
    'lastActive': lastActive?.toIso8601String(),
    'experienceYears': experienceYears,
    'avatarUrl': avatarUrl,
    'permissions': permissions,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  /// 📦 Convert to JSON string
  String toJsonString() => json.encode(toJson());

  /// 🧩 Create from JSON string
  factory HealthcareProfessional.fromJsonString(String jsonString) =>
      HealthcareProfessional.fromJson(
          json.decode(jsonString) as Map<String, dynamic>);

  /// 🧱 Clone and modify instance safely
  HealthcareProfessional copyWith({
    String? id,
    String? name,
    String? role,
    String? email,
    String? phoneNumber,
    String? facilityId,
    String? department,
    String? specialization,
    String? licenseNumber,
    bool? isActive,
    DateTime? lastActive,
    int? experienceYears,
    String? avatarUrl,
    List<String>? permissions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HealthcareProfessional(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      facilityId: facilityId ?? this.facilityId,
      department: department ?? this.department,
      specialization: specialization ?? this.specialization,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      isActive: isActive ?? this.isActive,
      lastActive: lastActive ?? this.lastActive,
      experienceYears: experienceYears ?? this.experienceYears,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // ---------------------------------------------------------------------------
  // 🔐 ROLE HELPERS
  // ---------------------------------------------------------------------------

  bool hasRole(String roleName) =>
      role.toLowerCase() == roleName.toLowerCase();

  bool get isDoctor => hasRole('doctor') || hasRole('physician');
  bool get isNurse => hasRole('nurse');
  bool get isTechnician =>
      hasRole('technician') || hasRole('lab technician');
  bool get isAdmin => hasRole('admin');
  bool get isReceptionist => hasRole('receptionist');

  /// Optional permission checks (advanced RBAC)
  bool hasPermission(String permission) =>
      (permissions ?? []).contains(permission) || isAdmin;

  /// Determine if user is online
  bool get isOnline {
    if (lastActive == null) return false;
    final diff = DateTime.now().difference(lastActive!);
    return diff.inMinutes < 5 && isActive;
  }

  // ---------------------------------------------------------------------------
  // 🎨 DISPLAY HELPERS
  // ---------------------------------------------------------------------------

  String get roleDisplayName {
    switch (role.toLowerCase()) {
      case 'doctor':
      case 'physician':
        return 'Doctor';
      case 'nurse':
        return 'Nurse';
      case 'technician':
      case 'lab technician':
        return 'Technician';
      case 'admin':
        return 'Administrator';
      case 'receptionist':
        return 'Receptionist';
      default:
        return role.toUpperCase();
    }
  }

  String get roleIcon {
    switch (role.toLowerCase()) {
      case 'doctor':
      case 'physician':
        return '👨‍⚕️';
      case 'nurse':
        return '👩‍⚕️';
      case 'technician':
      case 'lab technician':
        return '🔬';
      case 'admin':
        return '🧑‍💼';
      case 'receptionist':
        return '💼';
      default:
        return '👤';
    }
  }

  String get statusLabel => isActive ? 'Active' : 'Inactive';

  String get lastSeenText {
    if (lastActive == null) return 'Never active';
    final diff = DateTime.now().difference(lastActive!);
    if (diff.inMinutes < 1) return 'Active now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  // ---------------------------------------------------------------------------
  // 🧾 UTILITIES
  // ---------------------------------------------------------------------------

  @override
  String toString() =>
      'HealthcareProfessional(id: $id, name: $name, role: $role, facility: $facilityId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is HealthcareProfessional && id == other.id);

  @override
  int get hashCode => id.hashCode;
}
