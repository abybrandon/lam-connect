import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme.dart';

class DivisionPage extends StatefulWidget {
  const DivisionPage({Key? key}) : super(key: key);

  @override
  State<DivisionPage> createState() => _DivisionPageState();
}

class _DivisionPageState extends State<DivisionPage> {
  List<dynamic> _allDivisions = [];
  List<dynamic> _filteredDivisions = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDivisions();
  }

  Future<void> _fetchDivisions() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/divisions'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        setState(() {
          _allDivisions = res['data'] ?? [];
          _filteredDivisions = _allDivisions;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _filterDivisions(String query) {
    setState(() {
      _filteredDivisions = _allDivisions
          .where((div) => div['name'].toString().toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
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
        title: const Text("Divisions", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              onChanged: _filterDivisions,
              decoration: InputDecoration(
                hintText: "Search division...",
                prefixIcon: const Icon(Icons.search),
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                : RefreshIndicator(
                    onRefresh: _fetchDivisions,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filteredDivisions.length,
                      itemBuilder: (context, index) {
                        final div = _filteredDivisions[index];
                        return _buildDivisionCard(div);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivisionCard(dynamic div) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.business_center_rounded, color: AppColors.primaryBlue),
        ),
        title: Text(div['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(div['description'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text("${div['total_employees']} People", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => EmployeeListPage(divisionName: div['name'])),
          );
        },
      ),
    );
  }
}

// ==========================================
// HALAMAN LIST KARYAWAN PER DIVISI
// ==========================================
class EmployeeListPage extends StatefulWidget {
  final String divisionName;
  const EmployeeListPage({Key? key, required this.divisionName}) : super(key: key);

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  List<dynamic> _allEmployees = [];
  List<dynamic> _filteredEmployees = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    try {
      // Encode URL karena nama divisi mungkin ada spasi (ex: Mobile Developer)
      final String url = 'https://lionayang.my.id/lam/divisions/employees/${Uri.encodeComponent(widget.divisionName)}';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        setState(() {
          _allEmployees = res['data'] ?? [];
          _filteredEmployees = _allEmployees;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _filterEmployees(String query) {
    setState(() {
      _filteredEmployees = _allEmployees
          .where((emp) => emp['nama'].toString().toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.divisionName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search Bar Karyawan
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              onChanged: _filterEmployees,
              decoration: InputDecoration(
                hintText: "Search employee name...",
                prefixIcon: const Icon(Icons.person_search_rounded),
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                : _filteredEmployees.isEmpty 
                  ? const Center(child: Text("No employees found"))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filteredEmployees.length,
                      itemBuilder: (context, index) {
                        final emp = _filteredEmployees[index];
                        return _buildEmployeeCard(emp);
                      },
                    ),
          ),
        ],
      ),
    );
  }

Widget _buildEmployeeCard(dynamic emp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10)],
      ),
      child: Row(
        children: [
          // FOTO KARYAWAN
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              emp['photo'] ?? "https://via.placeholder.com/150",
              width: 60, height: 60, fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 60, height: 60, color: Colors.grey[200],
                child: const Icon(Icons.person, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 15),
          
          // INFO KARYAWAN (NAMA & EMAIL)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  emp['nama'] ?? "Unnamed", 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)
                ),
                const SizedBox(height: 2),
                // EMAIL DITAMPILKAN DI SINI
                Text(
                  emp['email'] ?? "email@lionayang.com", // Pastikan field 'email' dikirim dari API
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                const SizedBox(height: 6),
                // BADGE JABATAN
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1), 
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child: Text(
                    emp['position'] ?? "Staff", 
                    style: const TextStyle(color: AppColors.primaryBlue, fontSize: 10, fontWeight: FontWeight.bold)
                  ),
                ),
              ],
            ),
          ),
          
          // ACTION BUTTON
          Container(
            decoration: BoxDecoration(color: Colors.grey[50], shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.mail_outline_rounded, color: AppColors.primaryBlue, size: 22),
              onPressed: () {
                // Bisa buat trigger buka aplikasi email langsung
              },
            ),
          ),
        ],
      ),
    );
  }}