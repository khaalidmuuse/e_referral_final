// lib/src/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// Provides a single shared instance of AuthService
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Tracks the currently logged-in user
final currentUserProvider = FutureProvider<User?>((ref) async {
  final authService = ref.read(authServiceProvider);
  return await authService.getCurrentUser();
});

/// Tracks whether the user is logged in
final isLoggedInProvider = FutureProvider<bool>((ref) async {
  final authService = ref.read(authServiceProvider);
  return await authService.isLoggedIn();
});
