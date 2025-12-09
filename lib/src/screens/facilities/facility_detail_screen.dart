import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import '../../config/app_theme.dart';
import '../../models/facility_model.dart';
import '../../providers/facility_provider.dart';
import '../../providers/healthcare_professional_provider.dart';
import '../healthcare/healthcare_worker_detail_screen.dart';

class FacilityDetailScreen extends ConsumerWidget {
  final Facility facility;
  final String currentUserRole;

  const FacilityDetailScreen({
    super.key,
    required this.facility,
    this.currentUserRole = 'admin',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _colorForOccupancy(facility.capacityUtilization ?? 0);
    final pct = ((facility.capacityUtilization ?? 0) * 100).round();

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
          facility.name,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_canEditStatus())
            IconButton(
              icon: const Icon(Ionicons.create_outline, color: Colors.white),
              tooltip: 'Update Occupancy',
              onPressed: () => _showUpdateDialog(context, ref),
            ),
        ],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(color, pct),
            const SizedBox(height: 16),
            _buildInfoSection(),
            const SizedBox(height: 16),
            _buildListSection('Departments', facility.departments),
            const SizedBox(height: 12),
            _buildListSection('Services', facility.services),
            const SizedBox(height: 16),
            _buildHealthcareWorkersSection(ref, context),
            const SizedBox(height: 20),
            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  // 🔹 Header: facility type and occupancy
  Widget _buildHeaderCard(Color color, int pct) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.15),
                child: Icon(Ionicons.business_outline, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${facility.type} • ${facility.location}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  facility.status.toUpperCase(),
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: (facility.capacityUtilization ?? 0).clamp(0.0, 1.0),
            backgroundColor: Colors.grey.shade200,
            color: color,
            minHeight: 8,
          ),
          const SizedBox(height: 6),
          Text(
            'Occupancy: $pct%',
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  // 🔹 Info Section
  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Facility Details',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          _infoRow(Ionicons.call_outline, facility.contactNumber ?? 'N/A'),
          const SizedBox(height: 6),
          _infoRow(Ionicons.mail_outline, facility.email ?? 'N/A'),
          const SizedBox(height: 6),
          _infoRow(
            Ionicons.bed_outline,
            facility.bedCount != null
                ? 'Bed Count: ${facility.bedCount}'
                : 'Bed Count: N/A',
          ),
          if (facility.notes != null && facility.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Ionicons.document_text_outline, facility.notes!),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    );
  }

  // 🔹 Departments / Services
  Widget _buildListSection(String title, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Text(
              'No $title available',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          if (items.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: items
                  .map(
                    (e) => Chip(
                      label: Text(e),
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      labelStyle: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  // 🔹 Healthcare Workers Section
  Widget _buildHealthcareWorkersSection(WidgetRef ref, BuildContext context) {
    final healthcareWorkers = ref.watch(healthcareProfessionalListProvider);
    final facilityWorkers = healthcareWorkers
        .where((w) => w.facilityId == facility.id)
        .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Healthcare Workers',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              Text(
                '${facilityWorkers.length}',
                style: GoogleFonts.poppins(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (facilityWorkers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'No healthcare workers assigned to this facility',
                style: TextStyle(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ),
          if (facilityWorkers.isNotEmpty)
            ...facilityWorkers.map((worker) {
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          HealthcareWorkerDetailScreen(worker: worker),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryColor.withOpacity(
                          0.15,
                        ),
                        child: Icon(
                          _getRoleIcon(worker.role),
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              worker.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${worker.roleDisplayName}${worker.specialization != null ? ' • ${worker.specialization}' : ''}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: worker.isActive
                              ? AppTheme.successColor.withOpacity(0.15)
                              : Colors.grey.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          worker.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            color: worker.isActive
                                ? AppTheme.successColor
                                : Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Ionicons.chevron_forward,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'doctor':
        return Ionicons.medkit_outline;
      case 'nurse':
        return Ionicons.heart_outline;
      case 'technician':
        return Ionicons.flask_outline;
      default:
        return Ionicons.person_outline;
    }
  }

  // 🔹 History Section
  Widget _buildHistorySection() {
    final history = facility.history ?? [];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Activity History',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Text(
              'No activity recorded',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          if (history.isNotEmpty)
            Column(
              children: history.reversed.map((entry) {
                final ts =
                    DateTime.tryParse(entry['timestamp'] ?? '') ??
                    DateTime.now();
                final status = entry['status'] ?? 'Updated';
                final updatedBy = entry['updatedBy'] ?? 'System';
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Ionicons.time_outline,
                    color: AppTheme.primaryColor,
                  ),
                  title: Text(
                    status,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${ts.toLocal()} • by $updatedBy',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  bool _canEditStatus() {
    final role = currentUserRole.toLowerCase();
    return role == 'admin' || role == 'doctor';
  }

  void _showUpdateDialog(BuildContext context, WidgetRef ref) {
    double newValue = facility.capacityUtilization ?? 0.5;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setInner) {
            return AlertDialog(
              title: Text('Update ${facility.name} Occupancy'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Adjust occupancy percentage'),
                  const SizedBox(height: 12),
                  Slider(
                    value: newValue,
                    min: 0,
                    max: 1,
                    divisions: 100,
                    label: '${(newValue * 100).round()}%',
                    activeColor: AppTheme.primaryColor,
                    onChanged: (v) => setInner(() => newValue = v),
                  ),
                  const SizedBox(height: 8),
                  Text('${(newValue * 100).round()}%'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                  ),
                  onPressed: () {
                    final now = DateTime.now();
                    final updatedHistory = <Map<String, dynamic>>[
                      ...(facility.history ?? []),
                      {
                        'timestamp': now.toIso8601String(),
                        'status': 'Occupancy ${(newValue * 100).round()}%',
                        'updatedBy': currentUserRole,
                      },
                    ];
                    final updated = facility.copyWith(
                      capacityUtilization: newValue,
                      lastUpdated: now,
                      history: updatedHistory,
                    );

                    ref
                        .read(facilityListProvider.notifier)
                        .updateFacility(updated);

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '✅ ${facility.name} updated to ${(newValue * 100).round()}% occupancy',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Color _colorForOccupancy(double value) {
    // Use only blue variations
    if (value >= 0.9) return AppTheme.primaryColor;
    if (value >= 0.7) return AppTheme.primaryColor.withOpacity(0.9);
    if (value >= 0.4) return AppTheme.primaryColor.withOpacity(0.7);
    return AppTheme.primaryColor.withOpacity(0.5);
  }
}
