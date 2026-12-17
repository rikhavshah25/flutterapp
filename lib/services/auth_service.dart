
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  // Supabase instance
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current logged-in user
  User? get currentUser => _supabase.auth.currentUser;

  // SIGN UP
  Future<AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': name,
      },
    );

    return response;
  }

  // LOGIN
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

  // LOGOUT
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // RESET PASSWORD
  Future<void> resetPassword({
    required String email,
  }) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  // CHECK AUTHENTICATION STATE
  Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;
}
