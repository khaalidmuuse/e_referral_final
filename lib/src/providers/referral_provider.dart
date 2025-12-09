// lib/src/providers/referral_provider.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/referral_model.dart';
import '../models/facility_model.dart';
import 'notification_provider.dart';
import 'facility_provider.dart';
import '../services/email_service.dart';

/// 🧠 Main Provider for all referrals
final referralListProvider =
    StateNotifierProvider<ReferralNotifier, List<Referral>>((ref) {
      return ReferralNotifier(ref);
    });

class ReferralNotifier extends StateNotifier<List<Referral>> {
  ReferralNotifier(this._ref) : super(_getMockReferrals());

  final Ref _ref;

  /// 🧩 Mock Data (temporary placeholder until SQLite or Firestore sync)
  static List<Referral> _getMockReferrals() {
    final now = DateTime.now();
    return [
      Referral(
        id: 'ref_1',
        patientId: 'MD001',
        patientName: 'John Smith',
        fromFacilityId: 'FAC002',
        fromFacilityName: 'Community Health Center',
        toFacilityId: 'FAC001',
        toFacilityName: 'Central Hospital',
        status: 'Pending',
        reason: 'Cardiac evaluation',
        priority: 'High',
        referralType: 'Consultation',
        referredBy: 'Dr. Sarah Wilson',
        referredByRole: 'Doctor',
        createdAt: now.subtract(const Duration(hours: 2)),
        diagnosis: 'Chest pain, possible cardiac issue',
        treatmentHistory:
            'Initial EKG showed no acute changes. BP elevated; needs cardiology review.',
        isUrgent: true,
        attachments: ['ekg.pdf', 'lab_results.pdf'],
        scheduledDate: now.add(const Duration(days: 1, hours: 2)),
        appointmentNote: 'Cardiology appointment scheduled for tomorrow 10 AM',
        history: [
          {
            'status': 'Pending',
            'timestamp': now
                .subtract(const Duration(hours: 2))
                .toIso8601String(),
            'updatedBy': 'Dr. Sarah Wilson',
            'note': 'Referral created',
          },
        ],
      ),
      Referral(
        id: 'ref_2',
        patientId: 'MD002',
        patientName: 'Sarah Johnson',
        fromFacilityId: 'FAC003',
        fromFacilityName: 'Specialty Clinic',
        toFacilityId: 'FAC004',
        toFacilityName: 'Diagnostic Laboratory',
        status: 'Approved',
        reason: 'Allergy test',
        priority: 'Medium',
        referralType: 'Diagnostic',
        referredBy: 'Dr. Michael Chen',
        referredByRole: 'Allergist',
        createdAt: now.subtract(const Duration(days: 1)),
        diagnosis: 'Allergic rhinitis, possible food allergy',
        treatmentHistory: 'Seasonal allergies; mild reactions recorded.',
        attachments: ['allergy_test_request.pdf'],
        scheduledDate: now.add(const Duration(days: 3, hours: 1)),
        appointmentNote: 'Lab appointment confirmed by receiving facility.',
        history: [
          {
            'status': 'Approved',
            'timestamp': now
                .subtract(const Duration(hours: 10))
                .toIso8601String(),
            'updatedBy': 'Dr. Michael Chen',
            'note': 'Approved for testing',
          },
        ],
      ),
    ];
  }

  // ================================================================
  // 🩺 CRUD OPERATIONS
  // ================================================================

  /// ➕ Add a new referral
  Future<void> addReferral(Referral newReferral, {String? userRole}) async {
    if (userRole != null && !_canCreate(userRole)) {
      throw Exception('You do not have permission to create referrals.');
    }

    if (newReferral.patientId.isEmpty ||
        newReferral.toFacilityId.isEmpty ||
        newReferral.fromFacilityId.isEmpty ||
        (newReferral.reason?.isEmpty ?? true)) {
      throw Exception('Missing required referral fields: patient, from facility, to facility, and reason are required.');
    }

    // Check if referral with same ID already exists
    if (state.any((r) => r.id == newReferral.id)) {
      debugPrint("⚠️ Referral with ID ${newReferral.id} already exists. Skipping duplicate.");
      return; // Don't throw error, just return silently
    }

    try {
      state = [...state, newReferral];
      await _createNotification(
        title: 'New Referral Received',
        message:
            'Referral created for ${newReferral.patientName} from ${newReferral.fromFacilityName}.',
        referral: newReferral,
      );
    } catch (e) {
      debugPrint("❌ Error adding referral: $e");
      rethrow;
    }
  }

  /// 🗑 Remove a referral
  Future<void> removeReferral(String id, {String? userRole}) async {
    if (userRole != null && !_canDelete(userRole)) {
      throw Exception('You do not have permission to delete referrals.');
    }

    if (!state.any((r) => r.id == id)) {
      throw Exception('Referral not found.');
    }

    state = state.where((r) => r.id != id).toList();
  }

