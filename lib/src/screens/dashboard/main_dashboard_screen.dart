// lib/src/screens/dashboard/main_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../services/auth_service.dart';
import '../../models/user_model.dart';

// Screens
import '../auth/login_screen.dart';
import '../patients/patient_list_screen.dart';
import '../patients/patient_form_screen.dart';
import '../facilities/facility_list_screen.dart';
import '../facilities/facility_form_screen.dart';
import '../referrals/referral_list_screen.dart';
import '../referrals/advanced_referral_screen.dart';
import '../healthcare/healthcare_workers_screen.dart';
import '../status/facility_status_screen.dart';
import '../status/app_status_screen.dart';
import '../settings/settings_screen.dart';
import '../notifications/notification_screen.dart';
import '../profile/profile_screen.dart';
import '../../config/app_theme.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  int _selectedIndex = 0;
  User? _currentUser;

  final List<String> _titles = [
    'Dashboard',
    'Patients',
    'Facilities',
    'Referrals',
    'Health Workers',
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService().getCurrentUser();
    if (mounted) setState(() => _currentUser = user);
  }

  void _onLogout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const AppStatusScreen(),
      const PatientListScreen(showHeader: false),
      const FacilityListScreen(),
      const ReferralListScreen(),
      const HealthcareWorkersScreen(),
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        elevation: 0,
        title: Text(
          _titles[_selectedIndex],
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Ionicons.menu_outline, color: Colors.white),
            tooltip: "Menu",
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Ionicons.notifications_outline,
                  color: Colors.white,
                ),
                tooltip: 'Notifications',
                onPressed: _openNotifications,
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      // ✅ Modern Drawer Menu
      drawer: _buildModernDrawer(),

      body: IndexedStack(index: _selectedIndex, children: pages),

      // ✅ Modern Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
          backgroundColor: Colors.white,
          elevation: 0,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 0
                    ? Ionicons.stats_chart
                    : Ionicons.stats_chart_outline,
              ),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 1 ? Ionicons.people : Ionicons.people_outline,
              ),
              label: 'Patients',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 2
                    ? Ionicons.business
                    : Ionicons.business_outline,
              ),
              label: 'Facilities',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 3 ? Ionicons.send : Ionicons.send_outline,
              ),
              label: 'Referrals',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 4 ? Ionicons.medkit : Ionicons.medkit_outline,
              ),
              label: 'Workers',
            ),
          ],
        ),
      ),

      floatingActionButton: _buildContextFab(context),
    );
  }

  // 🔹 Modern Drawer
  Widget _buildModernDrawer() {
    return Drawer(
      width: 280,
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header with Gradient
          Container(
            height: 200,
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(
                      Ionicons.person,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _currentUser?.name ?? 'Guest User',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentUser?.email ?? 'guest@example.com',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildModernDrawerItem(
                  Ionicons.stats_chart_outline,
                  'Dashboard',
                  0,
                ),
                _buildModernDrawerItem(Ionicons.people_outline, 'Patients', 1),
                _buildModernDrawerItem(
                  Ionicons.business_outline,
                  'Facilities',
                  2,
                ),
                _buildModernDrawerItem(Ionicons.send_outline, 'Referrals', 3),
                _buildModernDrawerItem(
                  Ionicons.medkit_outline,
                  'Health Workers',
                  4,
                ),
                const Divider(height: 32),
                _buildDrawerActionItem(
                  Ionicons.person_circle_outline,
                  'View Profile',
                  AppTheme.primaryColor,
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
                _buildDrawerActionItem(
                  Ionicons.settings_outline,
                  'Settings',
                  AppTheme.accentColor,
                  () {
                    Navigator.pop(context);
                    _openSettings();
                  },
                ),
                const SizedBox(height: 16),
                _buildDrawerActionItem(
                  Ionicons.log_out_outline,
                  'Logout',
                  AppTheme.errorColor,
                  _onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernDrawerItem(IconData icon, String title, int index) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryColor.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryColor.withOpacity(0.2)
                : AppTheme.textSecondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
            size: 22,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 15,
            color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
          ),
        ),
        onTap: () {
          setState(() => _selectedIndex = index);
          Navigator.pop(context);
        },
      ),
    ).animate().fadeIn(duration: 200.ms, delay: (index * 50).ms);
  }

  Widget _buildDrawerActionItem(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 15,
            color: AppTheme.textPrimary,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  // 🔹 Context-Aware FAB with Modern Design
  Widget? _buildContextFab(BuildContext context) {
    switch (_selectedIndex) {
      case 0:
        // Dashboard → Add Patient
        return Container(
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PatientFormScreen()),
              );
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            icon: const Icon(Ionicons.person_add_outline, color: Colors.white),
            label: Text(
              'Add Patient',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ).animate().scale(duration: 300.ms);

      case 1:
        // Patients → Add Patient
        return Container(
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PatientFormScreen()),
              );
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            icon: const Icon(Ionicons.person_add_outline, color: Colors.white),
            label: Text(
              'Add Patient',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ).animate().scale(duration: 300.ms);

      case 2:
        // Facilities → Add Facility
        return Container(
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FacilityFormScreen(),
                ),
              );
            },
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
          ),
        ).animate().scale(duration: 300.ms);

      case 3:
        // Referrals → New Referral
        return Container(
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdvancedReferralScreen(),
                ),
              );
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            icon: const Icon(Ionicons.send_outline, color: Colors.white),
            label: Text(
              'New Referral',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ).animate().scale(duration: 300.ms);

      default:
        return null;
    }
  }
}
