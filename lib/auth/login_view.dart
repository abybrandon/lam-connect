import 'dart:convert';
import 'package:lam_connect/dashboard/dashboard_view.dart';
import 'package:lam_connect/navigation/custom_botton_nav.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lam_connect/theme.dart';
// import 'package:lam_connect/pages/dashboard_page.dart'; // Sesuaikan path dashboard kamu

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  // === FUNGSI LOGIN ===
  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackbar("Email dan Password tidak boleh kosong!", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('https://lionayang.my.id/lam/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // 1. Simpan ke Local Storage
        await _saveUserData(data);

        // 2. Lempar ke Dashboard (Ganti dengan route dashboard kamu)
        _showSnackbar("Selamat Datang, ${data['user']['nama']}!", AppColors.bgGreen);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainScreen()));
      } else {
        _showSnackbar(data['message'] ?? "Login Gagal", AppColors.bgRed);
      }
    } catch (e) {
      _showSnackbar("Koneksi Error: $e", AppColors.bgRed);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // === SIMPAN DATA KE SHARED PREFERENCES ===
  Future<void> _saveUserData(Map<String, dynamic> data) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final user = data['user'];
    
    await prefs.setString('token', data['token']);
    await prefs.setString('uid', user['uid']);
    await prefs.setString('nama', user['nama']);
    await prefs.setString('email', user['email']);
    await prefs.setString('employee_id', user['employee_id']);
    await prefs.setString('division', user['division']);
    await prefs.setString('position', user['position']);
    await prefs.setString('photo_url', user['photo_url']);
    await prefs.setInt('leave_quota', user['leave_quota']);
    await prefs.setBool('is_logged_in', true);
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGradientEnd,
      body: Container(
        decoration: AppTheme.loginGradient,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 50),
                const Text("Hello there 👋", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                Text("Please enter your email & password to access your account.",
                    style: TextStyle(fontSize: 16, color: AppColors.primaryBlue.withOpacity(0.8), height: 1.5)),
                const SizedBox(height: 40),

                // Email
                _buildLabel("Email Address"),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: "Email", suffixIcon: Icon(Icons.mail_outline)),
                ),
                const SizedBox(height: 24),

                // Password
                _buildLabel("Password"),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: "••••••",
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Remember Me
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Switch(
                          value: _rememberMe,
                          activeColor: AppColors.primaryBlue,
                          onChanged: (value) => setState(() => _rememberMe = value),
                        ),
                        const Text("Remember Me", style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    TextButton(onPressed: () {}, child: const Text("Forgot Password?", style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w600))),
                  ],
                ),
                const SizedBox(height: 30),

                // Button Login
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : const Text("Continue"),
                  ),
                ),
                const SizedBox(height: 30),

                // Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("New here? ", style: TextStyle(color: AppColors.textSecondary)),
                    GestureDetector(
                      onTap: () { /* Navigasi ke Register */ },
                      child: const Text("Create an account. Sign up", style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    );
  }
}