  /// ✏️ Update an existing referral
  Future<void> updateReferral(
    Referral updatedReferral, {
    String? userRole,
  }) async {
    if (userRole != null && !_canEdit(userRole)) {
      throw Exception('You do not have permission to update referrals.');
    }

    final exists = state.any((r) => r.id == updatedReferral.id);
    if (!exists) throw Exception('Referral not found.');

    state = [
      for (final r in state)
        if (r.id == updatedReferral.id) updatedReferral else r,
    ];
  }

  /// 🔄 Update referral status + append history
  Future<void> updateStatus(
    String id,
    String newStatus, {
    String? reason,
    String? updatedBy,
    String? userRole,
  }) async {
    if (userRole != null && !_canChangeStatus(userRole)) {
      throw Exception('You do not have permission to change referral status.');
    }

    final now = DateTime.now();
    Referral? updatedReferral;

    state = state.map((r) {
      if (r.id != id) return r;
      final historyEntry = {
        'status': newStatus,
        'timestamp': now.toIso8601String(),
        'updatedBy': updatedBy ?? 'System',
        'note': reason ?? '',
      };
      updatedReferral = r.copyWith(
        status: newStatus,
        notes: reason ?? r.notes,
        updatedAt: now,
        history: [...(r.history ?? []), historyEntry],
      );
      return updatedReferral!;
    }).toList();

    if (updatedReferral == null) {
      throw Exception('Referral not found.');
    }

    await _handleStatusNotification(
      updatedReferral!,
      status: newStatus,
      updatedBy: updatedBy,
      note: reason,
    );
  }

  /// 📅 Update appointment date & note
  Future<void> updateAppointment(
    String id, {
    required DateTime newDate,
    String? note,
    String? updatedBy,
  }) async {
    final now = DateTime.now();

    Referral? updatedReferral;

    state = state.map((r) {
      if (r.id != id) return r;
      final historyEntry = {
        'status': 'Appointment Updated',
        'timestamp': now.toIso8601String(),
        'updatedBy': updatedBy ?? 'System',
        'note': note ?? '',
      };
      updatedReferral = r.copyWith(
        scheduledDate: newDate,
        appointmentNote: note ?? r.appointmentNote,
        updatedAt: now,
        history: [...(r.history ?? []), historyEntry],
      );
      return updatedReferral!;
    }).toList();

    if (updatedReferral == null) {
      throw Exception('Referral not found.');
    }

    final formattedDate = DateFormat('MMM dd, yyyy hh:mm a').format(newDate);
    await _createNotification(
      title: 'Appointment Updated',
      message:
          'Appointment for ${updatedReferral!.patientName} set for $formattedDate.',
      referral: updatedReferral!,
    );
  }

  Future<void> transferReferral(
    String id, {
    required String newFacilityId,
    required String newFacilityName,
    String? note,
    String? updatedBy,
    String? userRole,
  }) async {
    if (userRole != null && !_canChangeStatus(userRole)) {
      throw Exception('You do not have permission to transfer referrals.');
    }

    // Check if referral exists first
    final referralExists = state.any((r) => r.id == id);
    if (!referralExists) {
      debugPrint('❌ Transfer failed: Referral with ID "$id" not found in state.');
      debugPrint('Available referral IDs: ${state.map((r) => r.id).join(", ")}');
      throw Exception('Referral not found. The referral may have been deleted or the ID is incorrect.');
    }

    final now = DateTime.now();
    Referral? updatedReferral;

    state = state.map((r) {
      if (r.id != id) return r;
      final historyEntry = {
        'status': 'Transferred',
        'timestamp': now.toIso8601String(),
        'updatedBy': updatedBy ?? 'System',
        'note': note ?? '',
        'toFacility': newFacilityName,
      };
      updatedReferral = r.copyWith(
        toFacilityId: newFacilityId,
        toFacilityName: newFacilityName,
        status: 'Transferred',
        updatedAt: now,
        history: [...(r.history ?? []), historyEntry],
      );
      return updatedReferral!;
    }).toList();

    if (updatedReferral == null) {
      throw Exception('Referral not found after transfer operation.');
    }

    await _createNotification(
      title: 'Referral Transferred',
      message:
          'Referral for ${updatedReferral!.patientName} transferred to $newFacilityName.',
      referral: updatedReferral!,
    );
  }

  /// 📎 Add file attachments
  Future<void> addAttachments(
    String id,
    List<File> files, {
    String? userRole,
  }) async {
    if (userRole != null && !_canEdit(userRole)) {
      throw Exception('You do not have permission to add attachments.');
    }

    final referral = state.firstWhere(
      (r) => r.id == id,
      orElse: () => throw Exception('Referral not found.'),
    );

    final updatedAttachments = <String>{
      ...(referral.attachments ?? []),
      ...files.map((f) => f.path),
    }.toList();

    final updatedReferral = referral.copyWith(attachments: updatedAttachments);
    await updateReferral(updatedReferral);
  }

