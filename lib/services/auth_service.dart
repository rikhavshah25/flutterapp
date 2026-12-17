import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  // Supabase instance
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current logged-in user
  User? get currentUser => _supabase.auth.currentUser;

  // Sign Up
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    return response;
  }

  // Login
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response;
  }

  // Logout
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Reset Password
  Future<void> resetPassword({required String email}) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  // Check authentication state
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
