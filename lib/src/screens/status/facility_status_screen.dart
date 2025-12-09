// lib/src/screens/status/facility_status_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import '../../config/app_theme.dart';
import '../../providers/facility_provider.dart';
import '../../models/facility_model.dart';
import '../facilities/facility_detail_screen.dart';

class FacilityStatusScreen extends ConsumerStatefulWidget {
  final String facilityId;
  final String currentUserRole;

  const FacilityStatusScreen({
    super.key,
    required this.facilityId,
    this.currentUserRole = 'admin',
  });

  @override
  ConsumerState<FacilityStatusScreen> createState() =>
      _FacilityStatusScreenState();
}

class _FacilityStatusScreenState extends ConsumerState<FacilityStatusScreen> {
  String searchQuery = '';
  String selectedFilter = 'All';

  List<Facility> _applySearchFilter(List<Facility> list) {
    final q = searchQuery.trim().toLowerCase();
    return list.where((f) {
      final matchesSearch =
          q.isEmpty ||
          f.name.toLowerCase().contains(q) ||
          f.location.toLowerCase().contains(q) ||
          f.services.any((s) => s.toLowerCase().contains(q)) ||
          f.departments.any((d) => d.toLowerCase().contains(q));
      final occupancyLabel = _occupancyLabelForFacility(f).toLowerCase();
      final matchesFilter =
          selectedFilter == 'All' ||
          occupancyLabel == selectedFilter.toLowerCase();
      return matchesSearch && matchesFilter;
    }).toList();
  }

  String _facilityTypeLabel(Facility f) {
    final t = f.type.trim().toLowerCase();
    switch (t) {
      case 'hospital':
        return 'Hospital';
      case 'clinic':
        return 'Clinic';
      case 'laboratory':
        return 'Laboratory';
      case 'rehab':
        return 'Rehab';
      default:
        return t.isEmpty
            ? 'Facility'
            : '${t[0].toUpperCase()}${t.substring(1)}';
    }
  }

  String _occupancyLabelForFacility(Facility f) {
    final pct = (f.capacityUtilization ?? 0) * 100;
    if (pct >= 90) return 'Full';
    if (pct >= 70) return 'Nearly Full';
    if (pct >= 40) return 'Moderate';
    return 'Available';
  }

  Color _colorForOccupancyLabel(String label) {
    // Use only blue variations
    switch (label.toLowerCase()) {
      case 'full':
        return AppTheme.primaryColor;
      case 'nearly full':
        return AppTheme.primaryColor.withOpacity(0.9);
      case 'moderate':
        return AppTheme.primaryColor.withOpacity(0.7);
      default:
        return AppTheme.primaryColor.withOpacity(0.5);
    }
  }

  String _formatOccupancyText(Facility f) {
    final capacity = f.bedCount;
    final pct = ((f.capacityUtilization ?? 0) * 100).round();
    final occupied = (capacity != null && f.capacityUtilization != null)
        ? (capacity * (f.capacityUtilization ?? 0)).round()
        : null;
    if (capacity != null && occupied != null)
      return '$occupied / $capacity • $pct%';
    if (capacity != null) return 'Capacity: $capacity • $pct%';
    return '$pct%';
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilityListProvider);
    final list = facilities
        .where(
          (f) => widget.facilityId.isEmpty ? true : f.id == widget.facilityId,
        )
        .toList();
    final filtered = _applySearchFilter(list);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppTheme.primaryColor,
        title: const Text(
          'Facility Status',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.filter_outline, color: Colors.white),
            onPressed: _showFilterDialog,
            tooltip: 'Filter by occupancy',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: filtered.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final f = filtered[index];
                      return _buildFacilityCard(f);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          icon: const Icon(Ionicons.search_outline, color: Colors.grey),
          hintText: 'Search facility, location, service...',
          border: InputBorder.none,
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Ionicons.close_outline),
                  onPressed: () => setState(() => searchQuery = ''),
                )
              : null,
        ),
        onChanged: (value) => setState(() => searchQuery = value),
      ),
    );
  }

  Widget _buildFacilityCard(Facility facility) {
    final label = _occupancyLabelForFacility(facility);
    final statusColor = _colorForOccupancyLabel(label);
    final typeLabel = _facilityTypeLabel(facility);
    final occupancyPct = ((facility.capacityUtilization ?? 0) * 100)
        .clamp(0, 100)
        .toDouble();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FacilityDetailScreen(facility: facility),
            ),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Ionicons.business_outline,
            color: AppTheme.primaryColor,
            size: 26,
          ),
        ),
        title: Text(
          facility.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text(typeLabel, style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: occupancyPct / 100,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatOccupancyText(facility),
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_canEditStatus())
                  IconButton(
                    icon: const Icon(
                      Ionicons.create_outline,
                      color: Colors.indigo,
                    ),
                    tooltip: 'Update status',
                    onPressed: () => _showUpdateDialog(facility),
                  ),
                Icon(Ionicons.chevron_forward, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _canEditStatus() {
    final role = widget.currentUserRole.toLowerCase();
    return role == 'admin' || role == 'doctor';
  }

  void _showUpdateDialog(Facility facility) {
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
                  const Text('Adjust current occupancy percentage'),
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
                        'updatedBy': widget.currentUserRole,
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Ionicons.business_outline,
              size: 72,
              color: AppTheme.primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            const Text(
              'No matching facilities',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try clearing filters or add a new facility from the Facilities screen.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    final filters = ['All', 'Available', 'Moderate', 'Nearly Full', 'Full'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter by occupancy',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: const Icon(Ionicons.close_outline),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: filters.map((f) {
                final isSelected = selectedFilter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                  onSelected: (_) => setState(() => selectedFilter = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                minimumSize: const Size(double.infinity, 45),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }
}