  Future<void> _handleStatusNotification(
    Referral referral, {
    required String status,
    String? updatedBy,
    String? note,
  }) async {
    final actor = updatedBy ?? 'System';
    final normalized = status.toLowerCase();

    String title;
    String message;

    switch (normalized) {
      case 'approved':
      case 'accepted':
        title = 'Referral Accepted';
        message = 'Referral for ${referral.patientName} accepted by $actor.';
        break;
      case 'rejected':
        title = 'Referral Rejected';
        final reasonText = (note != null && note.isNotEmpty)
            ? ' Reason: $note.'
            : '';
        message =
            'Referral for ${referral.patientName} was rejected by $actor.$reasonText';
        break;
      case 'completed':
        title = 'Referral Completed';
        message =
            'Referral for ${referral.patientName} marked as completed by $actor.';
        break;
      case 'in progress':
        title = 'Referral In Progress';
        message =
            'Referral for ${referral.patientName} moved to In Progress by $actor.';
        break;
      case 'transferred':
        title = 'Referral Transferred';
        message = 'Referral for ${referral.patientName} transferred by $actor.';
        break;
      case 'pending':
        title = 'Referral Pending';
        message =
            'Referral for ${referral.patientName} returned to pending by $actor.';
        break;
      default:
        title = 'Referral Status Updated';
        message =
            'Referral for ${referral.patientName} updated to $status by $actor.';
        break;
    }

    await _createNotification(
      title: title,
      message: message,
      referral: referral,
    );

    // Send beautiful email notification for status changes
    await _sendStatusUpdateEmail(referral, status: status, note: note);
  }

  /// Send beautiful email notification when referral status changes
  Future<void> _sendStatusUpdateEmail(
    Referral referral, {
    required String status,
    String? note,
  }) async {
    try {
      final facilities = _ref.read(facilityListProvider);

      // Get from facility details
      final fromFacility = facilities.firstWhere(
        (f) => f.id == referral.fromFacilityId,
        orElse: () => Facility(
          id: referral.fromFacilityId,
          name: referral.fromFacilityName,
          type: 'Hospital',
          location: 'Unknown',
        ),
      );

      // Get to facility details
      final toFacility = facilities.firstWhere(
        (f) => f.id == referral.toFacilityId,
        orElse: () => Facility(
          id: referral.toFacilityId,
          name: referral.toFacilityName,
          type: 'Hospital',
          location: 'Unknown',
        ),
      );

      // Send email to from facility
      if (fromFacility.email != null && fromFacility.email!.isNotEmpty) {
        try {
          await EmailService.sendReferralNotification(
            toEmail: fromFacility.email!,
            recipientName: fromFacility.name,
            patientId: referral.patientId,
            patientName: referral.patientName,
            fromFacilityName: referral.fromFacilityName,
            fromFacilityContact: fromFacility.contactNumber,
            fromFacilityEmail: fromFacility.email,
            toFacilityName: referral.toFacilityName,
            toFacilityContact: toFacility.contactNumber,
            toFacilityEmail: toFacility.email,
            location: toFacility.location,
            priority: referral.priority,
            status: status,
            reason: note ?? referral.reason ?? 'Status updated',
            referralId: referral.id,
            referralType: referral.referralType,
            diagnosis: referral.diagnosis,
            createdAt: referral.createdAt,
          );
        } catch (e) {
          debugPrint('⚠️ Failed to send email to from facility: $e');
        }
      }

      // Send email to to facility
      if (toFacility.email != null && toFacility.email!.isNotEmpty) {
        try {
          await EmailService.sendReferralNotification(
            toEmail: toFacility.email!,
            recipientName: toFacility.name,
            patientId: referral.patientId,
            patientName: referral.patientName,
            fromFacilityName: referral.fromFacilityName,
            fromFacilityContact: fromFacility.contactNumber,
            fromFacilityEmail: fromFacility.email,
            toFacilityName: referral.toFacilityName,
            toFacilityContact: toFacility.contactNumber,
            toFacilityEmail: toFacility.email,
            location: toFacility.location,
            priority: referral.priority,
            status: status,
            reason: note ?? referral.reason ?? 'Status updated',
            referralId: referral.id,
            referralType: referral.referralType,
            diagnosis: referral.diagnosis,
            createdAt: referral.createdAt,
          );
        } catch (e) {
          debugPrint('⚠️ Failed to send email to to facility: $e');
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error sending status update emails: $e');
      // Don't throw - email failures shouldn't break status updates
    }
  }

  Future<void> _createNotification({
    required String title,
    required String message,
    required Referral referral,
  }) async {
    try {
      await _ref
          .read(notificationProvider.notifier)
          .addNotification(
            title: title,
            message: message,
            referralData: referral.toJson(),
          );
    } catch (e) {
      debugPrint('⚠️ Failed to create notification: $e');
    }
  }

  // ================================================================
  // 🔍 FILTERS, SEARCH, ANALYTICS
  // ================================================================

  List<Referral> search(String query) {
    if (query.isEmpty) return state;
    final lower = query.toLowerCase();
    return state.where((r) {
      return r.patientName.toLowerCase().contains(lower) ||
          (r.reason?.toLowerCase().contains(lower) ?? false) ||
          (r.notes?.toLowerCase().contains(lower) ?? false) ||
          r.toFacilityName.toLowerCase().contains(lower) ||
          r.fromFacilityName.toLowerCase().contains(lower);
    }).toList();
  }

  List<Referral> byStatus(String status) => state
      .where((r) => r.status.toLowerCase() == status.toLowerCase())
      .toList();

  List<Referral> byPatient(String patientId) =>
      state.where((r) => r.patientId == patientId).toList();

  List<Referral> get urgentReferrals => state.where((r) => r.isUrgent).toList();

  List<Referral> get pendingReferrals =>
      state.where((r) => r.status.toLowerCase() == 'pending').toList();

  /// 📊 Counts
  Map<String, int> get statusCounts {
    return state.fold<Map<String, int>>({}, (map, r) {
      map[r.status] = (map[r.status] ?? 0) + 1;
      return map;
    });
  }

  Map<String, int> get priorityCounts {
    return state.fold<Map<String, int>>({}, (map, r) {
      map[r.priority] = (map[r.priority] ?? 0) + 1;
      return map;
    });
  }

  /// Total referrals
  int get totalReferrals => state.length;

  /// Count by status (case insensitive)
  int statusCount(String status) =>
      state.where((r) => r.status.toLowerCase() == status.toLowerCase()).length;

  /// High-priority referrals (priority high or urgent flag)
  int get highPriorityCount => state
      .where(
        (r) =>
            r.isUrgent ||
            r.priority.toLowerCase() == 'high' ||
            r.priority.toLowerCase() == 'urgent',
      )
      .length;

  /// Referrals created within provided range [start, end]
  int countBetween(DateTime start, DateTime end) => state
      .where((r) => r.createdAt.isAfter(start) && r.createdAt.isBefore(end))
      .length;

  int get todayCount {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return countBetween(start, end);
  }

  int get weekCount {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1)); // Monday start
    final end = start.add(const Duration(days: 7));
    return countBetween(start, end);
  }

