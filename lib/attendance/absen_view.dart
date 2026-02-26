import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../theme.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({Key? key}) : super(key: key);

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String _timeString = "";
  String _dateString = "";
  String _currentAddress = "Mencari lokasi...";
  Position? _currentPosition;
  bool _isLoading = false;
  bool _hasCheckedIn = false;
  String _uid = "";

  @override
  void initState() {
    super.initState();
    _getTime();
    _determinePosition();
    _checkTodayStatus();
    // Update jam setiap detik
    Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (mounted) _getTime();
    });
  }

  void _getTime() {
    final DateTime now = DateTime.now();
    setState(() {
      _timeString = DateFormat('HH:mm:ss').format(now);
      _dateString = DateFormat('EEEE, dd MMMM yyyy').format(now);
    });
  }

  Future<void> _checkTodayStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _uid = prefs.getString('uid') ?? "";
    
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/attendance/today/$_uid'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _hasCheckedIn = res['data'] != null;
          });
        }
      }
    } catch (e) {
      print("Error status: $e");
    }
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _currentAddress = "GPS tidak aktif");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _currentAddress = "Izin lokasi ditolak");
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude, position.longitude
      );
      
      Placemark place = placemarks[0];
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _currentAddress = "${place.street}, ${place.subLocality}, ${place.locality}";
        });
      }
    } catch (e) {
      if (mounted) setState(() => _currentAddress = "Gagal mengambil alamat");
    }
  }

  Future<void> _submitAttendance() async {
    if (_currentPosition == null) {
      _showErrorSnackbar("Tunggu hingga lokasi ditemukan!");
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('https://lionayang.my.id/lam/attendance'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "uid": _uid,
          "latitude": _currentPosition!.latitude,
          "longitude": _currentPosition!.longitude,
          "address": _currentAddress
        }),
      );

      final res = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccessDialog(res['message']);
      } else {
        _showErrorSnackbar(res['message']);
      }
    } catch (e) {
      _showErrorSnackbar("Gagal absen: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.bgRed, behavior: SnackBarBehavior.floating)
    );
  }

void _showSuccessDialog(String msg) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          padding: const EdgeInsets.only(top: 40, bottom: 24, left: 24, right: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- IKON ELEGAN DENGAN GLOW ---
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: AppColors.bgGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    height: 70,
                    width: 70,
                    decoration: const BoxDecoration(
                      color: AppColors.bgGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 45,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // --- TEXT BERGAYA ---
              const Text(
                "Success!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              
              // --- TOMBOL MODERN ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.textPrimary, // Pake warna gelap biar elegan kontrasnya
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Tutup dialog
                    Navigator.pop(context, true); // Balik ke Dashboard & refresh
                  },
                  child: const Text(
                    "Back to Home",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
      appBar: AppBar(
        title: const Text("Live Attendance", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Card Waktu Digital
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  Text(_timeString, style: const TextStyle(fontSize: 54, fontWeight: FontWeight.bold, color: AppColors.primaryBlue, letterSpacing: 2)),
                  const SizedBox(height: 8),
                  Text(_dateString, style: TextStyle(fontSize: 16, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 40),
            // Info Lokasi Terkini
            _buildLocationInfo(),
            const Spacer(),
            // Tombol Utama
            _buildAttendanceButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.bgRed.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.location_on, color: AppColors.bgRed, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Lokasi Anda Saat Ini", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(_currentAddress, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceButton() {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _hasCheckedIn ? AppColors.bgRed : AppColors.bgGreen,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          shadowColor: (_hasCheckedIn ? AppColors.bgRed : AppColors.bgGreen).withOpacity(0.4),
        ),
        onPressed: (_isLoading || _currentPosition == null) ? null : _submitAttendance,
        child: _isLoading 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text(
              _hasCheckedIn ? "TAP TO CHECK OUT" : "TAP TO CHECK IN",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
            ),
      ),
    );
  }
}