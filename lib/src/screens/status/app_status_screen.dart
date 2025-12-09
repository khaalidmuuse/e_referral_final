// lib/src/screens/status/app_status_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/app_theme.dart';
import '../../providers/referral_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/facility_provider.dart';
import '../../providers/healthcare_professional_provider.dart';
import '../../models/referral_model.dart';

// Import screens for navigation
import '../patients/patient_list_screen.dart';
import '../patients/patient_form_screen.dart';
import '../facilities/facility_list_screen.dart';
import '../referrals/referral_list_screen.dart';
import '../referrals/advanced_referral_screen.dart';
import '../healthcare/healthcare_workers_screen.dart';
import '../notifications/notification_screen.dart';

/// 📊 Comprehensive Dashboard - Main Hub for the E-Referral System
class AppStatusScreen extends ConsumerStatefulWidget {
  const AppStatusScreen({super.key});

  @override
  ConsumerState<AppStatusScreen> createState() => _AppStatusScreenState();
}

class _AppStatusScreenState extends ConsumerState<AppStatusScreen> {
  String _selectedTab = 'overview';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final tabs = [
      {'id': 'overview', 'label': 'Overview', 'icon': Ionicons.grid_outline},
      {'id': 'referrals', 'label': 'Referrals', 'icon': Ionicons.send_outline},
      {'id': 'patients', 'label': 'Patients', 'icon': Ionicons.people_outline},
      {
        'id': 'facilities',
        'label': 'Facilities',
        'icon': Ionicons.business_outline,
      },
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final isSelected = _selectedTab == tab['id'];
            return GestureDetector(
              onTap: () => setState(() => _selectedTab = tab['id'] as String),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      tab['icon'] as IconData,
                      size: 18,
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tab['label'] as String,
                      style: GoogleFonts.poppins(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 14,
                        color: isSelected
                            ? Colors.white
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 'overview':
        return _buildOverviewTab();
      case 'referrals':
        return _buildReferralsStatusTab();
      case 'patients':
        return _buildPatientsStatusTab();
      case 'facilities':
        return _buildFacilitiesStatusTab();
      default:
        return _buildOverviewTab();
    }
  }

  Widget _buildOverviewTab() {
    final referrals = ref.watch(referralListProvider);
    final patients = ref.watch(patientListProvider);
    final facilities = ref.watch(facilityListProvider);
    final healthcareWorkers = ref.watch(healthcareProfessionalListProvider);

    // Calculate referral statistics
    final approvedCount = referrals
        .where((r) => r.status.toLowerCase() == 'approved')
        .length;
    final rejectedCount = referrals
        .where((r) => r.status.toLowerCase() == 'rejected')
        .length;
    final pendingCount = referrals
        .where((r) => r.status.toLowerCase() == 'pending')
        .length;
    final completedCount = referrals
        .where((r) => r.status.toLowerCase() == 'completed')
        .length;
    final returnedCount = referrals
        .where((r) => r.status.toLowerCase() == 'returned')
        .length;

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh all data
        await Future.delayed(const Duration(seconds: 1));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Referrals',
                    referrals.length.toString(),
                    Ionicons.send_outline,
                    AppTheme.primaryColor,
                  ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Total Patients',
                    patients.length.toString(),
                    Ionicons.people_outline,
                    AppTheme.secondaryColor,
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Facilities',
                    facilities.length.toString(),
                    Ionicons.business_outline,
                    AppTheme.accentColor,
                  ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Health Workers',
                    healthcareWorkers.length.toString(),
                    Ionicons.medkit_outline,
                    AppTheme.primaryColor.withOpacity(0.8),
                  ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Access Cards
            Text(
              'Quick Access',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildQuickAccessGrid(),
            const SizedBox(height: 24),

            // Referral Status Breakdown
            Text(
              'Referral Status Breakdown',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildStatusCard(
              'Approved',
              approvedCount,
              AppTheme.primaryColor,
              Ionicons.checkmark_circle,
            ).animate().fadeIn(duration: 700.ms).slideX(begin: 0.1),
            const SizedBox(height: 8),
            _buildStatusCard(
              'Pending',
              pendingCount,
              AppTheme.warningColor,
              Ionicons.time_outline,
            ).animate().fadeIn(duration: 800.ms).slideX(begin: 0.1),
            const SizedBox(height: 8),
            _buildStatusCard(
              'Rejected',
              rejectedCount,
              AppTheme.errorColor,
              Ionicons.close_circle,
            ).animate().fadeIn(duration: 900.ms).slideX(begin: 0.1),
            const SizedBox(height: 8),
            _buildStatusCard(
              'Completed',
              completedCount,
              AppTheme.primaryColor,
              Ionicons.checkmark_done,
            ).animate().fadeIn(duration: 1000.ms).slideX(begin: 0.1),
            const SizedBox(height: 8),
            _buildStatusCard(
              'Returned',
              returnedCount,
              AppTheme.primaryColor,
              Ionicons.arrow_back_circle,
            ).animate().fadeIn(duration: 1100.ms).slideX(begin: 0.1),

            const SizedBox(height: 24),

            // Recent Activity
            Text(
              'Recent Activity',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildRecentActivityList(referrals.take(5).toList()),
          ],
        ),
      ),
    );
  }