  int get monthCount {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    return countBetween(start, end);
  }

  /// 🧹 Clear (for logout/debug)
  Future<void> clearAll() async => state = [];

  // ================================================================
  // 🧑‍⚕️ ROLE-BASED CONTROL
  // ================================================================

  bool _canCreate(String role) =>
      ['Doctor', 'Admin', 'Specialist'].contains(role);

  bool _canEdit(String role) =>
      ['Doctor', 'Admin', 'Coordinator'].contains(role);

  bool _canChangeStatus(String role) =>
      ['Admin', 'Doctor', 'ReceivingDoctor'].contains(role);

  bool _canDelete(String role) => ['Admin'].contains(role);
}

// ================================================================
// 🌐 FILTERED PROVIDERS
// ================================================================

final pendingReferralsProvider = Provider<List<Referral>>((ref) {
  return ref
      .watch(referralListProvider)
      .where((r) => r.status.toLowerCase() == 'pending')
      .toList();
});

final approvedReferralsProvider = Provider<List<Referral>>((ref) {
  return ref
      .watch(referralListProvider)
      .where((r) => r.status.toLowerCase() == 'approved')
      .toList();
});

final rejectedReferralsProvider = Provider<List<Referral>>((ref) {
  return ref
      .watch(referralListProvider)
      .where((r) => r.status.toLowerCase() == 'rejected')
      .toList();
});

final urgentReferralsProvider = Provider<List<Referral>>((ref) {
  return ref.watch(referralListProvider).where((r) => r.isUrgent).toList();
});

/// 📊 Dashboard Statistics
final referralStatisticsProvider = Provider<Map<String, dynamic>>((ref) {
  final notifier = ref.watch(referralListProvider.notifier);
  final referrals = ref.watch(referralListProvider);
  return {
    'statusCounts': notifier.statusCounts,
    'priorityCounts': notifier.priorityCounts,
    'totalCount': referrals.length,
    'urgentCount': notifier.urgentReferrals.length,
    'pendingCount': notifier.pendingReferrals.length,
  };
});

/// 🔍 Global search text
final referralSearchQueryProvider = StateProvider<String>((ref) => '');
