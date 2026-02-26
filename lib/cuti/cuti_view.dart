import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({Key? key}) : super(key: key);

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  List<dynamic> _leaveHistory = [];
  int _totalQuota = 12;
  int _usedQuota = 0;
  bool _isLoading = true;
  String _uid = "";
  String _userName = "";

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // 1. Load Data Awal
  Future<void> _loadInitialData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _uid = prefs.getString('uid') ?? "";
      _userName = prefs.getString('nama') ?? "Karyawan";
    });
    await _fetchLeaveStatus();
    await _fetchLeaveHistory();
    setState(() => _isLoading = false);
  }

  // 2. Ambil Status Kuota Cuti
  Future<void> _fetchLeaveStatus() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/leave/status/$_uid'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        setState(() {
          _totalQuota = res['data']['leave_quota'] ?? 12;
        });
      }
    } catch (e) {
      debugPrint("Error Status: $e");
    }
  }

  // 3. Ambil Riwayat Cuti
  Future<void> _fetchLeaveHistory() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/leave/history/$_uid'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        final List<dynamic> data = res['data'] ?? [];
        
        int used = 0;
        for (var item in data) {
          if (item['status'] == 'Approved') {
            used += (item['total_days'] as num).toInt();
          }
        }

        setState(() {
          _leaveHistory = data;
          _usedQuota = used;
        });
      }
    } catch (e) {
      debugPrint("Error History: $e");
    }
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
        title: const Text("Leave Request", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
        : RefreshIndicator(
            onRefresh: _loadInitialData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLeaveQuotaCard(),
                  const SizedBox(height: 30),
                  const Text("My Leave History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 15),
                  _leaveHistory.isEmpty 
                    ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Belum ada pengajuan cuti")))
                    : _buildLeaveHistoryList(),
                ],
              ),
            ),
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLeaveForm(context),
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Request Leave", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildLeaveQuotaCard() {
    int available = _totalQuota - _usedQuota;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildQuotaItem(_totalQuota.toString(), "Total"),
          _buildQuotaItem(_usedQuota.toString(), "Used"),
          _buildQuotaItem(available.toString(), "Available"),
        ],
      ),
    );
  }

  Widget _buildQuotaItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildLeaveHistoryList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _leaveHistory.length,
      itemBuilder: (context, index) {
        final item = _leaveHistory[index];
        Color statusColor;
        switch (item['status']) {
          case 'Approved': statusColor = Colors.green; break;
          case 'Rejected': statusColor = Colors.red; break;
          default: statusColor = Colors.orange;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.calendar_today_outlined, color: statusColor, size: 20),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['leave_type'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text("${item['start_date']} - ${item['end_date']}", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(item['status'], style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  // 4. MODAL FORM PENGAJUAN (StatefulBuilder untuk internal state management)
  void _showLeaveForm(BuildContext context) {
    String selectedType = "Cuti Tahunan";
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 1));
    TextEditingController reasonController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 20),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 25),
              const Text("Request New Leave", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 25),
              
              // Dropdown Tipe
              DropdownButtonFormField<String>(
                focusColor: Colors.white,

                dropdownColor: Colors.white,
                value: selectedType,
                decoration: const InputDecoration(labelText: "Leave Type", border: OutlineInputBorder()),
                items: ["Cuti Tahunan", "Sakit", "Ijin Penting"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setModalState(() => selectedType = val!),
              ),
              const SizedBox(height: 15),

              // Date Selection
              Row(
                children: [
                  Expanded(
                    child: _buildDateInput("From", startDate, () async {
                      final picked = await showDatePicker(context: context, initialDate: startDate, firstDate: DateTime.now(), lastDate: DateTime(2027));
                      if (picked != null) setModalState(() => startDate = picked);
                    }),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDateInput("To", endDate, () async {
                      final picked = await showDatePicker(context: context, initialDate: endDate, firstDate: startDate, lastDate: DateTime(2027));
                      if (picked != null) setModalState(() => endDate = picked);
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Reason", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity, height: 55,
                child: ElevatedButton(
                  onPressed: () => _submitLeaveRequest(selectedType, startDate, endDate, reasonController.text),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, shape: const StadiumBorder()),
                  child: const Text("Submit Request", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateInput(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        child: Text(DateFormat('yyyy-MM-dd').format(date)),
      ),
    );
  }

  // 5. Hit API Request Cuti
  Future<void> _submitLeaveRequest(String type, DateTime start, DateTime end, String reason) async {
    Navigator.pop(context); // Tutup bottom sheet
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('https://lionayang.my.id/lam/leave/request'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "uid": _uid,
          "user_name": _userName,
          "start_date": DateFormat('yyyy-MM-dd').format(start),
          "end_date": DateFormat('yyyy-MM-dd').format(end),
          "leave_type": type,
          "reason": reason
        }),
      );

      if (response.statusCode == 201) {
        _showSuccessDialog();
        _loadInitialData(); // Refresh list & quota
      }
    } catch (e) {
      debugPrint("Error Request: $e");
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 16),
            const Text("Berhasil!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Text("Pengajuan cuti Anda sedang diproses.", textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
          ],
        ),
      ),
    );
  }
}