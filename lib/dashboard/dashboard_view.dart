import 'dart:convert';
import 'package:lam_connect/attendance/history_attendance.dart';
import 'package:lam_connect/cuti/cuti_view.dart';
import 'package:lam_connect/divisi/divicion_view.dart';
import 'package:lam_connect/room/book_room_view.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  DashboardPageState createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  // Data dari Local Storage
  String _userName = "Akhmad Maariz";
  String _photoUrl = 'https://via.placeholder.com/150';
  String _uid = "";

  // Data dari API
  String _checkInTime = "--:--";
  String _checkOutTime = "--:--";
  bool _hasCheckedIn = false;
  List<dynamic> _historyList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfileAndData();
  }

  // FUNGSI INI DIBUAT PUBLIK AGAR BISA DIPANGGIL DARI MAIN SCREEN
  Future<void> loadProfileAndData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    if (mounted) {
      setState(() {
        _uid = prefs.getString('uid') ?? "";
        _userName = prefs.getString('nama') ?? "Akhmad Maariz";
        // Mengambil foto_url yang disimpan pas login
        _photoUrl = prefs.getString('photo_url') ?? 'https://via.placeholder.com/150';
      });
    }

    if (_uid.isNotEmpty) {
      await _fetchTodayAttendance();
      await _fetchHistory();
    }
    
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchTodayAttendance() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/attendance/today/$_uid'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (res['data'] != null) {
          final data = res['data'];
          if (mounted) {
            setState(() {
              _hasCheckedIn = true;
              if (data['check_in'] != null) {
                _checkInTime = _formatTimestamp(data['check_in']['_seconds']);
              }
              if (data['check_out'] != null) {
                _checkOutTime = _formatTimestamp(data['check_out']['_seconds']);
              } else {
                _checkOutTime = "--:--"; // Reset jika belum checkout
              }
            });
          }
        } else {
          // Jika tidak ada data absen hari ini
          if (mounted) {
            setState(() {
              _hasCheckedIn = false;
              _checkInTime = "--:--";
              _checkOutTime = "--:--";
            });
          }
        }
      }
    } catch (e) {
      print("Error Today: $e");
    }
  }

  Future<void> _fetchHistory() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/attendance/history/$_uid'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _historyList = res['data'] ?? [];
          });
        }
      }
    } catch (e) {
      print("Error History: $e");
    }
  }

  String _formatTimestamp(int seconds) {
    var date = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    return DateFormat('HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F9),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
        : RefreshIndicator(
            onRefresh: loadProfileAndData,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildCleanHeader(),
                    const SizedBox(height: 25),
                    _buildTopInfoGrid(),
                    const SizedBox(height: 30),
                    _buildQuickActions(context),
                    const SizedBox(height: 30),
                    _buildAttendanceHistoryHeader(),
                    _buildAttendanceHistoryList(),
                    const SizedBox(height: 100), // Ruang ekstra agar tidak tertutup BottomNav
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildCleanHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Good Morning,", style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            Text(_userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: AppColors.primaryBlue.withOpacity(0.7)),
                const SizedBox(width: 4),
                Text("West Jakarta, Indonesia", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
          ],
        ),
        // FOTO PROFIL DARI LOGIN
        CircleAvatar(
          radius: 25, 
          backgroundColor: Colors.grey.shade200,
          backgroundImage: NetworkImage(_photoUrl),
          // Fallback jika foto gagal dimuat
          onBackgroundImageError: (exception, stackTrace) {
            print("Foto Gagal Dimuat");
          },
        ),
      ],
    );
  }

  Widget _buildTopInfoGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                "Check In",
                _checkInTime,
                Icons.login,
                isPrimary: _hasCheckedIn, 
                customColor: _hasCheckedIn ? AppColors.bgGreen : AppColors.bgRed,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildInfoCard(
                "Check Out",
                _checkOutTime,
                Icons.logout,
                isSub: _checkOutTime == "--:--",
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(child: _buildInfoCard("Absence", "0", Icons.event_busy, isPrimary: true)),
            const SizedBox(width: 15),
            Expanded(child: _buildInfoCard("Total Attended", "${_historyList.length} Day", Icons.fact_check, isPrimary: true)),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, {bool isPrimary = false, bool isSub = false, Color? customColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: customColor ?? (isPrimary ? AppColors.primaryBlue : Colors.grey)),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isSub ? Colors.grey.shade400 : AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildActionIcon(Icons.history, "History", () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AttendanceHistoryPage()));
        }),
        _buildActionIcon(Icons.calendar_today, "Leave", () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const LeavePage()));
        }),
        _buildActionIcon(Icons.meeting_room, "Room", () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const RoomBookingPage()));
        }),
        _buildActionIcon(Icons.business, "Division", () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const DivisionPage()));
        }),
      ],
    );
  }

  Widget _buildActionIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 55, width: 55,
            decoration: BoxDecoration(
              color: Colors.white, shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildAttendanceHistoryHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Attendance History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          TextButton(onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AttendanceHistoryPage()));
          }, child: const Text("See More", style: TextStyle(color: AppColors.primaryBlue))),
        ],
      ),
    );
  }

  Widget _buildAttendanceHistoryList() {
    return _historyList.isEmpty 
      ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No data yet")))
      : ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _historyList.length > 3 ? 3 : _historyList.length,
          itemBuilder: (context, index) {
            final item = _historyList[index];
            DateTime dateObj = DateTime.parse(item['date']);
            String d = DateFormat('dd').format(dateObj);
            String day = DateFormat('EEE').format(dateObj);

            String cin = item['check_in'] != null ? _formatTimestamp(item['check_in']['_seconds']) : "--:--";
            String cout = item['check_out'] != null ? _formatTimestamp(item['check_out']['_seconds']) : "--:--";

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 75,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(d, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text(day, style: const TextStyle(fontSize: 14, color: Colors.white70)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildTimeColumn(cin, "Check In"),
                                _buildTimeColumn(cout, "Check Out"),
                                _buildTimeColumn(item['status'] ?? "Active", "Status", isBold: true),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(color: Colors.grey.shade100, height: 1),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.location_on, size: 14, color: AppColors.primaryBlue.withOpacity(0.6)),
                                const SizedBox(width: 6),
                                Expanded(child: Text(item['address_in'] ?? "Office Location", style: const TextStyle(fontSize: 11, color: Colors.grey, overflow: TextOverflow.ellipsis))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
  }

  Widget _buildTimeColumn(String time, String label, {bool isBold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(time, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: isBold ? AppColors.primaryBlue : Colors.grey, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}