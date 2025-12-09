import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/facility_model.dart';

/// StateNotifier manages the list of facilities
class FacilityListNotifier extends StateNotifier<List<Facility>> {
  FacilityListNotifier() : super(_mockFacilities());

  /// --- Mock Facilities for demo/testing ---
  static List<Facility> _mockFacilities() {
    final now = DateTime.now();
    return [
      Facility(
        id: 'facility_1',
        name: 'Kajiado General Hospital',
        type: 'Hospital',
        location: 'Kajiado Town',
        email: 'info@kajiadohospital.org',
        contactNumber: '+254700123456',
        bedCount: 200,
        capacityUtilization: 0.75,
        departments: ['Emergency', 'ICU', 'Surgery', 'Outpatient'],
        services: ['X-Ray', 'Maternity', 'Pharmacy', 'Laboratory'],
        status: 'Open',
        notes: 'Main county hospital serving rural and urban populations.',
        history: [
          {
            'timestamp': now.subtract(const Duration(days: 5)).toIso8601String(),
            'status': 'Facility created',
            'updatedBy': 'Admin'
          },
          {
            'timestamp': now.subtract(const Duration(days: 1)).toIso8601String(),
            'status': 'Occupancy updated to 75%',
            'updatedBy': 'Doctor'
          },
        ],
        createdAt: now.subtract(const Duration(days: 5)),
        lastUpdated: now,
      ),
      Facility(
        id: 'facility_2',
        name: 'Oloitokitok Health Center',
        type: 'Clinic',
        location: 'Oloitokitok',
        email: 'oloitokitok@health.go.ke',
        contactNumber: '+254711234567',
        bedCount: 60,
        capacityUtilization: 0.45,
        departments: ['General', 'Maternity'],
        services: ['Consultation', 'Vaccination', 'Outreach'],
        status: 'Open',
        notes: 'Community health center providing basic outpatient services.',
        history: [
          {
            'timestamp': now.subtract(const Duration(days: 3)).toIso8601String(),
            'status': 'Capacity set to 45%',
            'updatedBy': 'Admin'
          },
        ],
        createdAt: now.subtract(const Duration(days: 3)),
        lastUpdated: now,
      ),
      Facility(
        id: 'facility_3',
        name: 'Isinya Diagnostic Laboratory',
        type: 'Laboratory',
        location: 'Isinya Town',
        email: 'contact@isiniyalab.org',
        contactNumber: '+254722987654',
        bedCount: 0,
        capacityUtilization: 0.3,
        departments: ['Diagnostics', 'Research'],
        services: ['Blood Tests', 'X-Ray', 'COVID Screening'],
        status: 'Open',
        notes: 'Specialized lab for diagnostics and community screening.',
        history: [
          {
            'timestamp': now.subtract(const Duration(days: 2)).toIso8601String(),
            'status': 'Facility created',
            'updatedBy': 'System'
          },
        ],
        createdAt: now.subtract(const Duration(days: 2)),
        lastUpdated: now,
      ),
    ];
  }

  /// --- Add a new facility ---
  void addFacility(Facility newFacility) {
    final now = DateTime.now();
    // Generate a new ID if the facility has a temporary ID or empty ID
    final facilityId = (newFacility.id.isEmpty || newFacility.id.startsWith('temp_'))
        ? 'facility_${DateTime.now().millisecondsSinceEpoch}'
        : newFacility.id;
    
    final updatedFacility = newFacility.copyWith(
      id: facilityId,
      createdAt: now,
      lastUpdated: now,
      history: [
        {
          'timestamp': now.toIso8601String(),
          'status': 'Facility added',
          'updatedBy': 'Admin',
        }
      ],
    );
    state = [...state, updatedFacility];
  }

  /// --- Update facility details ---
  void updateFacility(Facility updatedFacility) {
    final now = DateTime.now();
    final updatedHistory = [
      ...(updatedFacility.history ?? <Map<String, dynamic>>[]),
      {
        'timestamp': now.toIso8601String(),
        'status': 'Facility details updated',
        'updatedBy': 'Admin',
      }
    ].cast<Map<String, dynamic>>();

    final facilityToSave = updatedFacility.copyWith(
      lastUpdated: now,
      history: updatedHistory,
    );

    state = [
      for (final f in state)
        if (f.id == facilityToSave.id) facilityToSave else f
    ];
  }

  /// --- Delete facility by ID ---
  void deleteFacility(String id) {
    state = state.where((f) => f.id != id).toList();
  }

  /// --- Toggle facility open/closed ---
  void toggleFacilityStatus(String id) {
    state = state.map((f) {
      if (f.id == id) {
        final newStatus = f.status.toLowerCase() == 'open' ? 'Closed' : 'Open';
        final updatedHistory = [
          ...(f.history ?? <Map<String, dynamic>>[]),
          {
            'timestamp': DateTime.now().toIso8601String(),
            'status': 'Status changed to $newStatus',
            'updatedBy': 'Admin',
          }
        ].cast<Map<String, dynamic>>();

        return f.copyWith(status: newStatus, history: updatedHistory);
      }
      return f;
    }).toList();
  }

  /// --- Simulate real-time facility data refresh ---
  void refreshFacilityStatus() {
    final random = Random();
    state = state.map((f) {
      final newUtilization = (f.capacityUtilization ?? 0) +
          (random.nextDouble() * 0.2 - 0.1); // ±10% fluctuation
      final boundedUtilization =
      newUtilization.clamp(0.0, 1.0); // keep between 0–1

      final updatedHistory = [
        ...(f.history ?? <Map<String, dynamic>>[]),
        {
          'timestamp': DateTime.now().toIso8601String(),
          'status': 'Occupancy auto-updated to ${(boundedUtilization * 100).round()}%',
          'updatedBy': 'System',
        }
      ].cast<Map<String, dynamic>>();

      return f.copyWith(
        capacityUtilization: boundedUtilization,
        history: updatedHistory,
        lastUpdated: DateTime.now(),
      );
    }).toList();
  }

  /// --- Filter helpers ---
  List<Facility> get openFacilities =>
      state.where((f) => f.status.toLowerCase() == 'open').toList();

  List<Facility> get nearlyFullFacilities =>
      state.where((f) => (f.capacityUtilization ?? 0) >= 0.7).toList();

  List<Facility> get availableFacilities =>
      state.where((f) => (f.capacityUtilization ?? 0) < 0.4).toList();
}

/// Global provider for facilities
final facilityListProvider =
StateNotifierProvider<FacilityListNotifier, List<Facility>>(
      (ref) => FacilityListNotifier(),
);
