// lib/src/models/facility_model.dart
import 'dart:convert';

/// Represents a healthcare facility (hospital, clinic, lab, etc.)
class Facility {
  final String id;
  final String name;
  final String type;
  final String location;
  final String? contactNumber;
  final String? email;
  final String status;
  final int? bedCount;
  final double? capacityUtilization;
  final List<String> departments;
  final List<String> services;
  final String? notes;
  final List<String>? attachments;
  final List<Map<String, dynamic>>? history; // <-- added
  final DateTime createdAt;
  final DateTime lastUpdated;

  Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    this.contactNumber,
    this.email,
    this.status = 'open',
    this.bedCount,
    this.capacityUtilization,
    this.departments = const [],
    this.services = const [],
    this.notes,
    this.attachments,
    this.history,
    DateTime? createdAt,
    DateTime? lastUpdated,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastUpdated = lastUpdated ?? DateTime.now();

  Facility copyWith({
    String? id,
    String? name,
    String? type,
    String? location,
    String? contactNumber,
    String? email,
    String? status,
    int? bedCount,
    double? capacityUtilization,
    List<String>? departments,
    List<String>? services,
    String? notes,
    List<String>? attachments,
    List<Map<String, dynamic>>? history,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) {
    return Facility(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      location: location ?? this.location,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      status: status ?? this.status,
      bedCount: bedCount ?? this.bedCount,
      capacityUtilization: capacityUtilization ?? this.capacityUtilization,
      departments: departments ?? List.from(this.departments),
      services: services ?? List.from(this.services),
      notes: notes ?? this.notes,
      attachments: attachments ??
          (this.attachments == null ? null : List.from(this.attachments!)),
      history: history ??
          (this.history == null
              ? null
              : this.history!.map((e) => Map<String, dynamic>.from(e)).toList()),
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }

  bool get isOpen => status.toLowerCase() == 'open';

  int? get utilizationPercent =>
      capacityUtilization == null ? null : (capacityUtilization! * 100).round();

  bool validateBasic() {
    return id.isNotEmpty &&
        name.trim().isNotEmpty &&
        type.trim().isNotEmpty &&
        location.trim().isNotEmpty;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'location': location,
      'contactNumber': contactNumber,
      'email': email,
      'status': status,
      'bedCount': bedCount,
      'capacityUtilization': capacityUtilization,
      'departments': departments,
      'services': services,
      'notes': notes,
      'attachments': attachments,
      // store history as JSON-serializable list (maps)
      'history': history,
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  static List<Map<String, dynamic>>? _parseHistory(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
              .toList();
        }
        return null;
      } catch (_) {
        return null;
      }
    }
    if (raw is List) {
      return raw
          .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
          .toList();
    }
    return null;
  }

  factory Facility.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    return Facility(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? 'unknown',
      location: json['location']?.toString() ?? '',
      contactNumber: json['contactNumber'] as String?,
      email: json['email'] as String?,
      status: json['status']?.toString() ?? 'open',
      bedCount: json['bedCount'] is int
          ? json['bedCount'] as int
          : (json['bedCount'] != null ? int.tryParse(json['bedCount'].toString()) : null),
      capacityUtilization: json['capacityUtilization'] is num
          ? (json['capacityUtilization'] as num).toDouble()
          : (json['capacityUtilization'] != null
          ? double.tryParse(json['capacityUtilization'].toString())
          : null),
      departments: (json['departments'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      services: (json['services'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      notes: json['notes'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      history: _parseHistory(json['history']),
      createdAt: parseDate(json['createdAt']) ?? DateTime.now(),
      lastUpdated: parseDate(json['lastUpdated']) ?? DateTime.now(),
    );
  }

  factory Facility.fromJsonString(String jsonString) =>
      Facility.fromJson(json.decode(jsonString) as Map<String, dynamic>);

  String toJsonString() => json.encode(toJson());

  @override
  String toString() =>
      'Facility(id: $id, name: $name, type: $type, location: $location)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Facility) return false;
    return id == other.id &&
        name == other.name &&
        type == other.type &&
        location == other.location;
  }

  @override
  int get hashCode => Object.hash(id, name, type, location);
}
