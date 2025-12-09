// lib/src/screens/healthcare/healthcare_workers_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../config/app_theme.dart';
import '../../providers/healthcare_professional_provider.dart';
import '../../models/healthcare_professional_model.dart';
import 'healthcare_worker_detail_screen.dart';
import 'healthcare_worker_form_screen.dart';

class HealthcareWorkersScreen extends ConsumerStatefulWidget {
  const HealthcareWorkersScreen({super.key});

  @override
  ConsumerState<HealthcareWorkersScreen> createState() =>
      _HealthcareWorkersScreenState();
}

class _HealthcareWorkersScreenState
    extends ConsumerState<HealthcareWorkersScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final professionals = ref.watch(healthcareProfessionalListProvider);
    final filteredList = professionals.where((p) {
      final matchesName = p.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesFilter =
          _selectedFilter == 'All' ||
          p.role.toLowerCase() == _selectedFilter.toLowerCase() ||
          (p.isActive && _selectedFilter == 'Active') ||
          (!p.isActive && _selectedFilter == 'On Leave');
      return matchesName && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Column(
        children: [
          // Search field with filter button inline
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                Expanded(child: _buildSearchField()),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Ionicons.options_outline, color: AppTheme.primaryColor),
                  onPressed: _showFilterDialog,
                  tooltip: 'Filter',
                ),
              ],
            ),
          ),
          _buildFilterChips(),
          Expanded(
            child: filteredList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final professional = filteredList[index];
                      return _buildProfessionalCard(professional)
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.1, end: 0);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Ionicons.add_outline, color: Colors.white),
        label: Text(
          'Add Worker',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const HealthcareWorkerFormScreen(),
            ),
          );
        },
      ),
    );
  }

  // 🔍 Search bar
  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          prefixIcon: const Icon(Ionicons.search_outline, color: Colors.indigo),
          hintText: 'Search by name or specialization...',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  // 🩺 Filter chips
  Widget _buildFilterChips() {
    const filters = [
      'All',
      'Doctor',
      'Nurse',
      'Technician',
      'Active',
      'On Leave',
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(filter),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.indigo,
                fontWeight: FontWeight.w600,
              ),
              selectedColor: Colors.indigo,
              backgroundColor: Colors.white,
              onSelected: (selected) {
                setState(() => _selectedFilter = filter);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // 👩‍⚕️ Professional card
  Widget _buildProfessionalCard(HealthcareProfessional professional) {
    final isActive = professional.isActive;
    final color = AppTheme.primaryColor;

    return Card(
      elevation: 3,
      shadowColor: AppTheme.primaryColor.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  HealthcareWorkerDetailScreen(worker: professional),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: CircleAvatar(
            radius: 26,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
            child: Icon(
              _getRoleIcon(professional.role),
              color: AppTheme.primaryColor,
              size: 26,
            ),
          ),
          title: Text(
            professional.name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  professional.specialization ?? 'General',
                  style: GoogleFonts.poppins(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
                if (professional.phoneNumber != null)
                  Text(
                    professional.phoneNumber!,
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              professional.statusLabel,
              style: GoogleFonts.poppins(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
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

  // 📭 Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Ionicons.people_outline, size: 70, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No healthcare workers found',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting filters or add new workers',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Options',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  icon: const Icon(Ionicons.close_outline),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Ionicons.arrow_down_outline),
              title: const Text('Sort by Name'),
              onTap: () {
                // Sorting would be handled by provider if needed
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sorting by name')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Ionicons.time_outline),
              title: const Text('Sort by Role'),
              onTap: () {
                // Sorting would be handled by provider if needed
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sorting by role')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
