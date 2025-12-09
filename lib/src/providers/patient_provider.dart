import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/patient_model.dart';

// StateNotifier for patient list
class PatientListNotifier extends StateNotifier<List<Patient>> {
  PatientListNotifier() : super(_getMockPatients());

  static List<Patient> _getMockPatients() {
    final now = DateTime.now();
    return [
      Patient(
        id: 'patient_1',
        fullName: 'John Smith',
        age: 45,
        gender: 'male',
        phoneNumber: '+1-555-1001',
        email: 'john.smith@email.com',
        address: '123 Oak Street, City, State 12345',
        emergencyContact: 'Jane Smith',
        emergencyPhone: '+1-555-1002',
        medicalHistory: 'Hypertension, Diabetes Type 2',
        allergies: 'Penicillin, Shellfish',
        currentMedications: 'Metformin, Lisinopril',
        bloodType: 'A+',
        dateOfBirth: DateTime(1979, 3, 15),
        createdAt: now.subtract(const Duration(days: 30)),
        isActive: true,
      ),
      Patient(
        id: 'patient_2',
        fullName: 'Sarah Johnson',
        age: 32,
        gender: 'female',
        phoneNumber: '+1-555-1003',
        email: 'sarah.johnson@email.com',
        address: '456 Pine Avenue, City, State 12346',
        emergencyContact: 'Mike Johnson',
        emergencyPhone: '+1-555-1004',
        medicalHistory: 'Asthma, Seasonal Allergies',
        allergies: 'Pollen, Dust',
        currentMedications: 'Albuterol, Fluticasone',
        bloodType: 'O-',
        dateOfBirth: DateTime(1992, 7, 22),
        createdAt: now.subtract(const Duration(days: 15)),
        isActive: true,
      ),
      Patient(
        id: 'patient_3',
        fullName: 'Robert Davis',
        age: 67,
        gender: 'male',
        phoneNumber: '+1-555-1005',
        email: 'robert.davis@email.com',
        address: '789 Maple Drive, City, State 12347',
        emergencyContact: 'Linda Davis',
        emergencyPhone: '+1-555-1006',
        medicalHistory: 'Heart Disease, Arthritis, High Cholesterol',
        allergies: 'None known',
        currentMedications: 'Atorvastatin, Metoprolol, Ibuprofen',
        bloodType: 'B+',
        dateOfBirth: DateTime(1957, 11, 8),
        createdAt: now.subtract(const Duration(days: 45)),
        isActive: true,
      ),
      Patient(
        id: 'patient_4',
        fullName: 'Emily Wilson',
        age: 28,
        gender: 'female',
        phoneNumber: '+1-555-1007',
        email: 'emily.wilson@email.com',
        address: '321 Elm Street, City, State 12348',
        emergencyContact: 'David Wilson',
        emergencyPhone: '+1-555-1008',
        medicalHistory: 'Migraine, Anxiety',
        allergies: 'Latex',
        currentMedications: 'Sumatriptan, Sertraline',
        bloodType: 'AB+',
        dateOfBirth: DateTime(1996, 4, 12),
        createdAt: now.subtract(const Duration(days: 20)),
        isActive: true,
      ),
      Patient(
        id: 'patient_5',
        fullName: 'Michael Brown',
        age: 55,
        gender: 'male',
        phoneNumber: '+1-555-1009',
        email: 'michael.brown@email.com',
        address: '654 Cedar Lane, City, State 12349',
        emergencyContact: 'Susan Brown',
        emergencyPhone: '+1-555-1010',
        medicalHistory: 'Prostate Cancer (in remission), Osteoporosis',
        allergies: 'Contrast dye',
        currentMedications: 'Calcium, Vitamin D, Tamoxifen',
        bloodType: 'A-',
        dateOfBirth: DateTime(1969, 9, 3),
        createdAt: now.subtract(const Duration(days: 60)),
        isActive: true,
      ),
      Patient(
        id: 'patient_6',
        fullName: 'Lisa Garcia',
        age: 41,
        gender: 'female',
        phoneNumber: '+1-555-1011',
        email: 'lisa.garcia@email.com',
        address: '987 Birch Road, City, State 12350',
        emergencyContact: 'Carlos Garcia',
        emergencyPhone: '+1-555-1012',
        medicalHistory: 'Hypothyroidism, Depression',
        allergies: 'Sulfa drugs',
        currentMedications: 'Levothyroxine, Fluoxetine',
        bloodType: 'O+',
        dateOfBirth: DateTime(1983, 12, 18),
        createdAt: now.subtract(const Duration(days: 10)),
        isActive: true,
      ),
    ];
  }

  void addPatient(Patient patient) {
    state = [...state, patient];
  }

  void removePatient(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void updatePatient(Patient updatedPatient) {
    state = state.map((p) => p.id == updatedPatient.id ? updatedPatient : p).toList();
  }

  void togglePatientStatus(String id) {
    state = state.map((p) {
      if (p.id == id) {
        return p.copyWith(isActive: !p.isActive);
      }
      return p;
    }).toList();
  }

  List<Patient> getPatientsByAgeGroup(String ageGroup) {
    return state.where((p) => p.ageGroup.toLowerCase() == ageGroup.toLowerCase()).toList();
  }

  List<Patient> getPatientsByGender(String gender) {
    return state.where((p) => p.gender.toLowerCase() == gender.toLowerCase()).toList();
  }

  List<Patient> getActivePatients() {
    return state.where((p) => p.isActive).toList();
  }

  List<Patient> getPatientsWithAllergies() {
    return state.where((p) => p.hasAllergies).toList();
  }

  List<Patient> searchPatients(String query) {
    if (query.isEmpty) return state;
    final lowercaseQuery = query.toLowerCase();
    return state.where((p) {
      return p.fullName.toLowerCase().contains(lowercaseQuery) ||
             p.email?.toLowerCase().contains(lowercaseQuery) == true ||
             p.phoneNumber?.toLowerCase().contains(lowercaseQuery) == true;
    }).toList();
  }
}

// Provider
final patientListProvider = StateNotifierProvider<PatientListNotifier, List<Patient>>((ref) {
  return PatientListNotifier();
});

// Filtered providers
final activePatientsProvider = Provider<List<Patient>>((ref) {
  final notifier = ref.watch(patientListProvider.notifier);
  return notifier.getActivePatients();
});

final pediatricPatientsProvider = Provider<List<Patient>>((ref) {
  final notifier = ref.watch(patientListProvider.notifier);
  return notifier.getPatientsByAgeGroup('pediatric');
});

final adultPatientsProvider = Provider<List<Patient>>((ref) {
  final notifier = ref.watch(patientListProvider.notifier);
  return notifier.getPatientsByAgeGroup('adult');
});

final seniorPatientsProvider = Provider<List<Patient>>((ref) {
  final notifier = ref.watch(patientListProvider.notifier);
  return notifier.getPatientsByAgeGroup('senior');
});

final patientsWithAllergiesProvider = Provider<List<Patient>>((ref) {
  final notifier = ref.watch(patientListProvider.notifier);
  return notifier.getPatientsWithAllergies();
});
