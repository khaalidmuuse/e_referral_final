// lib/src/screens/healthcare/healthcare_worker_form_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

import '../../config/app_theme.dart';
import '../../providers/healthcare_professional_provider.dart';
import '../../providers/facility_provider.dart';
import '../../models/healthcare_professional_model.dart';
import '../../models/facility_model.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class HealthcareWorkerFormScreen extends ConsumerStatefulWidget {
  final HealthcareProfessional? worker;

  const HealthcareWorkerFormScreen({super.key, this.worker});

  @override
  ConsumerState<HealthcareWorkerFormScreen> createState() =>
      _HealthcareWorkerFormScreenState();
}

class _HealthcareWorkerFormScreenState
    extends ConsumerState<HealthcareWorkerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specializationController = TextEditingController();
  final _departmentController = TextEditingController();
  final _licenseController = TextEditingController();
  final _experienceController = TextEditingController();

  String _selectedRole = 'doctor';
  String? _selectedFacilityId;
  bool _isActive = true;
  bool _isSubmitting = false;

  final List<String> _roles = [
    'doctor',
    'nurse',
    'technician',
    'admin',
    'receptionist',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.worker != null) {
      _nameController.text = widget.worker!.name;
      _emailController.text = widget.worker!.email;
      _phoneController.text = widget.worker!.phoneNumber ?? '';
      _specializationController.text = widget.worker!.specialization ?? '';
      _departmentController.text = widget.worker!.department ?? '';
      _licenseController.text = widget.worker!.licenseNumber ?? '';
      _experienceController.text = widget.worker!.experienceYears.toString();
      _selectedRole = widget.worker!.role;
      _selectedFacilityId = widget.worker!.facilityId;
      _isActive = widget.worker!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    _departmentController.dispose();
    _licenseController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilityListProvider);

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
          widget.worker == null
              ? 'Add Healthcare Worker'
              : 'Edit Healthcare Worker',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.mediumSpacing),
          children: [
            _buildSectionCard(
              title: 'Basic Information',
              icon: Ionicons.person_outline,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _nameController,
                    labelText: 'Full Name *',
                    hintText: 'Enter full name',
                    prefixIcon: const Icon(Ionicons.person_outline),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _emailController,
                    labelText: 'Email Address *',
                    hintText: 'email@example.com',
                    prefixIcon: const Icon(Ionicons.mail_outline),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email is required';
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(v)) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _phoneController,
                    labelText: 'Phone Number',
                    hintText: '+1234567890',
                    prefixIcon: const Icon(Ionicons.call_outline),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Role & Workplace',
              icon: Ionicons.briefcase_outline,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'Role *',
                      prefixIcon: Icon(Ionicons.briefcase_outline),
                    ),
                    items: _roles.map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role[0].toUpperCase() + role.substring(1)),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _selectedRole = value!),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedFacilityId,
                    decoration: const InputDecoration(
                      labelText: 'Facility *',
                      prefixIcon: Icon(Ionicons.business_outline),
                    ),
                    items: facilities.map((facility) {
                      return DropdownMenuItem(
                        value: facility.id,
                        child: Text('${facility.name} - ${facility.location}'),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _selectedFacilityId = value),
                    validator: (v) =>
                        v == null ? 'Please select a facility' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _departmentController,
                    labelText: 'Department',
                    hintText: 'e.g., Cardiology, Emergency',
                    prefixIcon: const Icon(Ionicons.business_outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Specialization & Experience',
              icon: Ionicons.medkit_outline,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _specializationController,
                    labelText: 'Specialization',
                    hintText: 'e.g., Cardiologist, Pediatric Nurse',
                    prefixIcon: const Icon(Ionicons.medkit_outline),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _licenseController,
                    labelText: 'License Number',
                    hintText: 'Professional license number',
                    prefixIcon: const Icon(Ionicons.document_text_outline),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _experienceController,
                    labelText: 'Years of Experience',
                    hintText: '0',
                    prefixIcon: const Icon(Ionicons.calendar_outline),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v != null && v.isNotEmpty) {
                        final years = int.tryParse(v);
                        if (years == null || years < 0) {
                          return 'Enter a valid number';
                        }
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Status',
              icon: Ionicons.toggle_outline,
              child: SwitchListTile(
                title: const Text('Active Status'),
                subtitle: const Text('Worker is currently active'),
                value: _isActive,
                activeColor: AppTheme.successColor,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ),
            const SizedBox(height: AppTheme.extraLargeSpacing),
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
      padding: const EdgeInsets.all(AppTheme.mediumSpacing),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomButton(
        text: _isSubmitting
            ? 'Saving...'
            : widget.worker == null
            ? 'Add Healthcare Worker'
            : 'Update Healthcare Worker',
        onPressed: _isSubmitting ? null : _submitForm,
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFacilityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a facility'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final now = DateTime.now();
      final experienceYears = int.tryParse(_experienceController.text) ?? 0;

      final worker = HealthcareProfessional(
        id:
            widget.worker?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _selectedRole,
        facilityId: _selectedFacilityId!,
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        department: _departmentController.text.trim().isNotEmpty
            ? _departmentController.text.trim()
            : null,
        specialization: _specializationController.text.trim().isNotEmpty
            ? _specializationController.text.trim()
            : null,
        licenseNumber: _licenseController.text.trim().isNotEmpty
            ? _licenseController.text.trim()
            : null,
        isActive: _isActive,
        experienceYears: experienceYears,
        createdAt: widget.worker?.createdAt ?? now,
        updatedAt: now,
        lastActive: _isActive ? now : widget.worker?.lastActive,
      );

      if (widget.worker == null) {
        ref
            .read(healthcareProfessionalListProvider.notifier)
            .addProfessional(worker);
      } else {
        ref
            .read(healthcareProfessionalListProvider.notifier)
            .updateProfessional(worker);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.worker == null
                  ? '✅ Healthcare worker added successfully!'
                  : '✅ Healthcare worker updated successfully!',
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
