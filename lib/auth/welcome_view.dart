import 'package:lam_connect/auth/login_view.dart';
import 'package:lam_connect/auth/register_view.dart';
import 'package:lam_connect/theme.dart';
import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration:
            AppTheme.loginGradient, // Menggunakan gradient dari theme.dart
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),

            // 1. LOGO APP
            Container(
              padding: const EdgeInsets.all(20),
              height: 300,
              width: 300,
              decoration: BoxDecoration(
                color: Colors.white, // Warna dasar container
                borderRadius: BorderRadius.circular(
                  30,
                ), // Border circular sedikit (tidak terlalu bulat)
                border: Border.all(
                  color: const Color(0xFF266D8D), // Warna biru Canva Anda
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  20,
                ), // Agar gambar di dalam juga sedikit membulat
                child: Image.asset(
                  'images/logo_app.png',
                  fit: BoxFit.cover, // Menjaga proporsi logo DTL Connect
                ),
              ),
            ),
            const SizedBox(height: 30),

            // 2. APP NAME & CAPTION
            const Text(
              "LAM Connect  ",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Menghubungkan setiap langkah kerja Anda dengan lebih tenang, teratur, dan transparan",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Internal Apps for CV Lion Ayang Multiverde",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryBlue.withOpacity(
                  0.8,
                ), // Warna biru lembut
                letterSpacing: 0.5,
              ),
            ),

            const Spacer(flex: 2),

            // 3. BUTTON SELECTION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  // Button Login (Filled)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                      child: const Text("Log In"),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Button Register (Outlined)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterPage(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.primaryBlue,
                          width: 2,
                        ),
                        shape: const StadiumBorder(),
                        foregroundColor: AppColors.primaryBlue,
                      ),
                      child: const Text(
                        "Register",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
