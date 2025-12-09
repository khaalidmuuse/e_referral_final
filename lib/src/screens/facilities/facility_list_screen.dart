import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

import '../../config/app_theme.dart';
import '../../models/facility_model.dart';
import '../../providers/facility_provider.dart';
import '../status/facility_status_screen.dart';
import 'facility_detail_screen.dart';
import 'facility_form_screen.dart';

class FacilityListScreen extends ConsumerStatefulWidget {
  final String currentUserRole;

  const FacilityListScreen({super.key, this.currentUserRole = 'admin'});

  @override
  ConsumerState<FacilityListScreen> createState() => _FacilityListScreenState();
}

class _FacilityListScreenState extends ConsumerState<FacilityListScreen> {
  String searchQuery = '';
  String sortOption = 'Name (A–Z)';

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilityListProvider);
    final filtered = _applySearchAndSort(facilities);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          // Add filter button inline with search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            child: Row(
              children: [
                Expanded(child: _buildSearchBar()),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Ionicons.filter_outline, color: AppTheme.primaryColor),
                  tooltip: 'Sort & Filter',
                  onPressed: _showSortDialog,
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final facility = filtered[index];
                      return _buildFacilityCard(facility);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _canAddFacility()
          ? Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                backgroundColor: Colors.transparent,
                elevation: 0,
                icon: const Icon(Ionicons.add_outline, color: Colors.white),
                label: Text(
                  'Add Facility',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FacilityFormScreen(),
                    ),
                  );
                },
              ),
            )
          : null,
    );
  }

  bool _canAddFacility() {
    // Allow all users to add facilities
    return true;
  }

  List<Facility> _applySearchAndSort(List<Facility> list) {
    final q = searchQuery.toLowerCase().trim();

    var filtered = list.where((f) {
      return f.name.toLowerCase().contains(q) ||
          f.location.toLowerCase().contains(q) ||
          f.type.toLowerCase().contains(q);
    }).toList();

    switch (sortOption) {
      case 'Name (Z–A)':
        filtered.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'Utilization (High–Low)':
        filtered.sort(
          (a, b) => (b.capacityUtilization ?? 0).compareTo(
            a.capacityUtilization ?? 0,
          ),
        );
        break;
      case 'Utilization (Low–High)':
        filtered.sort(
          (a, b) => (a.capacityUtilization ?? 0).compareTo(
            b.capacityUtilization ?? 0,
          ),
        );
        break;
      default:
        filtered.sort((a, b) => a.name.compareTo(b.name));
    }
    return filtered;
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          icon: const Icon(Ionicons.search_outline, color: Colors.grey),
          hintText: 'Search facility...',
          border: InputBorder.none,
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Ionicons.close_outline),
                  onPressed: () => setState(() => searchQuery = ''),
                )
              : null,
        ),
        onChanged: (val) => setState(() => searchQuery = val),
      ),
    );
  }

  Widget _buildFacilityCard(Facility facility) {
    final pct = ((facility.capacityUtilization ?? 0) * 100).round();
    final color = _colorForOccupancy(facility.capacityUtilization ?? 0);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FacilityDetailScreen(facility: facility),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(Ionicons.business_outline, color: color),
        ),
        title: Text(
          facility.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${facility.type} • ${facility.location}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: (facility.capacityUtilization ?? 0).clamp(0.0, 1.0),
              backgroundColor: Colors.grey.shade200,
              color: color,
              minHeight: 6,
            ),
            const SizedBox(height: 4),
            Text(
              'Occupancy: $pct%',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Ionicons.pulse_outline, color: AppTheme.primaryColor),
          tooltip: 'View status',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FacilityStatusScreen(
                facilityId: facility.id,
                currentUserRole: widget.currentUserRole,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _colorForOccupancy(double value) {
    // Use only blue variations for occupancy
    if (value >= 0.9) return AppTheme.primaryColor;
    if (value >= 0.7) return AppTheme.primaryColor.withOpacity(0.9);
    if (value >= 0.4) return AppTheme.primaryColor.withOpacity(0.7);
    return AppTheme.primaryColor.withOpacity(0.5);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Ionicons.business_outline,
              size: 72,
              color: AppTheme.primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Facilities Found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adding a new facility or change your filters.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortDialog() {
    final options = [
      'Name (A–Z)',
      'Name (Z–A)',
      'Utilization (High–Low)',
      'Utilization (Low–High)',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sort Facilities',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Ionicons.close_outline),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: options.map((opt) {
                  final selected = sortOption == opt;
                  return ChoiceChip(
                    label: Text(opt),
                    selected: selected,
                    selectedColor: AppTheme.primaryColor,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black,
                    ),
                    onSelected: (_) {
                      setState(() => sortOption = opt);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddFacilityDialog(BuildContext context) {
    final nameController = TextEditingController();
    final typeController = TextEditingController();
    final locationController = TextEditingController();
    final capacityController = TextEditingController();

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Add New Facility',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Facility Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: typeController,
                  decoration: const InputDecoration(
                    labelText: 'Type (e.g. Hospital, Clinic)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: capacityController,
                  decoration: const InputDecoration(
                    labelText: 'Bed Count (optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Ionicons.save_outline),
                  label: const Text('Save Facility'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  onPressed: () {
                    if (nameController.text.isEmpty ||
                        typeController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Name and Type are required'),
                        ),
                      );
                      return;
                    }

                    final newFacility = Facility(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameController.text,
                      type: typeController.text,
                      location: locationController.text,
                      bedCount: int.tryParse(capacityController.text),
                      capacityUtilization: 0.0,
                      departments: [],
                      services: [],
                      history: [
                        {
                          'timestamp': DateTime.now().toIso8601String(),
                          'status': 'Facility created',
                          'updatedBy': widget.currentUserRole,
                        },
                      ],
                    );

                    ref
                        .read(facilityListProvider.notifier)
                        .addFacility(newFacility);
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '✅ ${newFacility.name} added successfully',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
