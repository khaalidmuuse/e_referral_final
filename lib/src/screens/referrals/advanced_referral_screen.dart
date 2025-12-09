// lib/src/screens/referrals/advanced_referral_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:file_picker/file_picker.dart';

import '../../config/app_theme.dart';
import '../../models/facility_model.dart';
import '../../models/patient_model.dart';
import '../../models/referral_model.dart';
import '../../providers/patient_provider.dart';
import '../../providers/facility_provider.dart';
import '../../providers/referral_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../services/email_service.dart';

class AdvancedReferralScreen extends ConsumerStatefulWidget {
  final String userRole;
  const AdvancedReferralScreen({super.key, this.userRole = 'Doctor'});

  @override
  ConsumerState<AdvancedReferralScreen> createState() =>
      _AdvancedReferralScreenState();
}

class _AdvancedReferralScreenState
    extends ConsumerState<AdvancedReferralScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentHistoryController = TextEditingController();
  final _notesController = TextEditingController();
  final _appointmentNoteController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _departmentController = TextEditingController();

  Patient? _selectedPatient;
  Facility? _selectedFacility;
  Facility? _selectedFromFacility;
  String _priority = 'medium';
  String _referralType = 'consultation';
  bool _isUrgent = false;
  bool _includeFullHistory = true;
  bool _isSubmitting = false;
  List<File> _selectedFiles = [];
  DateTime? _selectedAppointmentDate;

  final List<String> _priorities = ['low', 'medium', 'high', 'urgent'];
  final List<String> _referralTypes = [
    'consultation',
    'emergency',
    'surgery',
    'diagnostic',
    'treatment',
    'follow_up',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    _diagnosisController.dispose();
    _treatmentHistoryController.dispose();
    _notesController.dispose();
    _appointmentNoteController.dispose();
    _symptomsController.dispose();
    _medicationsController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patients = ref.watch(patientListProvider);
    final facilities = ref.watch(facilityListProvider);
    final canSubmit = _canSubmit(widget.userRole);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        title: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Ionicons.chevron_back, color: Colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              'New Referral',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.mediumSpacing),
          children: [
            _buildPatientSection(patients),
            if (_selectedPatient != null) _buildPatientInfo(),
            const SizedBox(height: AppTheme.largeSpacing),
            _buildFromFacilitySection(facilities),
            const SizedBox(height: AppTheme.largeSpacing),
            _buildFacilitySection(facilities),
            const SizedBox(height: AppTheme.largeSpacing),
            _buildReferralDetailsCard(),
            const SizedBox(height: AppTheme.largeSpacing),
            _buildAppointmentSection(),
            const SizedBox(height: AppTheme.largeSpacing),
            _buildAttachmentSection(),
            const SizedBox(height: AppTheme.extraLargeSpacing),
            if (canSubmit) _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  // ==================== Patient Section ====================
  Widget _buildPatientSection(List<Patient> patients) => _buildSectionCard(
    title: 'Select Patient',
    icon: Ionicons.person_outline,
    child: DropdownButtonFormField<Patient>(
      value: _selectedPatient,
      validator: (v) => v == null ? 'Please select a patient' : null,
      decoration: const InputDecoration(
        labelText: 'Choose Patient',
        prefixIcon: Icon(Ionicons.person),
      ),
      items: patients
          .map(
            (p) => DropdownMenuItem(
              value: p,
              child: Text('${p.fullName} (${p.age} yrs, ${p.gender})'),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => _selectedPatient = v),
    ),
  );

  Widget _buildPatientInfo() => _buildSectionCard(
    title: 'Patient Information',
    icon: Ionicons.information_circle_outline,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoRow('Name', _selectedPatient!.fullName),
        _infoRow('Age', '${_selectedPatient!.age} years'),
        _infoRow('Gender', _selectedPatient!.genderDisplayName),
        if (_selectedPatient!.email != null)
          _infoRow('Email', _selectedPatient!.email!),
        if (_selectedPatient!.phoneNumber != null)
          _infoRow('Phone', _selectedPatient!.phoneNumber!),
        if (_selectedPatient!.bloodType != null)
          _infoRow('Blood Type', _selectedPatient!.bloodType!),
      ],
    ),
  );

  // ==================== Facility Section ====================
  Widget _buildFromFacilitySection(List<Facility> facilities) => _buildSectionCard(
    title: 'Referring Facility',
    icon: Ionicons.medkit_outline,
    child: DropdownButtonFormField<Facility>(
      value: _selectedFromFacility,
      validator: (v) => v == null ? 'Please select referring facility' : null,
      decoration: const InputDecoration(
        labelText: 'Select Hospital Referred From',
        prefixIcon: Icon(Ionicons.medkit_outline),
      ),
      items: facilities
          .map(
            (f) => DropdownMenuItem(
              value: f,
              child: Text('${f.name} - ${f.location}'),
            ),
          )
          .toList(),
      onChanged: (v) {
        setState(() {
          _selectedFromFacility = v;
          // Clear destination facility if it's the same as the referring facility
          if (_selectedFacility?.id == v?.id) {
            _selectedFacility = null;
          }
        });
      },
    ),
  );

  Widget _buildFacilitySection(List<Facility> facilities) {
    // Filter out the selected "from facility" to avoid selecting the same facility
    final availableFacilities = facilities.where((f) => f.id != _selectedFromFacility?.id).toList();
    
    return _buildSectionCard(
      title: 'Destination Facility',
      icon: Ionicons.business_outline,
      child: DropdownButtonFormField<Facility>(
        value: _selectedFacility,
        validator: (v) => v == null ? 'Please select destination facility' : null,
        decoration: const InputDecoration(
          labelText: 'Select Destination Facility',
          prefixIcon: Icon(Ionicons.business),
        ),
        items: availableFacilities
            .map(
              (f) => DropdownMenuItem(
                value: f,
                child: Text('${f.name} - ${f.location}'),
              ),
            )
            .toList(),
        onChanged: (v) => setState(() => _selectedFacility = v),
      ),
    );
  }

  // ==================== Referral Details ====================
  Widget _buildReferralDetailsCard() => _buildSectionCard(
    title: 'Referral Details',
    icon: Ionicons.document_text_outline,
    child: Column(
      children: [
        _priorityTypeRow(),
        const SizedBox(height: 16),
        _departmentField(),
        const SizedBox(height: 16),
        _urgencyToggles(),
        const SizedBox(height: 16),
        _textFields(),
      ],
    ),
  );

  Widget _priorityTypeRow() => Row(
    children: [
      Expanded(child: _priorityDropdown()),
      const SizedBox(width: 16),
      Expanded(child: _typeDropdown()),
    ],
  );

  Widget _priorityDropdown() => DropdownButtonFormField<String>(
    value: _priority,
    decoration: const InputDecoration(
      labelText: 'Priority',
      prefixIcon: Icon(Ionicons.flag_outline),
    ),
    items: _priorities
        .map(
          (p) => DropdownMenuItem(
            value: p,
            child: Row(
              children: [
                Icon(
                  Ionicons.ellipse,
                  size: 12,
                  color: AppTheme.getPriorityColor(p),
                ),
                const SizedBox(width: 8),
                Text(p.toUpperCase()),
              ],
            ),
          ),
        )
        .toList(),
    onChanged: (val) => setState(() => _priority = val!),
  );

  Widget _typeDropdown() => DropdownButtonFormField<String>(
    value: _referralType,
    decoration: const InputDecoration(
      labelText: 'Type',
      prefixIcon: Icon(Ionicons.apps_outline),
    ),
    items: _referralTypes
        .map(
          (t) => DropdownMenuItem(
            value: t,
            child: Text(t.replaceAll('_', ' ').toUpperCase()),
          ),
        )
        .toList(),
    onChanged: (v) => setState(() => _referralType = v!),
  );

  Widget _urgencyToggles() => Column(
    children: [
      SwitchListTile(
        title: const Text('Urgent Referral'),
        subtitle: const Text('Mark as urgent for immediate attention'),
        value: _isUrgent,
        activeColor: AppTheme.errorColor,
        onChanged: (v) => setState(() => _isUrgent = v),
      ),
      SwitchListTile(
        title: const Text('Include Full Medical History'),
        subtitle: const Text('Transfer all available patient data'),
        value: _includeFullHistory,
        activeColor: AppTheme.primaryColor,
        onChanged: (v) => setState(() => _includeFullHistory = v),
      ),
    ],
  );

  Widget _textFields() => Column(
    children: [
      CustomTextField(
        controller: _reasonController,
        labelText: 'Reason for Referral *',
        hintText: 'Describe why this patient is being referred',
        maxLines: 3,
        validator: (v) =>
            (v == null || v.isEmpty) ? 'Reason is required' : null,
      ),
      const SizedBox(height: 12),
      CustomTextField(
        controller: _diagnosisController,
        labelText: 'Diagnosis',
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      CustomTextField(
        controller: _symptomsController,
        labelText: 'Symptoms',
        maxLines: 3,
      ),
      if (_includeFullHistory) ...[
        const SizedBox(height: 12),
        CustomTextField(
          controller: _treatmentHistoryController,
          labelText: 'Treatment History',
          maxLines: 3,
        ),
      ],
      const SizedBox(height: 12),
      CustomTextField(
        controller: _medicationsController,
        labelText: 'Medication List',
        maxLines: 3,
      ),
      const SizedBox(height: 12),
      CustomTextField(
        controller: _notesController,
        labelText: 'Additional Notes',
        maxLines: 3,
      ),
    ],
  );

  // ==================== Appointment Section ====================
  Widget _buildAppointmentSection() => _buildSectionCard(
    title: 'Appointment (Optional)',
    icon: Ionicons.calendar_outline,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: _pickAppointmentDate,
          icon: const Icon(Ionicons.time_outline),
          label: Text(
            _selectedAppointmentDate == null
                ? 'Choose Appointment Date & Time'
                : 'Scheduled: ${_selectedAppointmentDate!.toLocal()}',
          ),
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: _appointmentNoteController,
          labelText: 'Appointment Note',
          hintText: 'e.g., Expected consultation at 10:00 AM',
          maxLines: 2,
        ),
      ],
    ),
  );

  Future<void> _pickAppointmentDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        setState(() {
          _selectedAppointmentDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  // ==================== Attachments ====================
  Widget _buildAttachmentSection() => _buildSectionCard(
    title: 'Attachments',
    icon: Ionicons.attach_outline,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: _pickFiles,
          icon: const Icon(Ionicons.cloud_upload_outline),
          label: const Text('Upload PDF or Image'),
        ),
        const SizedBox(height: 10),
        if (_selectedFiles.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedFiles
                .map(
                  (f) => Chip(
                    label: Text(f.path.split('/').last),
                    deleteIcon: const Icon(Icons.close),
                    onDeleted: () => setState(() => _selectedFiles.remove(f)),
                  ),
                )
                .toList(),
          ),
      ],
    ),
  );

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      setState(() {
        _selectedFiles = result.paths.map((p) => File(p!)).toList();
      });
    }
  }

  // ==================== Submit ====================
  Widget _buildSubmitButton() => AnimatedContainer(
    duration: AppTheme.mediumAnimation,
    width: double.infinity,
    height: 54,
    decoration: const BoxDecoration(
      gradient: AppTheme.primaryGradient,
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
    child: CustomButton(
      text: _isSubmitting ? 'Submitting...' : 'Submit Referral',
      onPressed: _isSubmitting ? null : _submitReferral,
    ),
  );

  Future<void> _submitReferral() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedPatient == null || _selectedFacility == null || _selectedFromFacility == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select patient, referring facility, and destination facility'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }
    
    setState(() => _isSubmitting = true);

    try {
      final now = DateTime.now();
      // Ensure reason is not empty
      final reasonText = _reasonController.text.trim();
      if (reasonText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please provide a reason for the referral'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        setState(() => _isSubmitting = false);
        return;
      }

      final referral = Referral(
        id: now.millisecondsSinceEpoch.toString(),
        patientId: _selectedPatient!.id,
        patientName: _selectedPatient!.fullName,
        fromFacilityId: _selectedFromFacility!.id,
        fromFacilityName: _selectedFromFacility!.name,
        toFacilityId: _selectedFacility!.id,
        toFacilityName: _selectedFacility!.name,
        status: 'Pending',
        reason: reasonText,
        priority: _priority,
        diagnosis: _diagnosisController.text.trim().isNotEmpty
            ? _diagnosisController.text.trim()
            : null,
        symptoms: _symptomsController.text.trim().isNotEmpty
            ? _symptomsController.text.trim()
            : null,
        treatmentHistory: _includeFullHistory
            ? _treatmentHistoryController.text.trim()
            : null,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        medicationList: _medicationsController.text.trim().isNotEmpty
            ? _medicationsController.text.trim()
            : null,
        referredBy: 'Current User',
        referredByRole: widget.userRole,
        createdAt: now,
        updatedAt: now,
        isUrgent: _isUrgent,
        referralType: _referralType,
        scheduledDate: _selectedAppointmentDate,
        appointmentNote: _appointmentNoteController.text.trim(),
        attachments: _selectedFiles.map((f) => f.path).toList(),
        department: _departmentController.text.trim().isEmpty
            ? null
            : _departmentController.text.trim(),
        history: [
          {
            'timestamp': now.toIso8601String(),
            'status': 'Created',
            'updatedBy': 'Current User (${widget.userRole})',
          },
        ],
      );

      await ref.read(referralListProvider.notifier).addReferral(referral);

      // Send beautiful email notification to destination facility
      try {
        final toFacility = ref
            .read(facilityListProvider)
            .firstWhere(
              (f) => f.id == _selectedFacility!.id,
              orElse: () => _selectedFacility!,
            );

        // Get from facility details
        final fromFacility = _selectedFromFacility ??
            ref
                .read(facilityListProvider)
                .firstWhere(
                  (f) => f.id == referral.fromFacilityId,
                  orElse: () => Facility(
                    id: referral.fromFacilityId,
                    name: referral.fromFacilityName,
                    type: 'Hospital',
                    location: 'Unknown',
                  ),
                );

        if (toFacility.email != null && toFacility.email!.isNotEmpty) {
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
            status: referral.status,
            reason: referral.reason,
            referralId: referral.id,
            referralType: referral.referralType,
            diagnosis: referral.diagnosis,
            createdAt: referral.createdAt,
          );
        }
      } catch (e) {
        debugPrint('Email notification error: $e');
        // Don't fail the referral submission if email fails
      }

      // Notify patient if email is available
      final patientEmail = _selectedPatient!.email;
      if (patientEmail != null && patientEmail.isNotEmpty) {
        try {
          final toFacility = ref
              .read(facilityListProvider)
              .firstWhere(
                (f) => f.id == _selectedFacility!.id,
                orElse: () => _selectedFacility!,
              );
          final fromFacility = _selectedFromFacility ??
              ref
                  .read(facilityListProvider)
                  .firstWhere(
                    (f) => f.id == referral.fromFacilityId,
                    orElse: () => Facility(
                      id: referral.fromFacilityId,
                      name: referral.fromFacilityName,
                      type: 'Hospital',
                      location: 'Unknown',
                    ),
                  );

          await EmailService.sendReferralNotification(
            toEmail: patientEmail,
            recipientName: _selectedPatient!.fullName,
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
            status: referral.status,
            reason: referral.reason,
            referralId: referral.id,
            referralType: referral.referralType,
            diagnosis: referral.diagnosis,
            createdAt: referral.createdAt,
          );
        } catch (patientEmailError) {
          debugPrint('Patient email notification error: $patientEmailError');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Referral submitted successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ==================== UI Helpers ====================
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return AnimatedContainer(
      duration: AppTheme.shortAnimation,
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor),
                const SizedBox(width: 12),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      ],
    ),
  );

  bool _canSubmit(String role) => ['Doctor', 'Admin'].contains(role);

  Widget _departmentField() => CustomTextField(
    controller: _departmentController,
    labelText: 'Department (optional)',
    hintText: 'Select/enter destination department',
  );
}
