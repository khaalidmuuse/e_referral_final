// lib/src/models/referral_model.dart
import 'dart:convert';

/// Referral model used across the app.
///
/// - Fields like `isUrgent`, `attachments`, `history` have safe defaults so
///   you can construct Referral(...) without specifying every optional field.
/// - `toJson` / `fromJson` are robust for saving to SQLite / Firestore or simple APIs.
class Referral {
  final String id;
  final String patientId;
  final String patientName;

  // Facilities
  final String fromFacilityId;
  final String fromFacilityName;
  final String toFacilityId;
  final String toFacilityName;

  // Core workflow fields
  final String status; // Pending / Approved / Rejected / InProgress / Completed / Cancelled
  final String? reason;
  final String priority; // low / medium / high / urgent
  final String referralType; // consultation, emergency, surgery, diagnostic, follow_up, etc.

  // Clinical details
  final String? diagnosis;
  final String? treatmentHistory;
  final String? notes;
  final String? symptoms;
  final String? medicationList;
  final String? department;

  // Who referred
  final String referredBy;
  final String referredByRole;

  // Appointment scheduling (optional)
  final DateTime? scheduledDate;
  final String? appointmentNote;

  // Attachments and history
  final List<String> attachments; // file paths or URLs
  final List<Map<String, dynamic>> history; // timeline entries {status, timestamp, updatedBy, note}

  // Flags / meta
  final bool isUrgent;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Referral({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.fromFacilityId,
    required this.fromFacilityName,
    required this.toFacilityId,
    required this.toFacilityName,
    required this.status,
    this.reason,
    this.priority = 'Medium',
    this.referralType = 'consultation',
    this.diagnosis,
    this.treatmentHistory,
    this.notes,
    this.symptoms,
    this.medicationList,
    this.department,
    required this.referredBy,
    required this.referredByRole,
    DateTime? scheduledDate,
    this.appointmentNote,
    List<String>? attachments,
    List<Map<String, dynamic>>? history,
    bool? isUrgent,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : scheduledDate = scheduledDate,
        attachments = attachments ?? <String>[],
        history = history ?? <Map<String, dynamic>>[],
        isUrgent = isUrgent ?? false,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt;

  Referral copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? fromFacilityId,
    String? fromFacilityName,
    String? toFacilityId,
    String? toFacilityName,
    String? status,
    String? reason,
    String? priority,
    String? referralType,
    String? diagnosis,
    String? treatmentHistory,
    String? notes,
    String? symptoms,
    String? medicationList,
    String? department,
    String? referredBy,
    String? referredByRole,
    DateTime? scheduledDate,
    String? appointmentNote,
    List<String>? attachments,
    List<Map<String, dynamic>>? history,
    bool? isUrgent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Referral(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      fromFacilityId: fromFacilityId ?? this.fromFacilityId,
      fromFacilityName: fromFacilityName ?? this.fromFacilityName,
      toFacilityId: toFacilityId ?? this.toFacilityId,
      toFacilityName: toFacilityName ?? this.toFacilityName,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      priority: priority ?? this.priority,
      referralType: referralType ?? this.referralType,
      diagnosis: diagnosis ?? this.diagnosis,
      treatmentHistory: treatmentHistory ?? this.treatmentHistory,
      notes: notes ?? this.notes,
      symptoms: symptoms ?? this.symptoms,
      medicationList: medicationList ?? this.medicationList,
      department: department ?? this.department,
      referredBy: referredBy ?? this.referredBy,
      referredByRole: referredByRole ?? this.referredByRole,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      appointmentNote: appointmentNote ?? this.appointmentNote,
      attachments: attachments ?? List<String>.from(this.attachments),
      history: history ?? List<Map<String, dynamic>>.from(this.history),
      isUrgent: isUrgent ?? this.isUrgent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON-compatible map. Lists / maps are encoded as JSON
  /// where appropriate for storage in SQLite (text column) or APIs.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'fromFacilityId': fromFacilityId,
      'fromFacilityName': fromFacilityName,
      'toFacilityId': toFacilityId,
      'toFacilityName': toFacilityName,
      'status': status,
      'reason': reason,
      'priority': priority,
      'referralType': referralType,
      'diagnosis': diagnosis,
      'treatmentHistory': treatmentHistory,
      'notes': notes,
      'symptoms': symptoms,
      'medicationList': medicationList,
      'department': department,
      'referredBy': referredBy,
      'referredByRole': referredByRole,
      'scheduledDate': scheduledDate?.toIso8601String(),
      'appointmentNote': appointmentNote,
      'attachments': jsonEncode(attachments),
      'history': jsonEncode(history),
      'isUrgent': isUrgent,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create Referral from JSON map. Accepts a flexible mix of types
  /// (strings, lists, already-encoded JSON strings).
  factory Referral.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    List<String> parseAttachments(dynamic data) {
      if (data == null) return <String>[];
      if (data is List) return data.map((e) => e.toString()).toList();
      if (data is String) {
        try {
          final decoded = jsonDecode(data);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
      }
      return <String>[];
    }

    List<Map<String, dynamic>> parseHistory(dynamic data) {
      if (data == null) return <Map<String, dynamic>>[];
      if (data is List) {
        return data.map((e) {
          if (e is Map) return Map<String, dynamic>.from(e as Map);
          return <String, dynamic>{};
        }).toList();
      }
      if (data is String) {
        try {
          final decoded = jsonDecode(data);
          if (decoded is List) {
            return decoded
                .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
                .toList();
          }
        } catch (_) {}
      }
      return <Map<String, dynamic>>[];
    }

    return Referral(
      id: json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      patientName: json['patientName']?.toString() ?? '',
      fromFacilityId: json['fromFacilityId']?.toString() ?? '',
      fromFacilityName: json['fromFacilityName']?.toString() ?? '',
      toFacilityId: json['toFacilityId']?.toString() ?? '',
      toFacilityName: json['toFacilityName']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      reason: json['reason'] as String?,
      priority: json['priority']?.toString() ?? 'Medium',
      referralType: json['referralType']?.toString() ?? 'consultation',
      diagnosis: json['diagnosis'] as String?,
      treatmentHistory: json['treatmentHistory'] as String?,
      notes: json['notes'] as String?,
      symptoms: json['symptoms'] as String?,
      medicationList: json['medicationList'] as String?,
      department: json['department'] as String?,
      referredBy: json['referredBy']?.toString() ?? '',
      referredByRole: json['referredByRole']?.toString() ?? '',
      scheduledDate: parseDate(json['scheduledDate']),
      appointmentNote: json['appointmentNote'] as String?,
      attachments: parseAttachments(json['attachments']),
      history: parseHistory(json['history']),
      isUrgent: json['isUrgent'] == true || (json['isUrgent']?.toString()?.toLowerCase() == 'true'),
      createdAt: parseDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  factory Referral.fromJsonString(String jsonString) =>
      Referral.fromJson(json.decode(jsonString) as Map<String, dynamic>);

  String toJsonString() => json.encode(toJson());

  bool get hasAttachments => attachments.isNotEmpty;

  String get formattedCreatedDate =>
      "${createdAt.day.toString().padLeft(2, '0')}/${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year}";

  @override
  String toString() {
    return 'Referral(id: $id, patient: $patientName, from: $fromFacilityName, to: $toFacilityName, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Referral && other.id == id);
  }

  @override
  int get hashCode => id.hashCode;
}
