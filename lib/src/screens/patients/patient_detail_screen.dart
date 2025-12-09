// lib/src/screens/patients/patient_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

import '../../config/app_theme.dart';
import 'edit_patient_screen.dart';

class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  final String name;
  final String phone;
  final String gender;
  final String address;

  const PatientDetailScreen({
    super.key,
    required this.patientId,
    required this.name,
    required this.phone,
    required this.gender,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    final isFemale = gender.toLowerCase() == 'female';
    final Color accentColor = AppTheme.primaryColor;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        leading: IconButton(
          icon: const Icon(Ionicons.chevron_back, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Patient Details',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Ionicons.create_outline, color: Colors.white),
            tooltip: 'Edit Patient',
            onPressed: () => _openEdit(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile header
            _profileHeader(accentColor),

            const SizedBox(height: 20),

            // Contact & identifiers
            _sectionCard(
              title: 'Contact & Identifiers',
              icon: Ionicons.call_outline,
              children: [
                _infoRow(Ionicons.id_card_outline, 'Patient ID', patientId),
                const SizedBox(height: 10),
                _infoRow(
                  Ionicons.call_outline,
                  'Phone',
                  phone.isNotEmpty ? phone : 'N/A',
                ),
                const SizedBox(height: 10),
                _infoRow(
                  Ionicons.location_outline,
                  'Address',
                  address.isNotEmpty ? address : 'N/A',
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Medical summary
            _sectionCard(
              title: 'Medical Summary',
              icon: Ionicons.medkit_outline,
              children: [
                _infoRow(Ionicons.heart_outline, 'Health Status', 'Stable'),
                const SizedBox(height: 10),
                _infoRow(Ionicons.water_outline, 'Blood Type', 'Not set'),
                const SizedBox(height: 10),
                _infoRow(Ionicons.alert_circle, 'Allergies', 'None recorded'),
              ],
            ),

            const SizedBox(height: 16),

            // Recent activity / timeline
            _sectionCard(
              title: 'Recent Activity',
              icon: Ionicons.time_outline,
              children: [
                _timelineItem(
                  'Visited General Clinic',
                  '2 weeks ago',
                  accentColor,
                ),
                const Divider(),
                _timelineItem(
                  'Referred to Cardiology',
                  '1 month ago',
                  accentColor,
                ),
                const Divider(),
                _timelineItem('Profile updated', '3 months ago', accentColor),
              ],
            ),

            const SizedBox(height: 20),

            // Attachments placeholder
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Ionicons.document_attach_outline,
                          color: Colors.grey[700],
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Attachments',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No documents uploaded yet. You will be able to view PDFs and images here.',
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Upload feature not implemented (placeholder)',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Ionicons.cloud_upload_outline),
                        label: const Text('Upload Document'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),

      // Floating actions: Edit and New Referral
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'edit_patient',
            backgroundColor: AppTheme.primaryColor,
            label: Text(
              'Edit',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            icon: const Icon(Ionicons.create_outline),
            onPressed: () => _openEdit(context),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'new_referral',
            backgroundColor: Colors.green,
            label: Text(
              'New Referral',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            icon: const Icon(Ionicons.send_outline),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Open referral form (placeholder)'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _profileHeader(Color accentColor) {
    final isFemale = gender.toLowerCase() == 'female';
    final genderIcon = isFemale ? Ionicons.female : Ionicons.male;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 46,
              backgroundColor: accentColor.withOpacity(0.12),
              child: Icon(genderIcon, color: accentColor, size: 48),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                gender,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.grey[800]),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String text) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.indigo.withOpacity(0.08),
          child: Icon(icon, color: AppTheme.primaryColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timelineItem(String title, String timeAgo, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(Ionicons.time_outline, color: accent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
            ),
          ),
          Text(
            timeAgo,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditPatientScreen(
          patientId: patientId,
          name: name,
          phone: phone,
          gender: gender,
          address: address,
        ),
      ),
    );
  }
}
