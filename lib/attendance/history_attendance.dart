import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({Key? key}) : super(key: key);

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  List<dynamic> _historyData = [];
  bool _isLoading = true;
  String _uid = "";

  // Statistik Dinamis
  int _attendedCount = 0;
  int _absenceCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _uid = prefs.getString('uid') ?? "";

    try {
      final response = await http.get(
        Uri.parse('https://lionayang.my.id/lam/attendance/history/$_uid'),
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        final List<dynamic> data = res['data'] ?? [];

        setState(() {
          _historyData = data;
          _attendedCount = data.length; // Menghitung total hadir dari jumlah data
          _absenceCount = 0; // Bisa dikembangkan jika ada API sisa cuti/izin
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error History: $e");
      setState(() => _isLoading = false);
    }
  }

  String _formatTime(dynamic checkData) {
    if (checkData == null) return "--:--";
    var seconds = checkData['_seconds'];
    var date = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    return DateFormat('HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Attendance History",
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined, color: AppColors.primaryBlue),
            onPressed: () {},
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : RefreshIndicator(
              onRefresh: _fetchHistory,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryStats(),
                    const SizedBox(height: 25),
                    Text(
                      DateFormat('MMMM yyyy').format(DateTime.now()), // Otomatis bulan sekarang
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 15),
                    _historyData.isEmpty
                        ? const Center(child: Padding(padding: EdgeInsets.all(40), child: Text("No attendance record found.")))
                        : _buildFullHistoryList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(_attendedCount.toString().padLeft(2, '0'), "Attended"),
          _buildStatVerticalDivider(),
          _buildStatItem(_absenceCount.toString().padLeft(2, '0'), "Absence"),
          _buildStatVerticalDivider(),
          _buildStatItem("00", "Overtime"),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildStatVerticalDivider() {
    return Container(height: 30, width: 1, color: Colors.white24);
  }

  Widget _buildFullHistoryList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _historyData.length,
      itemBuilder: (context, index) {
        final item = _historyData[index];
        
        // Parsing Tanggal
        DateTime dateObj = DateTime.parse(item['date']);
        String dateDay = DateFormat('dd').format(dateObj);
        String dayName = DateFormat('EEE').format(dateObj);

        // Parsing Jam
        String timeIn = _formatTime(item['check_in']);
        String timeOut = _formatTime(item['check_out']);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 70,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(dateDay, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(dayName, style: const TextStyle(fontSize: 12, color: Colors.white70)),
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
                            _buildHistoryTimeCell(timeIn, "Check In"),
                            _buildHistoryTimeCell(timeOut, "Check Out"),
                            _buildHistoryTimeCell(item['status'] ?? "Present", "Status", isPrimary: true),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item['address_in'] ?? "No address recorded",
                                style: const TextStyle(fontSize: 10, color: Colors.grey, overflow: TextOverflow.ellipsis),
                              ),
                            ),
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

  Widget _buildHistoryTimeCell(String time, String label, {bool isPrimary = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(time, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: isPrimary ? AppColors.primaryBlue : Colors.grey,
            fontWeight: isPrimary ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}