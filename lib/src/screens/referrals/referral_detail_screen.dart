// lib/src/screens/referrals/referral_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:open_filex/open_filex.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../models/referral_model.dart';
import '../../models/patient_model.dart';
import '../../models/facility_model.dart';
import '../../providers/referral_provider.dart';
import '../../providers/facility_provider.dart';
import '../../providers/patient_provider.dart';

class ReferralDetailScreen extends ConsumerStatefulWidget {
  final Referral referral;
  final String userRole;

  const ReferralDetailScreen({
    super.key,
    required this.referral,
    this.userRole = 'Doctor',
  });

  @override
  ConsumerState<ReferralDetailScreen> createState() =>
      _ReferralDetailScreenState();
}

class _ReferralDetailScreenState extends ConsumerState<ReferralDetailScreen> {
  bool _isUpdating = false;
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final referrals = ref.watch(referralListProvider);
    final r = referrals.firstWhere(
      (referral) => referral.id == widget.referral.id,
      orElse: () => widget.referral,
    );
    final canAct = _canChangeStatus(widget.userRole);

    final patients = ref.watch(patientListProvider);
    final patient = _findPatient(patients, r.patientId);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        leading: IconButton(
          icon: const Icon(Ionicons.chevron_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Referral Details',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: _isUpdating
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.mediumSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(r),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  _buildPatientSection(r, patient),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  _buildReferralSection(r),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  _buildMedicalSection(r),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  _buildAppointmentSummary(r),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  _buildStatusTimeline(r),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  if (r.attachments.isNotEmpty) _buildAttachments(r),
                  const SizedBox(height: AppTheme.extraLargeSpacing),
                  if (canAct) _buildActionPanel(r),
                ],
              ),
            ),
    );
  }

  // ==================== HEADER INFO ====================
  Widget _buildHeaderInfo(Referral r) {
    final statusColor = AppTheme.getStatusColor(r.status);
    final priorityColor = r.isUrgent
        ? Colors.red
        : AppTheme.getPriorityColor(r.priority);
    final createdAt = DateFormat(
      'EEE, dd MMM yyyy • hh:mm a',
    ).format(r.createdAt);
    final updatedAt = r.updatedAt != null
        ? DateFormat('EEE, dd MMM yyyy • hh:mm a').format(r.updatedAt!)
        : null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.patientName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Referral overview',
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _statusBadge(r.status.toUpperCase(), statusColor),
                    const SizedBox(height: 8),
                    _statusBadge(
                      r.isUrgent ? 'URGENT' : r.priority.toUpperCase(),
                      priorityColor,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _headerChip(Ionicons.finger_print_outline, 'Referral ID', r.id),
                _headerChip(Ionicons.time_outline, 'Created', createdAt),
                if (updatedAt != null)
                  _headerChip(
                    Ionicons.refresh_outline,
                    'Last updated',
                    updatedAt,
                  ),
                _headerChip(
                  Ionicons.person_outline,
                  'Referred by',
                  '${r.referredBy} (${r.referredByRole})',
                ),
                _headerChip(
                  Ionicons.apps_outline,
                  'Type',
                  _titleCase(r.referralType),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientSection(Referral r, Patient? patient) {
    return _sectionCard(
      title: 'Patient Information',
      icon: Ionicons.people_outline,
      children: [
        _infoRow('Patient ID', r.patientId),
        _infoRow('Name', patient?.fullName ?? r.patientName),
        if (patient != null) ...[
          _infoRow('Gender', patient.genderDisplayName),
          _infoRow('Age', '${patient.age} years'),
          if (patient.phoneNumber != null && patient.phoneNumber!.isNotEmpty)
            _infoRow('Contact', patient.phoneNumber!),
          if (patient.email != null && patient.email!.isNotEmpty)
            _infoRow('Email', patient.email!),
          if (patient.address != null && patient.address!.isNotEmpty)
            _infoRow('Address', patient.address!),
        ],
      ],
    );
  }

  Widget _buildReferralSection(Referral r) {
    return _sectionCard(
      title: 'Referral Information',
      icon: Ionicons.document_text_outline,
      children: [
        _infoRow('From Facility', r.fromFacilityName),
        _infoRow('To Facility', r.toFacilityName),
        _infoRow('Department', r.department ?? 'Not specified'),
        _infoRow('Priority', r.isUrgent ? 'URGENT' : _titleCase(r.priority)),
        _infoRow('Referral Type', _titleCase(r.referralType)),
        _infoRow('Reason for Referral', r.reason ?? 'Not specified'),
        if (r.notes != null && r.notes!.isNotEmpty)
          _infoRow('Additional Notes', r.notes!),
      ],
    );
  }

  // ==================== MEDICAL DETAILS ====================
  Widget _buildMedicalSection(Referral r) {
    return _sectionCard(
      title: 'Medical Details',
      icon: Ionicons.medkit_outline,
      children: [
        _infoRow('Reason', r.reason ?? 'N/A'),
        _infoRow('Diagnosis', r.diagnosis ?? 'N/A'),
        _infoRow('Symptoms', r.symptoms ?? 'N/A'),
        _infoRow('Treatment', r.treatmentHistory ?? 'N/A'),
        _infoRow('Medication List', r.medicationList ?? 'N/A'),
      ],
    );
  }

  // ==================== APPOINTMENT SUMMARY ====================
  Widget _buildAppointmentSummary(Referral r) {
    return _sectionCard(
      title: 'Appointment Summary',
      icon: Ionicons.calendar_outline,
      children: [
        if (r.scheduledDate != null)
          _infoRow('Date & Time', _formatDate(r.scheduledDate!))
        else
          const Text(
            'No appointment scheduled.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        if (r.appointmentNote != null && r.appointmentNote!.isNotEmpty)
          _infoRow('Note', r.appointmentNote!),
      ],
    );
  }

  // ==================== STATUS TIMELINE ====================
  Widget _buildStatusTimeline(Referral r) {
    final history = List<Map<String, dynamic>>.from(r.history ?? []);

    if (history.isEmpty) {
      history.add({
        'status': 'Created',
        'timestamp': r.createdAt.toIso8601String(),
        'updatedBy': r.referredBy,
        'note': 'Referral created',
      });
    }

    history.sort((a, b) {
      final aTime = _parseTimestamp(a['timestamp']) ?? DateTime.now();
      final bTime = _parseTimestamp(b['timestamp']) ?? DateTime.now();
      return aTime.compareTo(bTime);
    });

    return _sectionCard(
      title: 'Referral Timeline',
      icon: Ionicons.git_network_outline,
      children: List.generate(history.length, (index) {
        final item = history[index];
        final status = item['status']?.toString() ?? 'Unknown';
        final note = item['note']?.toString() ?? '';
        final updatedBy = item['updatedBy']?.toString() ?? 'System';
        final toFacility = item['toFacility']?.toString();
        final timestamp = _parseTimestamp(item['timestamp']);
        final color = AppTheme.getStatusColor(status);
        final formattedTime = timestamp != null
            ? DateFormat('dd MMM yyyy • hh:mm a').format(timestamp)
            : 'Unknown time';
        final isLast = index == history.length - 1;

        return _timelineTile(
          status: status,
          note: note,
          updatedBy: updatedBy,
          formattedTime: formattedTime,
          color: color,
          showConnector: !isLast,
          toFacility: toFacility,
        );
      }),
    );
  }

  // ==================== ATTACHMENTS ====================
  Widget _buildAttachments(Referral r) {
    final files = r.attachments;

    return _sectionCard(
      title: 'Attachments',
      icon: Ionicons.attach_outline,
      children: files.map((path) {
        final isPDF = path.toLowerCase().endsWith('.pdf');
        final color = AppTheme.primaryColor;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey.shade100,
          ),
          child: ListTile(
            onTap: () async {
              try {
                await OpenFilex.open(path);
              } catch (e) {
                _showSnack('Cannot open file: $e', AppTheme.errorColor);
              }
            },
            leading: Icon(
              isPDF ? Ionicons.document_outline : Ionicons.image_outline,
              color: color,
            ),
            title: Text(path.split('/').last, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Ionicons.open_outline),
          ),
        );
      }).toList(),
    );
  }

  // ==================== ACTION PANEL ====================
  Widget _buildActionPanel(Referral r) {
    final status = r.status.toLowerCase();
    final canAccept = status == 'pending' || status == 'transferred';
    final canReject = status == 'pending' || status == 'approved';
    final canTransfer = status != 'completed' && status != 'rejected';
    final canComplete = status == 'approved' || status == 'transferred';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Ionicons.options_outline, color: AppTheme.primaryColor),
                const SizedBox(width: 10),
                Text(
                  'Manage Referral',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 170,
                  child: ElevatedButton.icon(
                    icon: const Icon(Ionicons.checkmark_circle_outline),
                    label: const Text('Accept'),
                    onPressed: canAccept ? () => _handleApprove(r) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 170,
                  child: ElevatedButton.icon(
                    icon: const Icon(Ionicons.close_circle_outline),
                    label: const Text('Decline'),
                    onPressed: canReject ? () => _handleReject(r) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: OutlinedButton.icon(
                    icon: const Icon(Ionicons.swap_horizontal),
                    label: const Text('Transfer'),
                    onPressed: canTransfer ? () => _handleTransfer(r) : null,
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: ElevatedButton.icon(
                    icon: const Icon(Ionicons.checkmark_done_outline),
                    label: const Text('Mark Completed'),
                    onPressed: canComplete ? () => _handleComplete(r) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Actions vary based on referral status and your role.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _headerChip(IconData icon, String label, String value) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineTile({
    required String status,
    required String formattedTime,
    required String updatedBy,
    required Color color,
    required bool showConnector,
    String? note,
    String? toFacility,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(
                  Ionicons.git_commit_outline,
                  color: color,
                  size: 18,
                ),
              ),
              if (showConnector)
                Container(width: 2, height: 32, color: color.withOpacity(0.3)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Ionicons.time_outline,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formattedTime,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'By $updatedBy',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (toFacility != null && toFacility.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Transferred to $toFacility',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                if (note != null && note.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(note, style: GoogleFonts.poppins(fontSize: 13)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleApprove(Referral r) async {
    final note = await _showNoteDialog(
      title: 'Accept referral',
      message: 'Add an acceptance note (optional).',
      confirmLabel: 'Accept',
    );
    if (note == null) return;
    await _updateStatus('Approved', note: note);
  }

  Future<void> _handleReject(Referral r) async {
    final result = await _showRejectDialog();
    if (result == null) return;
    final note = result.comment.isNotEmpty
        ? '${result.reason} — ${result.comment}'
        : result.reason;
    await _updateStatus('Rejected', note: note);
  }

  Future<void> _handleTransfer(Referral r) async {
    // Get the latest referral from state to ensure we have the correct ID
    final referrals = ref.read(referralListProvider);
    
    // Try to find the referral in state, or add it if it doesn't exist
    Referral currentReferral;
    if (referrals.any((ref) => ref.id == r.id)) {
      // Use the one from state (most up-to-date)
      currentReferral = referrals.firstWhere((referral) => referral.id == r.id);
    } else {
      // Referral not in state (e.g., opened from notification)
      // Add it to state first (addReferral will skip if duplicate)
      try {
        await ref.read(referralListProvider.notifier).addReferral(r);
        // Re-read to get the referral from state
        final updatedReferrals = ref.read(referralListProvider);
        currentReferral = updatedReferrals.firstWhere(
          (referral) => referral.id == r.id,
          orElse: () => r,
        );
      } catch (e) {
        // If adding fails, use the referral we have
        debugPrint('⚠️ Could not add referral to state: $e');
        currentReferral = r;
      }
    }

    final facilities = ref.read(facilityListProvider);
    final result = await _showTransferSheet(
      facilities,
      currentFacilityId: currentReferral.toFacilityId,
      fromFacilityId: currentReferral.fromFacilityId,
    );
    if (result == null) return;

    setState(() => _isUpdating = true);
    try {
      // Double-check the referral exists before transferring
      final latestReferrals = ref.read(referralListProvider);
      final referralExists = latestReferrals.any((ref) => ref.id == currentReferral.id);
      if (!referralExists) {
        throw Exception('Referral not found. It may have been deleted or modified. Please refresh the page.');
      }

      await ref
          .read(referralListProvider.notifier)
          .transferReferral(
            currentReferral.id,
            newFacilityId: result.facilityId,
            newFacilityName: result.facilityName,
            note: result.note.isEmpty ? null : result.note,
            updatedBy: widget.userRole,
            userRole: widget.userRole,
          );
      _showSnack(
        '✅ Referral transferred to ${result.facilityName}',
        AppTheme.successColor,
      );
    } catch (e) {
      _showSnack('❌ Error: $e', AppTheme.errorColor);
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _handleComplete(Referral r) async {
    final note = await _showNoteDialog(
      title: 'Complete referral',
      message: 'Provide a completion note or treatment outcome (optional).',
      confirmLabel: 'Complete',
    );
    if (note == null) return;
    await _updateStatus('Completed', note: note);
  }

  Patient? _findPatient(List<Patient> patients, String id) {
    try {
      return patients.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value
        .split(RegExp(r'[_\s]+'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  Future<String?> _showNoteDialog({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: message,
            hintText: 'Type here...',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(controller.text.trim());
            },
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  Future<_RejectResult?> _showRejectDialog() async {
    const reasons = [
      'Incorrect department',
      'Capacity full',
      'Missing information',
      'Wrong facility',
      'Other',
    ];
    String selectedReason = reasons.first;
    final commentController = TextEditingController();

    return showModalBottomSheet<_RejectResult>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Decline referral',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Ionicons.close_outline),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedReason,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: reasons
                    .map(
                      (reason) =>
                          DropdownMenuItem(value: reason, child: Text(reason)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setModalState(() => selectedReason = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Additional comments (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop(
                          _RejectResult(
                            reason: selectedReason,
                            comment: commentController.text.trim(),
                          ),
                        );
                      },
                      child: const Text('Decline referral'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<_TransferResult?> _showTransferSheet(
    List<Facility> facilities, {
    required String currentFacilityId,
    String? fromFacilityId,
  }) async {
    // Filter out both the current destination facility and the referring facility
    final availableFacilities = facilities
        .where((f) => f.id != currentFacilityId && f.id != fromFacilityId)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    if (availableFacilities.isEmpty) {
      _showSnack(
        'No other facilities available for transfer.',
        AppTheme.errorColor,
      );
      return null;
    }

    Facility selected = availableFacilities.first;
    final noteController = TextEditingController();

    return showModalBottomSheet<_TransferResult>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transfer referral',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Ionicons.close_outline),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Facility>(
                value: selected,
                decoration: const InputDecoration(labelText: 'Select facility'),
                items: availableFacilities
                    .map(
                      (facility) => DropdownMenuItem(
                        value: facility,
                        child: Text('${facility.name} — ${facility.location}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setModalState(() => selected = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Transfer note (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop(
                          _TransferResult(
                            facilityId: selected.id,
                            facilityName: selected.name,
                            note: noteController.text.trim(),
                          ),
                        );
                      },
                      child: const Text('Transfer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== HELPERS ====================
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor),
                const SizedBox(width: 10),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              "$label:",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(color: AppTheme.textSecondary),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) =>
      DateFormat('dd MMM yyyy • hh:mm a').format(d);

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _updateStatus(String newStatus, {String? note}) async {
    setState(() => _isUpdating = true);
    try {
      await ref
          .read(referralListProvider.notifier)
          .updateStatus(
            widget.referral.id,
            newStatus,
            updatedBy: widget.userRole,
            userRole: widget.userRole,
            reason: note,
          );
      _showSnack('✅ Updated to $newStatus', AppTheme.successColor);
    } catch (e) {
      _showSnack('❌ Error: $e', AppTheme.errorColor);
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  bool _canChangeStatus(String role) =>
      ['Admin', 'Doctor', 'ReceivingDoctor'].contains(role);
}

class _RejectResult {
  const _RejectResult({required this.reason, required this.comment});
  final String reason;
  final String comment;
}

class _TransferResult {
  const _TransferResult({
    required this.facilityId,
    required this.facilityName,
    required this.note,
  });
  final String facilityId;
  final String facilityName;
  final String note;
}