  Widget _buildReferralsStatusTab() {
    final referrals = ref.watch(referralListProvider);
    final stats = ref.watch(referralStatisticsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistics Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total',
                  stats['totalCount'].toString(),
                  Ionicons.document_text_outline,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Urgent',
                  stats['urgentCount'].toString(),
                  Ionicons.flash_outline,
                  AppTheme.primaryColor.withOpacity(0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Pending',
                  stats['pendingCount'].toString(),
                  Ionicons.time_outline,
                  AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Approved',
                  (stats['statusCounts'] as Map)['Approved']?.toString() ?? '0',
                  Ionicons.checkmark_circle,
                  AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Status Distribution Chart
          _buildStatusDistributionChart(
            stats['statusCounts'] as Map<String, int>,
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsStatusTab() {
    final patients = ref.watch(patientListProvider);
    final activePatients = patients.where((p) => p.isActive).length;
    final inactivePatients = patients.length - activePatients;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Patients',
                  patients.length.toString(),
                  Ionicons.people_outline,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Active',
                  activePatients.toString(),
                  Ionicons.checkmark_circle,
                  AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Inactive',
                  inactivePatients.toString(),
                  Ionicons.close_circle,
                  AppTheme.primaryColor.withOpacity(0.6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'This Month',
                  patients.length.toString(),
                  Ionicons.calendar_outline,
                  AppTheme.accentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFacilitiesStatusTab() {
    final facilities = ref.watch(facilityListProvider);
    final openFacilities = facilities.where((f) => f.isOpen).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Facilities',
                  facilities.length.toString(),
                  Ionicons.business_outline,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Open',
                  openFacilities.toString(),
                  Ionicons.checkmark_circle,
                  AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    String status,
    int count,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count referrals',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            count.toString(),
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDistributionChart(Map<String, int> statusCounts) {
    final total = statusCounts.values.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) {
      return Container(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No referrals yet',
            style: GoogleFonts.poppins(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Distribution',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ...statusCounts.entries.map((entry) {
            final percentage = (entry.value / total * 100);
            final color = _getStatusColor(entry.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                        style: GoogleFonts.poppins(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: entry.value / total,
                      minHeight: 8,
                      backgroundColor: color.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildRecentActivityList(List<Referral> recentReferrals) {
    if (recentReferrals.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No recent activity',
            style: GoogleFonts.poppins(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: recentReferrals.map((referral) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getStatusColor(referral.status).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getStatusIcon(referral.status),
                  color: _getStatusColor(referral.status),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      referral.patientName,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${referral.status} • ${referral.toFacilityName}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _formatDate(referral.createdAt),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getStatusColor(String status) {
    // Use only blue variations for all statuses
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.primaryColor;
      case 'rejected':
        return AppTheme.primaryColor.withOpacity(0.6);
      case 'pending':
        return AppTheme.primaryColor.withOpacity(0.8);
      case 'completed':
        return AppTheme.primaryColor;
      case 'returned':
        return AppTheme.primaryColor;
      default:
        return AppTheme.primaryColor.withOpacity(0.5);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Ionicons.checkmark_circle;
      case 'rejected':
        return Ionicons.close_circle;
      case 'pending':
        return Ionicons.time_outline;
      case 'completed':
        return Ionicons.checkmark_done;
      case 'returned':
        return Ionicons.arrow_back_circle;
      default:
        return Ionicons.help_circle_outline;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Build Quick Access Grid
  Widget _buildQuickAccessGrid() {
    final quickAccessItems = [
      {
        'title': 'Patients',
        'icon': Ionicons.people_outline,
        'color': AppTheme.primaryColor,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PatientListScreen(showHeader: false)),
          );
        },
      },
      {
        'title': 'Facilities',
        'icon': Ionicons.business_outline,
        'color': AppTheme.accentColor,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FacilityListScreen()),
          );
        },
      },
      {
        'title': 'Referrals',
        'icon': Ionicons.send_outline,
        'color': AppTheme.secondaryColor,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReferralListScreen()),
          );
        },
      },
      {
        'title': 'Health Workers',
        'icon': Ionicons.medkit_outline,
        'color': AppTheme.primaryColor.withOpacity(0.8),
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HealthcareWorkersScreen()),
          );
        },
      },
      {
        'title': 'New Referral',
        'icon': Ionicons.add_circle_outline,
        'color': AppTheme.successColor,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdvancedReferralScreen()),
          );
        },
      },
      {
        'title': 'Add Patient',
        'icon': Ionicons.person_add_outline,
        'color': AppTheme.warningColor,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PatientFormScreen()),
          );
        },
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: quickAccessItems.length,
      itemBuilder: (context, index) {
        final item = quickAccessItems[index];
        return _buildQuickAccessCard(
          item['title'] as String,
          item['icon'] as IconData,
          item['color'] as Color,
          item['onTap'] as VoidCallback,
        ).animate().fadeIn(duration: 300.ms, delay: (index * 50).ms).scale(
          begin: const Offset(0.9, 0.9),
          duration: 300.ms,
          delay: (index * 50).ms,
        );
      },
    );
  }

  Widget _buildQuickAccessCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
