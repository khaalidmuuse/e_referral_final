// lib/src/screens/patients/patient_form_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

import '../../config/app_theme.dart';
import '../../models/patient_model.dart';
import '../../providers/patient_provider.dart';

/// Unified Add / Edit patient screen.
/// If [patient] is provided → Edit mode. Otherwise → Add mode.
class PatientFormScreen extends ConsumerStatefulWidget {
  final Patient? patient;
  const PatientFormScreen({super.key, this.patient});

  @override
  ConsumerState<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends ConsumerState<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _medicalHistoryController;

  String _gender = 'Male';
  String _bloodType = 'A+';
  bool _isActive = true;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nameController = TextEditingController(text: p?.fullName ?? '');
    _ageController = TextEditingController(
      text: p != null ? p.age.toString() : '',
    );
    _emailController = TextEditingController(text: p?.email ?? '');
    _phoneController = TextEditingController(text: p?.phoneNumber ?? '');
    _addressController = TextEditingController(text: p?.address ?? '');
    _medicalHistoryController = TextEditingController(
      text: p?.medicalHistory ?? '',
    );
    _gender = p?.gender ?? _gender;
    _bloodType = p?.bloodType ?? _bloodType;
    _isActive = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _medicalHistoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final notifier = ref.read(patientListProvider.notifier);
      final now = DateTime.now();
      final patientId =
          widget.patient?.id ?? now.millisecondsSinceEpoch.toString();

      final sanitizedEmail = _emailController.text.trim();
      final patient = Patient(
        id: patientId,
        fullName: _nameController.text.trim(),
        age: int.tryParse(_ageController.text.trim()) ?? 0,
        gender: _gender,
        email: sanitizedEmail.isEmpty ? null : sanitizedEmail,
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim(),
        bloodType: _bloodType,
        medicalHistory: _medicalHistoryController.text.trim(),
        isActive: _isActive,
        createdAt: widget.patient?.createdAt ?? now,
        updatedAt: now,
      );

      // ✅ FIXED: remove 'await' since addPatient/updatePatient are void
      if (widget.patient == null) {
        notifier.addPatient(patient);
      } else {
        notifier.updatePatient(patient);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.patient == null ? '✅ Patient added' : '✅ Patient updated',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to save patient: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.patient != null;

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
          isEditing ? 'Edit Patient' : 'Add Patient',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Personal section
              _sectionCard(
                icon: Ionicons.person_circle_outline,
                title: 'Personal',
                child: Column(
                  children: [
                    _textField(
                      _nameController,
                      'Full name',
                      validator: (v) {
                        if (v == null || v.trim().isEmpty)
                          return 'Please enter name';
                        return null;
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _textField(
                            _ageController,
                            'Age',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return 'Enter age';
                              if (int.tryParse(v.trim()) == null)
                                return 'Enter a valid number';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _dropdown(
                            label: 'Gender',
                            value: _gender,
                            items: _genders,
                            onChanged: (v) {
                              setState(() {
                                _gender = v!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Contact section
              _sectionCard(
                icon: Ionicons.call_outline,
                title: 'Contact',
                child: Column(
                  children: [
                    _textField(
                      _emailController,
                      'Email (Gmail preferred)',
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an email so we can notify the patient';
                        }
                        final email = value.trim();
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(email)) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    _textField(
                      _phoneController,
                      'Phone',
                      keyboardType: TextInputType.phone,
                    ),
                    _textField(_addressController, 'Address', maxLines: 2),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Medical section
              _sectionCard(
                icon: Ionicons.medkit_outline,
                title: 'Medical',
                child: Column(
                  children: [
                    _dropdown(
                      label: 'Blood type',
                      value: _bloodType,
                      items: _bloodTypes,
                      onChanged: (v) {
                        setState(() {
                          _bloodType = v!;
                        });
                      },
                    ),
                    _textField(
                      _medicalHistoryController,
                      'Medical history',
                      maxLines: 3,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Active status',
                        style: GoogleFonts.poppins(),
                      ),
                      value: _isActive,
                      // ✅ updated deprecated property
                      activeThumbColor: AppTheme.primaryColor,
                      onChanged: (v) {
                        setState(() {
                          _isActive = v;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Save button with gradient
              Container(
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
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _save,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Ionicons.save_outline, color: Colors.white),
                  label: Text(
                    _isLoading
                        ? 'Saving...'
                        : (isEditing ? 'Update Patient' : 'Save Patient'),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- UI Helpers ----------
  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 1.2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String hintText, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        maxLines: maxLines,
        style: GoogleFonts.poppins(),
        decoration: InputDecoration(
          hintText: hintText,
          fillColor: Colors.grey.shade100,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
        items: items
            .map((it) => DropdownMenuItem(value: it, child: Text(it)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
