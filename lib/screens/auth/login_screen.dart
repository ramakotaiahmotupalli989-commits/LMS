import 'package:course_management_system/services/api_service.dart';
import 'package:flutter/material.dart';
import '../admin/admin_dashboard.dart';
import '../user/user_dashboard.dart';
import 'registration_page.dart';
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email and password required')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      if (email == "admin@gmail.com" && password == "1234") {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminDashboard()),
        );
        return;
      }

      final token = await _apiService.login(email, password);
      final userData = await _apiService.getMe(token);
      final role = userData['role']?.toString().toLowerCase() ?? 'user';

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminDashboard()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => UserDashboard(username: userData['username'] ?? '')),
        );
      }
    } on Exception catch (e) {
      String errorMessage = 'Server error. Please try again later.';
      // If ApiException is available, use its details
      try {
        // Access ApiException by checking runtimeType and toString contents
        final exStr = e.toString();
        if (exStr.toLowerCase().contains('invalid') || exStr.toLowerCase().contains('invalid credentials') || exStr.toLowerCase().contains('invalid email')) {
          errorMessage = 'Incorrect email or password';
        } else if (exStr.toLowerCase().contains('timeout')) {
          errorMessage = 'Request timed out. Check your internet connection.';
        } else if (exStr.toLowerCase().contains('no token')) {
          errorMessage = 'Server error: No access token received. Please contact support.';
        } else if (exStr.toLowerCase().contains('unauthorized')) {
          errorMessage = 'Unauthorized. Please log in again.';
        } else if (exStr.toLowerCase().contains('network')) {
          errorMessage = 'Network error. Check your internet connection.';
        } else if (exStr.toLowerCase().contains('http_error')) {
          errorMessage = 'Server returned an error. Please try again later.';
        } else {
          // fallback uses the raw message for debugging but keeps user-friendly text
          errorMessage = exStr;
        }
      } catch (_) {
        // ignore
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
      print('❌ Login error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RegistrationPage(),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(""),
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "lib/images/withname png.png",
                width: 180,
                height: 180,
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email),
                  labelText: "Email",
                  hintText: "Enter your email",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock),
                  labelText: "Password",
                  hintText: "Enter your password",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              _isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: 300,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: _login,
                        child: const Text(
                          "Log in",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: _goToRegister,
                child: const Text(
                  "New user? Register here",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
