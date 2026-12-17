import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SignupPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
      State<SignupPage> createState() => _SignupPageState();

  }

class _SignupPageSetup extends State<SignupPage>{
  final AuthService authservice = AuthService();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  bool isLoading = false;
  bool showpassword = false;

  Future<void> registerUser() async 
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      showMessage('Please fill all the fields');
      return;
    }

    if (password.length<6) {
      showMessage('Password must be at least 6 characters');
      return;
    }

    if(password != confirmPassword) {
      showMessage('Password do not match');
      return;
    
    }

    setState((){
      isLoading = true;
    });

    try {
      await authservice.signUp(
        email: email,
        password: password,
      );
      showMessage(
        'Account created! Please verify your email',
      );
    } catch (error) {
      showMessage(error.toString());
    } finally {

      if (mounted) {
        setState((){
          isLoading = false;
        });
      }
    }
  }
void showMessage (String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColo: Colors.black,
      ),
  );
}

@override
void dispose() {
  nameController.dispose();
  emailController.dispose();
  passwordController.dispose();
  super.dispose();
}

Widget buildInput({
  required String hint,
  required TextEditingController controller,
  required IconData icon,
  bool ispassword = false,
}){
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
          borderRadius:BorderRadius.circular(15),
          borderSide: BorderSide.none,
                ),
              ),
            );


}

@overrride
Widget build(BuildContext context) {

  return Scaffold(
    backgroundColor: Colors.white,
    
  )
}
}
