import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';

import '../../models/facility_model.dart';
import '../../models/patient_model.dart';
import '../../models/referral_model.dart';
import '../../providers/patient_provider.dart';
import '../../providers/facility_provider.dart';
import '../../providers/referral_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../services/email_service.dart';

class CreateReferralScreen extends ConsumerStatefulWidget {
  const CreateReferralScreen({super.key});

  @override
  ConsumerState<CreateReferralScreen> createState() =>
      _CreateReferralScreenState();
}

class _CreateReferralScreenState extends ConsumerState<CreateReferralScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _treatmentHistoryController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _departmentController = TextEditingController();

  Patient? _selectedPatient;
  Facility? _selectedFacility;
  Facility? _selectedFromFacility;
  String? _reason;
  bool _isUrgent = false;
  String _priority = 'Medium';
  String _referralType = 'Consultation';
  DateTime? _selectedAppointment;

  @override
  void dispose() {
    _notesController.dispose();
    _diagnosisController.dispose();
    _symptomsController.dispose();
    _treatmentHistoryController.dispose();
    _medicationsController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _submitReferral() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedPatient == null || _selectedFacility == null || _selectedFromFacility == null) {
      _showErrorSnackBar('Please select patient, referring facility, and destination facility');
      return;
    }

    if (_reason == null || _reason!.isEmpty) {
      _showErrorSnackBar('Please select a reason for the referral');
      return;
    }

    final newReferral = Referral(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: _selectedPatient!.id,
      patientName: _selectedPatient!.fullName,
      fromFacilityId: _selectedFromFacility!.id,
      fromFacilityName: _selectedFromFacility!.name,
      toFacilityId: _selectedFacility!.id,
      toFacilityName: _selectedFacility!.name,
      status: 'pending',
      reason: _reason,
      notes: _notesController.text,
      isUrgent: _isUrgent,
      priority: _priority, // ✅ added
      referralType: _referralType, // ✅ added
      referredBy: 'Current User',
      referredByRole: 'Doctor',
      createdAt: DateTime.now(),
      scheduledDate: _selectedAppointment,
      diagnosis: _diagnosisController.text.trim().isEmpty
          ? null
          : _diagnosisController.text.trim(),
      symptoms: _symptomsController.text.trim().isEmpty
          ? null
          : _symptomsController.text.trim(),
      treatmentHistory: _treatmentHistoryController.text.trim().isEmpty
          ? null
          : _treatmentHistoryController.text.trim(),
      medicationList: _medicationsController.text.trim().isEmpty
          ? null
          : _medicationsController.text.trim(),
      department: _departmentController.text.trim().isEmpty
          ? null
          : _departmentController.text.trim(),
    );

    try {
      await ref.read(referralListProvider.notifier).addReferral(newReferral);

      // Send beautiful email notification to destination facility and patient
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
              (f) => f.id == newReferral.fromFacilityId,
              orElse: () => Facility(
                id: newReferral.fromFacilityId,
                name: newReferral.fromFacilityName,
                type: 'Hospital',
                location: 'Unknown',
              ),
            );

        // Notify destination facility
        if (toFacility.email != null && toFacility.email!.isNotEmpty) {
          try {
            await EmailService.sendReferralNotification(
              toEmail: toFacility.email!,
              recipientName: toFacility.name,
              patientId: newReferral.patientId,
              patientName: newReferral.patientName,
              fromFacilityName: newReferral.fromFacilityName,
              fromFacilityContact: fromFacility.contactNumber,
              fromFacilityEmail: fromFacility.email,
              toFacilityName: newReferral.toFacilityName,
              toFacilityContact: toFacility.contactNumber,
              toFacilityEmail: toFacility.email,
              location: toFacility.location,
              priority: newReferral.priority,
              status: newReferral.status,
              reason: _reason ?? 'Referral update',
              referralId: newReferral.id,
              referralType: newReferral.referralType,
              diagnosis: newReferral.diagnosis,
              createdAt: newReferral.createdAt,
            );
          } catch (facilityEmailError) {
            debugPrint('Failed to send facility email: $facilityEmailError');
          }
        }

        // Notify patient if email is available
        final patientEmail = _selectedPatient!.email;
        if (patientEmail != null && patientEmail.isNotEmpty) {
          try {
            await EmailService.sendReferralNotification(
              toEmail: patientEmail,
              recipientName: _selectedPatient!.fullName,
              patientId: newReferral.patientId,
              patientName: newReferral.patientName,
              fromFacilityName: newReferral.fromFacilityName,
              fromFacilityContact: fromFacility.contactNumber,
              fromFacilityEmail: fromFacility.email,
              toFacilityName: newReferral.toFacilityName,
              toFacilityContact: toFacility.contactNumber,
              toFacilityEmail: toFacility.email,
              location: toFacility.location,
              priority: newReferral.priority,
              status: newReferral.status,
              reason: _reason ?? 'Referral update',
              referralId: newReferral.id,
              referralType: newReferral.referralType,
              diagnosis: newReferral.diagnosis,
              createdAt: newReferral.createdAt,
            );
          } catch (patientEmailError) {
            debugPrint('Failed to send patient email: $patientEmailError');
          }
        }
      } catch (e) {
        debugPrint('Email notification error: $e');
        // Don't fail the referral submission if email fails
      }

      _showSuccessSnackBar();
      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar('Failed to create referral: $e');
    }
  }

  void _showSuccessSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Referral created successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patients = ref.watch(patientListProvider);
    final facilities = ref.watch(facilityListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Create Referral',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Ionicons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionCard(
              title: 'Patient Information',
              icon: Ionicons.person_outline,
              child: _buildPatientDropdown(patients),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Referring Facility',
              icon: Ionicons.business_outline,
              child: _buildFromFacilityDropdown(facilities),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Destination Facility',
              icon: Ionicons.location_outline,
              child: _buildFacilityDropdown(facilities),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Referral Details',
              icon: Ionicons.document_text_outline,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildReasonDropdown(),
                  const SizedBox(height: 16),
                  _buildPriorityDropdown(), // ✅ new
                  const SizedBox(height: 16),
                  _buildReferralTypeDropdown(), // ✅ new
                  const SizedBox(height: 16),
                  _buildDepartmentField(),
                  const SizedBox(height: 16),
                  _buildUrgentToggle(),
                  const SizedBox(height: 16),
                  _buildDiagnosisField(),
                  const SizedBox(height: 16),
                  _buildSymptomsField(),
                  const SizedBox(height: 16),
                  _buildTreatmentField(),
                  const SizedBox(height: 16),
                  _buildMedicationField(),
                  const SizedBox(height: 16),
                  _buildAppointmentPicker(),
                  const SizedBox(height: 16),
                  _buildNotesField(),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Colors.indigo),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  Widget _buildPatientDropdown(List<Patient> patients) {
    return DropdownButtonFormField<Patient>(
      value: _selectedPatient,
      decoration: InputDecoration(
        hintText: 'Select Patient',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: patients
          .map(
            (patient) =>
                DropdownMenuItem(value: patient, child: Text(patient.fullName)),
          )
          .toList(),
      validator: (value) => value == null ? 'Please select a patient' : null,
      onChanged: (value) => setState(() => _selectedPatient = value),
    );
  }

  Widget _buildFromFacilityDropdown(List<Facility> facilities) {
    return DropdownButtonFormField<Facility>(
      value: _selectedFromFacility,
      decoration: InputDecoration(
        hintText: 'Select Hospital Referred From',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        prefixIcon: const Icon(Ionicons.medkit_outline),
      ),
      items: facilities
          .map(
            (facility) =>
                DropdownMenuItem(value: facility, child: Text(facility.name)),
          )
          .toList(),
      validator: (value) => value == null ? 'Please select referring facility' : null,
      onChanged: (value) {
        setState(() {
          _selectedFromFacility = value;
          // Clear destination facility if it's the same as the referring facility
          if (_selectedFacility?.id == value?.id) {
            _selectedFacility = null;
          }
        });
      },
    );
  }

  Widget _buildFacilityDropdown(List<Facility> facilities) {
    // Filter out the selected "from facility" to avoid selecting the same facility
    final availableFacilities = facilities.where((f) => f.id != _selectedFromFacility?.id).toList();
    
    return DropdownButtonFormField<Facility>(
      value: _selectedFacility,
      decoration: InputDecoration(
        hintText: 'Select Destination Facility',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        prefixIcon: const Icon(Ionicons.location_outline),
      ),
      items: availableFacilities
          .map(
            (facility) =>
                DropdownMenuItem(value: facility, child: Text(facility.name)),
          )
          .toList(),
      validator: (value) => value == null ? 'Please select destination facility' : null,
      onChanged: (value) => setState(() => _selectedFacility = value),
    );
  }

  Widget _buildReasonDropdown() {
    final reasons = [
      'Consultation',
      'Treatment',
      'Follow-up',
      'Emergency',
      'Other',
    ];

    return DropdownButtonFormField<String>(
      value: _reason,
      decoration: InputDecoration(
        hintText: 'Reason for Referral',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: reasons
          .map((reason) => DropdownMenuItem(value: reason, child: Text(reason)))
          .toList(),
      validator: (value) => value == null ? 'Please select a reason' : null,
      onChanged: (value) => setState(() => _reason = value),
    );
  }

  Widget _buildPriorityDropdown() {
    final priorities = ['Low', 'Medium', 'High', 'Urgent'];
    return DropdownButtonFormField<String>(
      value: _priority,
      decoration: InputDecoration(
        hintText: 'Priority Level',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: priorities
          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
          .toList(),
      onChanged: (val) => setState(() => _priority = val!),
    );
  }

  Widget _buildReferralTypeDropdown() {
    final types = [
      'Consultation',
      'Surgery',
      'Diagnostic',
      'Treatment',
      'Follow-up',
      'Emergency',
    ];

    return DropdownButtonFormField<String>(
      value: _referralType,
      decoration: InputDecoration(
        hintText: 'Referral Type',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: types
          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
          .toList(),
      onChanged: (val) => setState(() => _referralType = val!),
    );
  }

  Widget _buildDepartmentField() {
    return CustomTextField(
      controller: _departmentController,
      labelText: 'Department (optional)',
      hintText: 'e.g., Cardiology, Pediatrics',
    );
  }

  Widget _buildDiagnosisField() {
    return CustomTextField(
      controller: _diagnosisController,
      labelText: 'Diagnosis',
      maxLines: 2,
      hintText: 'Enter diagnosis details',
    );
  }

  Widget _buildSymptomsField() {
    return CustomTextField(
      controller: _symptomsController,
      labelText: 'Symptoms',
      maxLines: 3,
      hintText: 'List key symptoms',
    );
  }

  Widget _buildTreatmentField() {
    return CustomTextField(
      controller: _treatmentHistoryController,
      labelText: 'Treatment History',
      maxLines: 3,
      hintText: 'Describe previous treatments',
    );
  }

  Widget _buildMedicationField() {
    return CustomTextField(
      controller: _medicationsController,
      labelText: 'Medication List',
      maxLines: 3,
      hintText: 'List current medications',
    );
  }

  Widget _buildUrgentToggle() {
    return SwitchListTile(
      title: const Text('Urgent Referral'),
      subtitle: const Text('Mark this referral as urgent'),
      value: _isUrgent,
      activeColor: Colors.red,
      contentPadding: EdgeInsets.zero,
      onChanged: (value) => setState(() => _isUrgent = value),
    );
  }

  Widget _buildAppointmentPicker() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Appointment Schedule'),
      subtitle: Text(
        _selectedAppointment == null
            ? 'No appointment selected'
            : '${_selectedAppointment!.day}/${_selectedAppointment!.month}/${_selectedAppointment!.year} '
                  '${_selectedAppointment!.hour}:${_selectedAppointment!.minute.toString().padLeft(2, '0')}',
        style: const TextStyle(color: Colors.black54),
      ),
      trailing: IconButton(
        icon: const Icon(Ionicons.calendar_outline, color: Colors.indigo),
        onPressed: () async {
          final now = DateTime.now();

          final date = await showDatePicker(
            context: context,
            initialDate: _selectedAppointment ?? now,
            firstDate: now,
            lastDate: DateTime(now.year + 1),
          );

          if (date == null) return;

          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(_selectedAppointment ?? now),
          );

          if (time == null) return;

          setState(() {
            _selectedAppointment = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
          });
        },
      ),
    );
  }

  Widget _buildNotesField() {
    return CustomTextField(
      controller: _notesController,
      labelText: 'Additional Notes',
      maxLines: 4,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please add some notes';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo, Colors.indigo.shade700],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomButton(text: 'Submit Referral', onPressed: _submitReferral),
    );
  }
}
