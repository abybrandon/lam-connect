import 'package:lam_connect/attendance/absen_view.dart';
import 'package:flutter/material.dart';
import 'package:lam_connect/dashboard/dashboard_view.dart';
import 'package:lam_connect/news/news_view.dart';
import 'package:lam_connect/task/task_view.dart';
import 'package:lam_connect/profile/profile_view.dart';
import '../theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Kita gunakan GlobalKey untuk memicu fungsi refresh di Dashboard
  final GlobalKey<DashboardPageState> _dashboardKey = GlobalKey();

  // Daftar halaman
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _initializePages();
  }

  void _initializePages() {
    _pages = [
      DashboardPage(key: _dashboardKey), // Beri key agar bisa diakses
      const NewsPage(),
      const DailyTaskPage(),
      const ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Agar konten dashboard terlihat cantik di balik notch nav
      body: _pages[_currentIndex],

      // 1. FAB: Tombol Absensi Utama
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navigasi ke halaman absensi dan tunggu hasilnya
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AttendancePage()),
          );

          // SETELAH KEMBALI DARI ABSENSI:
          // Jika kita sedang di halaman Dashboard (index 0), panggil fungsi refresh-nya
          if (_currentIndex == 0) {
            _dashboardKey.currentState?.loadProfileAndData();
          }
        },
        backgroundColor: AppColors.primaryBlue,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.how_to_reg,
          color: Colors.white,
          size: 30,
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

// --- CUSTOM BOTTOM NAVIGATION BAR ---
class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      shape: const CircularNotchedRectangle(), // Lekukan bulat di tengah
      notchMargin: 10,
      elevation: 30,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Menu Kiri
            _buildNavItem(0, Icons.home_rounded, "Home"),
            _buildNavItem(1, Icons.newspaper_rounded, "News"),
            
            const SizedBox(width: 40), // Ruang kosong untuk FAB (Tombol Absen)
            
            // Menu Kanan
            _buildNavItem(2, Icons.assignment_rounded, "Task"),
            _buildNavItem(3, Icons.person_rounded, "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isActive = currentIndex == index;
    return InkWell(
      onTap: () => onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.primaryBlue : Colors.grey.shade400,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? AppColors.primaryBlue : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}