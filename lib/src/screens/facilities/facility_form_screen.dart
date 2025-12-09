import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import '../../config/app_theme.dart';
import '../../models/facility_model.dart';
import '../../providers/facility_provider.dart';

class FacilityFormScreen extends ConsumerStatefulWidget {
  final Facility? existingFacility;

  const FacilityFormScreen({super.key, this.existingFacility});

  @override
  ConsumerState<FacilityFormScreen> createState() => _FacilityFormScreenState();
}

class _FacilityFormScreenState extends ConsumerState<FacilityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _emailController;
  late TextEditingController _contactController;
  late TextEditingController _bedCountController;
  late TextEditingController _notesController;

  String _selectedType = 'Hospital';
  String _status = 'Open';
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.existingFacility != null;
    _nameController = TextEditingController(
      text: widget.existingFacility?.name ?? '',
    );
    _locationController = TextEditingController(
      text: widget.existingFacility?.location ?? '',
    );
    _emailController = TextEditingController(
      text: widget.existingFacility?.email ?? '',
    );
    _contactController = TextEditingController(
      text: widget.existingFacility?.contactNumber ?? '',
    );
    _bedCountController = TextEditingController(
      text: widget.existingFacility?.bedCount?.toString() ?? '',
    );
    _notesController = TextEditingController(
      text: widget.existingFacility?.notes ?? '',
    );
    _selectedType = widget.existingFacility?.type ?? 'Hospital';
    _status = widget.existingFacility?.status ?? 'Open';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    _bedCountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          _isEditing ? 'Edit Facility' : 'Add Facility',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTextField(
              controller: _nameController,
              label: 'Facility Name',
              icon: Ionicons.business_outline,
              validator: (v) => v!.isEmpty ? 'Enter facility name' : null,
            ),
            _buildTextField(
              controller: _locationController,
              label: 'Location',
              icon: Ionicons.location_outline,
              validator: (v) => v!.isEmpty ? 'Enter location' : null,
            ),
            _buildDropdownField(),
            _buildTextField(
              controller: _emailController,
              label: 'Email Address',
              icon: Ionicons.mail_outline,
              keyboardType: TextInputType.emailAddress,
            ),
            _buildTextField(
              controller: _contactController,
              label: 'Contact Number',
              icon: Ionicons.call_outline,
              keyboardType: TextInputType.phone,
            ),
            _buildTextField(
              controller: _bedCountController,
              label: 'Bed Count',
              icon: Ionicons.bed_outline,
              keyboardType: TextInputType.number,
            ),
            _buildStatusSelector(),
            _buildTextField(
              controller: _notesController,
              label: 'Additional Notes',
              icon: Ionicons.document_text_outline,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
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
                onPressed: _saveFacility,
                icon: const Icon(Ionicons.save_outline, color: Colors.white),
                label: Text(
                  _isEditing ? 'Update Facility' : 'Add Facility',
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primaryColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    final types = ['Hospital', 'Clinic', 'Laboratory', 'Rehab', 'Pharmacy'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: _selectedType,
        items: types
            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
            .toList(),
        decoration: InputDecoration(
          labelText: 'Facility Type',
          prefixIcon: const Icon(Ionicons.business_outline),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (value) => setState(() => _selectedType = value!),
      ),
    );
  }

  Widget _buildStatusSelector() {
    final statuses = ['Open', 'Closed'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: _status,
        items: statuses
            .map(
              (status) => DropdownMenuItem(value: status, child: Text(status)),
            )
            .toList(),
        decoration: InputDecoration(
          labelText: 'Status',
          prefixIcon: const Icon(Ionicons.power_outline),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (value) => setState(() => _status = value!),
      ),
    );
  }

  void _saveFacility() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    
    // For new facilities, use a temporary ID that will be replaced by the provider
    // For editing, use the existing facility ID
    final facilityId = _isEditing && widget.existingFacility != null
        ? widget.existingFacility!.id
        : 'temp_${DateTime.now().millisecondsSinceEpoch}';
    
    final facility = Facility(
      id: facilityId,
      name: _nameController.text.trim(),
      type: _selectedType,
      location: _locationController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      contactNumber: _contactController.text.trim().isEmpty ? null : _contactController.text.trim(),
      bedCount: _bedCountController.text.trim().isEmpty 
          ? null 
          : int.tryParse(_bedCountController.text.trim()),
      capacityUtilization: widget.existingFacility?.capacityUtilization ?? 0.3,
      departments: widget.existingFacility?.departments ?? [],
      services: widget.existingFacility?.services ?? [],
      status: _status.toLowerCase(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: widget.existingFacility?.createdAt ?? now,
      lastUpdated: now,
      history: widget.existingFacility?.history ?? [],
    );

    final notifier = ref.read(facilityListProvider.notifier);

    if (_isEditing) {
      notifier.updateFacility(facility);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Facility updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      notifier.addFacility(facility);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🏥 Facility added successfully!'),
          backgroundColor: Colors.indigo,
        ),
      );
      Navigator.pop(context);
    }
  }
}
