import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class EditPatientScreen extends StatefulWidget {
  final String patientId;
  final String name;
  final String phone;
  final String gender;
  final String address;

  const EditPatientScreen({
    super.key,
    required this.patientId,
    required this.name,
    required this.phone,
    required this.gender,
    required this.address,
  });

  @override
  State<EditPatientScreen> createState() => _EditPatientScreenState();
}

class _EditPatientScreenState extends State<EditPatientScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  String? _gender;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _phoneController = TextEditingController(text: widget.phone);
    _addressController = TextEditingController(text: widget.address);
    _gender = widget.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient details updated successfully!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Patient"),
        actions: [
          IconButton(
            onPressed: _saveChanges,
            icon: const Icon(Ionicons.checkmark),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 🧍‍♂️ Patient ID Display
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.indigo[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Ionicons.id_card_outline, color: Colors.indigo),
                    const SizedBox(width: 10),
                    Text(
                      "Patient ID: ${widget.patientId}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),

              // 🧾 Name Field
              _buildTextField(
                controller: _nameController,
                label: "Full Name",
                icon: Ionicons.person_outline,
                validator: (v) =>
                    v!.isEmpty ? "Please enter patient's name" : null,
              ),

              // 📞 Phone Field
              _buildTextField(
                controller: _phoneController,
                label: "Phone Number",
                icon: Ionicons.call_outline,
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v!.isEmpty ? "Please enter patient's phone" : null,
              ),

              // 🚻 Gender Dropdown
              _buildGenderDropdown(),

              // 🏠 Address Field
              _buildTextField(
                controller: _addressController,
                label: "Address",
                icon: Ionicons.home_outline,
                validator: (v) =>
                    v!.isEmpty ? "Please enter patient's address" : null,
              ),

              const SizedBox(height: 30),

              // 💾 Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveChanges,
                  icon: const Icon(Ionicons.save_outline),
                  label: const Text(
                    "Save Changes",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  // 📋 Reusable text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.indigo),
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // 🚻 Gender Dropdown
  Widget _buildGenderDropdown() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        value: _gender,
        decoration: const InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(Ionicons.male_female_outline, color: Colors.indigo),
          labelText: "Gender",
        ),
        items: const [
          DropdownMenuItem(value: "Male", child: Text("Male")),
          DropdownMenuItem(value: "Female", child: Text("Female")),
          DropdownMenuItem(value: "Other", child: Text("Other")),
        ],
        onChanged: (value) {
          setState(() {
            _gender = value;
          });
        },
        validator: (v) => v == null ? "Please select gender" : null,
      ),
    );
  }
}
