import 'dart:convert';
import 'dart:io';
import 'package:lam_connect/auth/welcome_view.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:lam_connect/privacy_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Pastikan import WelcomePage kamu sudah benar di sini
// import 'package:lam_connect/auth/welcome_page.dart';
import '../theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _uid = "";
  String _nama = "";
  String _email = "";
  String _photoUrl = "";
  String _division = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _uid = prefs.getString('uid') ?? "";
      _nama = prefs.getString('nama') ?? "User LAM";
      _email = prefs.getString('email') ?? "email@lionayang.id";
      _photoUrl = prefs.getString('photo_url') ?? "";
      _division = prefs.getString('division') ?? "Staff";
      _isLoading = false;
    });
  }

  Future<void> _updatePhoto() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (pickedFile == null) return;

    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://lionayang.my.id/lam/profile/update'),
      );
      request.fields['uid'] = _uid;
      request.fields['nama'] = _nama;
      request.fields['email'] = _email;
      request.files.add(
        await http.MultipartFile.fromPath('file', pickedFile.path),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        if (res['data'] != null && res['data']['photo_url'] != null) {
          final String newPhoto = res['data']['photo_url'];
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('photo_url', newPhoto);

          setState(() {
            _photoUrl = newPhoto;
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Foto Profile Berhasil Diperbarui!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _showEditNameDialog() {
    TextEditingController nameController = TextEditingController(text: _nama);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text("Edit Nama"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: "Masukkan nama lengkap"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              try {
                var request = http.MultipartRequest(
                  'POST',
                  Uri.parse('https://lionayang.my.id/lam/profile/update'),
                );
                request.fields['uid'] = _uid;
                request.fields['nama'] = nameController.text;
                request.fields['email'] = _email;

                var streamedResponse = await request.send();
                if (streamedResponse.statusCode == 200) {
                  final SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setString('nama', nameController.text);
                  setState(() => _nama = nameController.text);
                }
              } catch (e) {
                debugPrint(e.toString());
              }
              setState(() => _isLoading = false);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // FUNGSI DELETE AKUN (BARU)
  Future<void> _deleteAccount() async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
            title: const Text(
              "Hapus Akun?",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            content: const Text(
              "Tindakan ini permanen. Semua data profil dan tugas Anda akan dihapus selamanya.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Batal"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Hapus Sekarang",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) return;

    setState(() => _isLoading = true);

    try {
      // Sesuai Postman: URL-nya pakai /profile/delete/ BUKAN /profile/delete-account/
      final response = await http.delete(
        Uri.parse('https://lionayang.my.id/lam/profile/delete/$_uid'),
        headers: {
          'Accept': 'application/json',
        }, // Tambahin header biar aman kayak Postman
      );

      debugPrint("Status Code Delete: ${response.statusCode}");
      debugPrint("Response Delete: ${response.body}");

      if (response.statusCode == 200) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const WelcomePage()),
            (route) => false,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Akun berhasil dihapus permanen"),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } else {
        throw Exception("Gagal hapus akun: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Delete Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const WelcomePage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F9),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileHeader(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        _buildSectionTitle("Account Settings"),
                        _buildMenuTile(
                          Icons.person_outline,
                          "Edit Name",
                          onTap: _showEditNameDialog,
                        ),
                        _buildMenuTile(Icons.email_outlined, _email),
                        _buildMenuTile(
                          Icons.notifications_none_outlined,
                          "Notifications",
                          onTap: _showComingSoon, // Tambahkan ini
                        ),
                        const SizedBox(height: 20),
                        _buildSectionTitle("Company & Support"),
                        _buildMenuTile(
                          Icons.business_outlined,
                          "Privacy Policy",
                          onTap: () {
                            // Navigasi ke halaman Privacy Policy WebView
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const PrivacyPolicyPage(),
                              ),
                            );
                          },
                        ),
                        _buildMenuTile(
                          Icons.help_outline_rounded,
                          "Help Center",
                          onTap: _showComingSoon, // Tambahkan ini
                        ),
                        const SizedBox(height: 30),
                        _buildLogoutButton(context),
                        const SizedBox(height: 10),
                        // TOMBOL DELETE ACCOUNT
                        TextButton(
                          onPressed: _deleteAccount,
                          child: const Text(
                            "Delete My Account",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      padding: const EdgeInsets.only(top: 60, bottom: 40),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: _photoUrl.isNotEmpty
                      ? NetworkImage(_photoUrl)
                      : null,
                  child: _photoUrl.isEmpty
                      ? const Icon(Icons.person, size: 50, color: Colors.grey)
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _updatePhoto,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: AppColors.primaryBlue,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            _nama,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _division,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _uid,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 10, bottom: 15),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryBlue),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => _showLogoutConfirm(context),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Colors.redAccent, width: 1),
          ),
        ),
        child: const Text(
          "Logout Account",
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text("Logout"),
        content: const Text("Apakah Anda yakin ingin keluar?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => _logout(context),
            child: const Text(
              "Ya, Logout",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
  void _showComingSoon() {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.white),
          SizedBox(width: 10),
          Text("Fitur ini akan segera hadir! 🚀"),
        ],
      ),
      backgroundColor: AppColors.primaryBlue,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ),
  );
}
}


