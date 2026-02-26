import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lam_connect/theme.dart'; // Sesuaikan path theme kamu

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controller untuk menangkap input
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  
  String _selectedDivision = "Mobile Developer"; // Default value
  final List<String> _divisions = ["Mobile Developer", "HR & General Affair", "Finance", "Marketing"];

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _agreeTerms = false;

  // === FUNGSI HIT API REGISTER ===
  Future<void> _handleRegister() async {
    // 1. Validasi Sederhana
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackbar("Password tidak cocok!", AppColors.bgRed);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('https://lionayang.my.id/lam/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "nama": _namaController.text,
          "email": _emailController.text,
          "password": _passwordController.text,
          "employee_id": _idController.text,
          "division": _selectedDivision,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        // Sukses
        _showSuccessDialog(data['message']);
      } else {
        // Error dari server (misal email sudah ada)
        _showSnackbar(data['message'] ?? "Terjadi kesalahan", AppColors.bgRed);
      }
    } catch (e) {
      _showSnackbar("Koneksi gagal: $e", AppColors.bgRed);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

void _showSuccessDialog(String msg) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Biar dialognya pas sama konten
          children: [
            // Icon Berhasil yang keren
            Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: AppColors.bgGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.bgGreen,
                size: 50,
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            const Text(
              "Registrasi Berhasil!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            
            // Pesan dari API
            Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            
            // Tombol OK Bergaya
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.pop(context); // Tutup dialog
                  Navigator.pop(context); // Kembali ke halaman Login
                },
                child: const Text(
                  "Mengerti",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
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
              const SizedBox(height: 10),
                const Text("Create Account 👋", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                const Text("Join LAM Connect to manage your work effectively.", style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                const SizedBox(height: 35),

                // === Nama Lengkap ===
                _buildLabel("Full Name"),
                TextField(controller: _namaController, decoration: const InputDecoration(hintText: "Akhmad Maariz", suffixIcon: Icon(Icons.person_outline))),
                const SizedBox(height: 20),

                // === Employee ID ===
                _buildLabel("Employee ID"),
                TextField(controller: _idController, decoration: const InputDecoration(hintText: "LAM-2026001", suffixIcon: Icon(Icons.badge_outlined))),
                const SizedBox(height: 20),

                // === Email ===
                _buildLabel("Email Address"),
                TextField(controller: _emailController, decoration: const InputDecoration(hintText: "maaris@lionayang.com", suffixIcon: Icon(Icons.mail_outline))),
                const SizedBox(height: 20),

                // === Division Dropdown ===
                _buildLabel("Division"),
                DropdownButtonFormField<String>(
                  value: _selectedDivision,
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
                  items: _divisions.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) => setState(() => _selectedDivision = newValue!),
                ),
                const SizedBox(height: 20),

                // === Password ===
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

                // === Confirm Password ===
                _buildLabel("Confirm Password"),
                TextField(controller: _confirmPasswordController, obscureText: _obscurePassword, decoration: const InputDecoration(hintText: "••••••")),
                const SizedBox(height: 15),

                // === Terms Checkbox ===
                Row(
                  children: [
                    Checkbox(
                      value: _agreeTerms,
                      activeColor: AppColors.primaryBlue,
                      onChanged: (value) => setState(() => _agreeTerms = value!),
                    ),
                    const Expanded(child: Text("I agree to LAM Connect Terms & Privacy Policy.", style: TextStyle(color: AppColors.textSecondary, fontSize: 13))),
                  ],
                ),
                const SizedBox(height: 25),

                // === Tombol Continue ===
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: (_agreeTerms && !_isLoading) ? _handleRegister : null,
                    child: _isLoading 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text("Continue"),
                  ),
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