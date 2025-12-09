// lib/src/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';
import '../../config/app_theme.dart';
import '../profile/profile_screen.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/language_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final AuthService _authService = AuthService();
  final DbService _dbService = DbService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  User? _currentUser;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initFromUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _initFromUser() async {
    setState(() => _loading = true);
    final user = await _authService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _currentUser = user;
      _nameController.text = user?.name ?? '';
      _emailController.text = user?.email ?? '';
      _loading = false;
    });
  }

  Future<void> _saveProfileLocally() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentUser == null) return;

    final updatedUser = User(
      id: _currentUser!.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _currentUser!.password,
      role: _currentUser!.role,
    );

    // Use updateUserProfile instead of updateUser
    final success = await _authService.updateUserProfile(updatedUser);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '✅ Profile updated!' : '❌ Update failed.'),
        backgroundColor: success ? Colors.green : Colors.redAccent,
      ),
    );

    if (success) setState(() => _currentUser = updatedUser);
  }

  Future<void> _changePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Passwords do not match'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_currentUser == null) return;

    final updatedUser = User(
      id: _currentUser!.id,
      name: _currentUser!.name,
      email: _currentUser!.email,
      password: _newPasswordController.text.trim(),
      role: _currentUser!.role,
    );

    // Use updateUserProfile for changing password too
    final success = await _authService.updateUserProfile(updatedUser);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '✅ Password changed!' : '❌ Change failed.'),
        backgroundColor: success ? Colors.green : Colors.redAccent,
      ),
    );

    if (success) {
      setState(() => _currentUser = updatedUser);
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _exportDatabase() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final exportedPath = await _dbService.exportDatabaseToDownloads();

      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      if (exportedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Database exported successfully!\nLocation: ${exportedPath.split('/').last}',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '❌ Failed to export database. Please try again.',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Error: ${e.toString()}',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final currentLanguage = ref.watch(languageProvider);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
          localizations?.settings ?? 'Settings',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              _buildSectionHeader(
                localizations?.profileSettings ?? 'Profile Settings',
                Ionicons.person_outline,
              ),
              const SizedBox(height: 16),
              _buildModernTextField(
                controller: _nameController,
                label: localizations?.fullName ?? 'Full Name',
                icon: Ionicons.person_outline,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              _buildModernTextField(
                controller: _emailController,
                label: localizations?.email ?? 'Email',
                icon: Ionicons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter email';
                  if (!RegExp(
                    r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value))
                    return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              _buildGradientButton(
                onPressed: _saveProfileLocally,
                text: localizations?.updateProfile ?? 'Update Profile',
                icon: Ionicons.checkmark_circle_outline,
              ),
              const SizedBox(height: 32),

              // Password Section
              _buildSectionHeader(
                localizations?.changePassword ?? 'Change Password',
                Ionicons.lock_closed_outline,
              ),
              const SizedBox(height: 16),
              _buildModernTextField(
                controller: _newPasswordController,
                label: localizations?.newPassword ?? 'New Password',
                icon: Ionicons.lock_closed_outline,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              _buildModernTextField(
                controller: _confirmPasswordController,
                label: localizations?.confirmPassword ?? 'Confirm Password',
                icon: Ionicons.lock_closed_outline,
                obscureText: true,
              ),
              const SizedBox(height: 24),
              _buildGradientButton(
                onPressed: _changePassword,
                text: localizations?.changePassword ?? 'Change Password',
                icon: Ionicons.key_outline,
                gradient: AppTheme.accentGradient,
              ),
              const SizedBox(height: 32),

              // Language Selection Section
              _buildSectionHeader(
                localizations?.language ?? 'Language',
                Ionicons.language_outline,
              ),
              const SizedBox(height: 16),
              _buildLanguageSelector(currentLanguage),
              const SizedBox(height: 32),

              // Account Actions
              _buildSectionHeader(
                localizations?.accountActions ?? 'Account Actions',
                Ionicons.settings_outline,
              ),
              const SizedBox(height: 16),
              _buildActionCard(
                title: localizations?.viewProfile ?? 'View Profile',
                subtitle:
                    localizations?.seeCompleteProfile ??
                    'See your complete profile information',
                icon: Ionicons.person_circle_outline,
                color: AppTheme.primaryColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildActionCard(
                title: 'Export Database',
                subtitle: 'Save database file to Downloads folder',
                icon: Ionicons.download_outline,
                color: Colors.blue,
                onTap: _exportDatabase,
              ),
              const SizedBox(height: 12),
              _buildActionCard(
                title: localizations?.logout ?? 'Logout',
                subtitle: localizations?.signOut ?? 'Sign out of your account',
                icon: Ionicons.log_out_outline,
                color: AppTheme.errorColor,
                onTap: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(AppLanguage currentLanguage) {
    final localizations = AppLocalizations.of(context);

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
      child: Column(
        children: [
          RadioListTile<AppLanguage>(
            title: Text(
              localizations?.english ?? 'English',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              'English',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            value: AppLanguage.english,
            groupValue: currentLanguage,
            activeColor: AppTheme.primaryColor,
            onChanged: (value) {
              if (value != null) {
                ref.read(languageProvider.notifier).setLanguage(value);
              }
            },
          ),
          const Divider(height: 1),
          RadioListTile<AppLanguage>(
            title: Text(
              localizations?.kiswahili ?? 'Kiswahili',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              'Kiswahili',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            value: AppLanguage.kiswahili,
            groupValue: currentLanguage,
            activeColor: AppTheme.primaryColor,
            onChanged: (value) {
              if (value != null) {
                ref.read(languageProvider.notifier).setLanguage(value);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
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
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator,
        style: GoogleFonts.poppins(),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primaryColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppTheme.primaryColor,
              width: 2,
            ),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildGradientButton({
    required VoidCallback onPressed,
    required String text,
    required IconData icon,
    LinearGradient? gradient,
  }) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: gradient ?? AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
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
                color: color.withOpacity(0.1),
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
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Ionicons.chevron_forward, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
