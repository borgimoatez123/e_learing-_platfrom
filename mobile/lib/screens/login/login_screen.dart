import 'package:flutter/material.dart';
import '../../utils/constants/colors.dart';
import '../../controllers/auth_controller.dart';
import 'signupScreen.dart'; // Import the signup screen
import '../home/homescrren.dart';
import '../home teacher/teacher_home_screen.dart'; // Add this import

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscureText = true;

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  bool _isLoading = false;
  String? _errorMessage;

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        final authController = AuthController();
        final result = await authController.login(
          emailController.text.trim(),
          passwordController.text.trim(),
        );

        if (result['success']) {
          // Get the current user to check their role
          final currentUser = authController.currentUser;
          
          if (currentUser != null) {
            // Role-based redirection
            if (currentUser.role.toLowerCase() == 'teacher') {
              // Navigate to Teacher Home Screen
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const TeacherHomeScreen()),
              );
            } else {
              // Navigate to Student Home Screen (default)
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            }
          } else {
            // Fallback to student home if user data is not available
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
        } else {
          setState(() {
            _errorMessage = result['message'];
          });
        }
      } catch (e) {
        setState(() {
          _errorMessage = 'An error occurred. Please try again.';
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _loginWithGoogle() {
    // Add your Google login logic here.
    debugPrint('Login with Google pressed');
  }

  void _loginWithFacebook() {
    // Add your Facebook login logic here.
    debugPrint('Login with Facebook pressed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          'Login',
          style: TextStyle(color: Colors.white), // AppBar text is white
        ),
        backgroundColor: TColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo and App Name
              Center(
                child: Column(
                  children: [
                    Image.asset(
                      'assets/logo/AppIcon.png',
                      height: 120,
                      width: 120,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'smart school',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              // Email input field
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Password input field with toggle visibility icon
              TextFormField(
                controller: passwordController,
                obscureText: _obscureText,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: _togglePasswordVisibility,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Error message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Login button
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Login'),
              ),
              const SizedBox(height: 16),
              const Center(child: Text('or', style: TextStyle(fontSize: 16))),
              const SizedBox(height: 16),
              // Login with Google button
              ElevatedButton.icon(
                onPressed: _loginWithGoogle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                icon: const Icon(Icons.account_circle),
                label: const Text('Login with Google'),
              ),
              const SizedBox(height: 16),
              // Login with Facebook button
              ElevatedButton.icon(
                onPressed: _loginWithFacebook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                ),
                icon: const Icon(Icons.account_circle),
                label: const Text('Login with Facebook'),
              ),
              const SizedBox(height: 24),
              // Button to navigate to Signup Screen
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignupScreen(),
                    ),
                  );
                },
                child: const Text("Don't have an account? Sign Up"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
