// lib/src/providers/healthcare_professional_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/healthcare_professional_model.dart';

/// 🧠 StateNotifier that manages the list of healthcare professionals (users)
class HealthcareProfessionalListNotifier
    extends StateNotifier<List<HealthcareProfessional>> {
  HealthcareProfessionalListNotifier() : super(_mockProfessionals());

  /// --- Mock Data (temporary until Firestore / API integration) ---
  static List<HealthcareProfessional> _mockProfessionals() {
    final now = DateTime.now();
    return [
      HealthcareProfessional(
        id: 'hp_1',
        name: 'Dr. Ahmed Hassan',
        role: 'doctor',
        email: 'ahmed.hassan@hospital.com',
        facilityId: 'facility_1',
        phoneNumber: '+1234567890',
        department: 'Cardiology',
        specialization: 'Interventional Cardiology',
        licenseNumber: 'MD123456',
        experienceYears: 8,
        lastActive: now.subtract(const Duration(minutes: 2)),
      ),
      HealthcareProfessional(
        id: 'hp_2',
        name: 'Nurse Amina Ibrahim',
        role: 'nurse',
        email: 'amina.ibrahim@hospital.com',
        facilityId: 'facility_1',
        phoneNumber: '+1234567891',
        department: 'Emergency',
        specialization: 'Emergency Care',
        licenseNumber: 'RN789012',
        experienceYears: 5,
        lastActive: now.subtract(const Duration(minutes: 10)),
      ),
      HealthcareProfessional(
        id: 'hp_3',
        name: 'Dr. Ali Mohammed',
        role: 'doctor',
        email: 'ali.mohammed@hospital.com',
        facilityId: 'facility_2',
        phoneNumber: '+1234567892',
        department: 'Surgery',
        specialization: 'General Surgery',
        licenseNumber: 'MD345678',
        experienceYears: 12,
        lastActive: now.subtract(const Duration(hours: 3)),
      ),
      HealthcareProfessional(
        id: 'hp_4',
        name: 'Yusuf Lab Technician',
        role: 'technician',
        email: 'yusuf.tech@hospital.com',
        facilityId: 'facility_1',
        phoneNumber: '+1234567893',
        department: 'Laboratory',
        specialization: 'Clinical Lab',
        licenseNumber: 'LT901234',
        experienceYears: 3,
        lastActive: now.subtract(const Duration(minutes: 30)),
      ),
      HealthcareProfessional(
        id: 'hp_5',
        name: 'Dr. Fatima Al-Zahra',
        role: 'doctor',
        email: 'fatima.alzahra@hospital.com',
        facilityId: 'facility_3',
        phoneNumber: '+1234567894',
        department: 'Pediatrics',
        specialization: 'Pediatric Cardiology',
        licenseNumber: 'MD567890',
        experienceYears: 6,
        lastActive: now.subtract(const Duration(hours: 1)),
      ),
      HealthcareProfessional(
        id: 'hp_6',
        name: 'Nurse Omar Khalil',
        role: 'nurse',
        email: 'omar.khalil@hospital.com',
        facilityId: 'facility_2',
        phoneNumber: '+1234567895',
        department: 'ICU',
        specialization: 'Critical Care',
        licenseNumber: 'RN123456',
        experienceYears: 7,
        lastActive: now.subtract(const Duration(minutes: 5)),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // 🔧 CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  /// ➕ Add a new healthcare professional
  void addProfessional(HealthcareProfessional professional) {
    if (professional.id.isEmpty || professional.name.isEmpty) {
      throw Exception('Invalid professional data');
    }
    state = [...state, professional];
  }

  /// 🗑 Remove professional by ID
  void removeProfessional(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  /// ✏️ Update professional
  void updateProfessional(HealthcareProfessional updated) {
    state = [
      for (final p in state)
        if (p.id == updated.id) updated else p,
    ];
  }

  /// 🔄 Toggle active/inactive status
  void toggleStatus(String id) {
    state = state.map((p) {
      if (p.id == id) {
        return p.copyWith(isActive: !p.isActive);
      }
      return p;
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // 🔍 FILTERS & SEARCH
  // ---------------------------------------------------------------------------

  List<HealthcareProfessional> getByRole(String role) {
    return state.where((p) => p.role.toLowerCase() == role.toLowerCase()).toList();
  }

  List<HealthcareProfessional> getByFacility(String facilityId) {
    return state.where((p) => p.facilityId == facilityId).toList();
  }

  List<HealthcareProfessional> getActive() {
    return state.where((p) => p.isActive).toList();
  }

  List<HealthcareProfessional> getOnline() {
    return state.where((p) => p.isOnline).toList();
  }

  List<HealthcareProfessional> search(String query) {
    final lower = query.toLowerCase();
    return state.where((p) {
      return p.name.toLowerCase().contains(lower) ||
          p.email.toLowerCase().contains(lower) ||
          (p.department?.toLowerCase().contains(lower) ?? false) ||
          (p.specialization?.toLowerCase().contains(lower) ?? false);
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // 📊 STATISTICS & REPORTING
  // ---------------------------------------------------------------------------

  Map<String, int> get countByRole {
    final Map<String, int> counts = {};
    for (final p in state) {
      final key = p.roleDisplayName;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, int> get countByFacility {
    final Map<String, int> counts = {};
    for (final p in state) {
      final key = p.facilityId;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  int get totalCount => state.length;
  int get activeCount => state.where((p) => p.isActive).length;
  int get onlineCount => state.where((p) => p.isOnline).length;

  double get averageExperience {
    if (state.isEmpty) return 0;
    final total = state.fold<int>(0, (sum, p) => sum + p.experienceYears);
    return total / state.length;
  }
}

// -----------------------------------------------------------------------------
// 🌐 RIVERPOD PROVIDERS
// -----------------------------------------------------------------------------

/// Main list provider
final healthcareProfessionalListProvider =
StateNotifierProvider<HealthcareProfessionalListNotifier, List<HealthcareProfessional>>(
        (ref) => HealthcareProfessionalListNotifier());

/// Filtered providers
final activeHealthcareProfessionalsProvider = Provider<List<HealthcareProfessional>>((ref) {
  final list = ref.watch(healthcareProfessionalListProvider);
  return list.where((p) => p.isActive).toList();
});

final doctorsProvider = Provider<List<HealthcareProfessional>>((ref) {
  final list = ref.watch(healthcareProfessionalListProvider);
  return list.where((p) => p.isDoctor).toList();
});

final nursesProvider = Provider<List<HealthcareProfessional>>((ref) {
  final list = ref.watch(healthcareProfessionalListProvider);
  return list.where((p) => p.isNurse).toList();
});

final techniciansProvider = Provider<List<HealthcareProfessional>>((ref) {
  final list = ref.watch(healthcareProfessionalListProvider);
  return list.where((p) => p.isTechnician).toList();
});

/// Stats provider for admin dashboard
final healthcareStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final notifier = ref.watch(healthcareProfessionalListProvider.notifier);
  return {
    'totalCount': notifier.totalCount,
    'activeCount': notifier.activeCount,
    'onlineCount': notifier.onlineCount,
    'averageExperience': notifier.averageExperience,
    'countByRole': notifier.countByRole,
    'countByFacility': notifier.countByFacility,
  };
});
