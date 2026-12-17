
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  // Supabase connection
  final SupabaseClient _supabase = Supabase.instance.client;

  // Android OAuth callback URL
  static const String redirectUrl =
      'com.example.flutterapp://login-callback';

  // Get current logged-in user
  User? get currentUser => _supabase.auth.currentUser;

  // Check whether user is logged in
  bool get isLoggedIn =>
      _supabase.auth.currentSession != null;

  // Listen to authentication changes
  Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;

  // 1. SIGN UP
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

  // 2. LOGIN WITH EMAIL AND PASSWORD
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

  // 3. LOGIN WITH GOOGLE
  Future<bool> signInWithGoogle() async {
    final response = await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
    );

    return response;
  }

  // 4. LOGOUT
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // 5. FORGOT PASSWORD
  Future<void> resetPassword({
    required String email,
  }) async {
    await _supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: Uri.base.origin,
    );
  }
}
