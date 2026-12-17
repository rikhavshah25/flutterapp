
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import 'home_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final AuthService authService = AuthService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool showPassword = false;

  // REGISTER USER
  Future<void> registerUser() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Check empty fields
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMessage('Please fill all the fields');
      return;
    }

    // Check password length
    if (password.length < 6) {
      showMessage('Password must be at least 6 characters');
      return;
    }

    // Check password confirmation
    if (password != confirmPassword) {
      showMessage('Passwords do not match');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Create account and save user's full name in Supabase
      await authService.signUp(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;

      showMessage('Account created successfully!');

      // Navigate directly to HomePage
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
        (route) => false,
      );

    } on AuthException catch (error) {
      if (!mounted) return;

      showMessage(error.message);

    } catch (error) {
      if (!mounted) return;

      showMessage('Something went wrong: $error');

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // SHOW MESSAGE
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.black,
      ),
    );
  }

  // DISPOSE CONTROLLERS
  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // REUSABLE INPUT FIELD
  Widget buildInput({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !showPassword,

      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),

        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  showPassword
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    showPassword = !showPassword;
                  });
                },
              )
            : null,

        filled: true,
        fillColor: const Color(0xFFF5F5F5),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // BUILD UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 35),

              // APP NAME
              const Center(
                child: Text(
                  'TAILORED TRENDS',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),

              const SizedBox(height: 45),

              // PAGE HEADING
              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Join us and discover your style.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              // FULL NAME
              const Text('Full Name'),
              const SizedBox(height: 8),

              buildInput(
                hint: 'Enter your full name',
                controller: nameController,
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 20),

              // EMAIL ADDRESS
              const Text('Email Address'),
              const SizedBox(height: 8),

              buildInput(
                hint: 'Enter your email',
                controller: emailController,
                icon: Icons.email_outlined,
              ),

              const SizedBox(height: 20),

              // PASSWORD
              const Text('Password'),
              const SizedBox(height: 8),

              buildInput(
                hint: 'Create a password',
                controller: passwordController,
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 20),

              // CONFIRM PASSWORD
              const Text('Confirm Password'),
              const SizedBox(height: 8),

              buildInput(
                hint: 'Confirm your password',
                controller: confirmPasswordController,
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 30),

              // CREATE ACCOUNT BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: isLoading ? null : registerUser,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),

                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'CREATE ACCOUNT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 25),

              // LOGIN NAVIGATION
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? '),

                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },

                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
