import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class DailyTaskPage extends StatefulWidget {
  const DailyTaskPage({Key? key}) : super(key: key);

  @override
  State<DailyTaskPage> createState() => _DailyTaskPageState();
}

class _DailyTaskPageState extends State<DailyTaskPage> {
  Map<String, List<dynamic>> _groupedTasks = {};
  bool _isLoading = true;
  String _uid = "";

  @override
  void initState() {
    super.initState();
    _loadUserAndTasks();
  }

  Future<void> _loadUserAndTasks() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _uid = prefs.getString('uid') ?? "";
    await _fetchTasks();
  }

  Future<void> _fetchTasks() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/tasks/$_uid'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        List<dynamic> allTasks = res['data'] ?? [];

        Map<String, List<dynamic>> groups = {};
        for (var task in allTasks) {
          String date = task['task_date'] ?? "No Date";
          if (groups[date] == null) groups[date] = [];
          groups[date]!.add(task);
        }

        var sortedKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
        Map<String, List<dynamic>> sortedGroups = {
          for (var key in sortedKeys) key: groups[key]!
        };

        if (mounted) {
          setState(() {
            _groupedTasks = sortedGroups;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error Fetch: $e");
      if (mounted) setState(() => _isLoading = false);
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
        automaticallyImplyLeading: false,
        title: const Text("Daily Tasks", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.add_box_rounded, color: AppColors.primaryBlue, size: 30),
              onPressed: () => _showAddTaskForm(),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : RefreshIndicator(
              onRefresh: _fetchTasks,
              child: _groupedTasks.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      itemCount: _groupedTasks.length,
                      itemBuilder: (context, index) {
                        String dateKey = _groupedTasks.keys.elementAt(index);
                        List<dynamic> tasks = _groupedTasks[dateKey]!;
                        return _buildDateSection(dateKey, tasks);
                      },
                    ),
            ),
    );
  }

  Widget _buildDateSection(String date, List<dynamic> tasks) {
    DateTime parsedDate = DateTime.parse(date);
    String formattedDate = DateFormat('dd MMMM yyyy').format(parsedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12, top: 8),
          child: Text(
            formattedDate,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryBlue),
          ),
        ),
        ...tasks.map((task) => _buildTaskCard(task)).toList(),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildTaskCard(dynamic task) {
    String status = task['status'] ?? "To Do";
    bool isDone = status == "Done";
    bool isInProgress = status == "In Progress";

    return GestureDetector(
      onTap: () => _showEditTaskForm(task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Icon(
              isDone ? Icons.check_circle : (isInProgress ? Icons.pending : Icons.radio_button_unchecked),
              color: isDone ? Colors.green : (isInProgress ? Colors.orange : AppColors.primaryBlue),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task['task_title'] ?? "",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? Colors.grey : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isInProgress)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: const Text("In Progress", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  if (task['task_description'] != null && task['task_description'] != "")
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(task['task_description'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Icon(Icons.task_alt, size: 80, color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 16),
            const Text("Belum ada task. Klik icon + di atas.", style: TextStyle(color: Colors.grey)),
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          ],
        ),
      ),
    );
  }

  // --- FORM ADD ---
  void _showAddTaskForm() {
    TextEditingController titleController = TextEditingController();
    TextEditingController descController = TextEditingController();
    String selectedStatus = "To Do";
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTaskSheet(
        title: "New Task",
        titleCtrl: titleController,
        descCtrl: descController,
        currentStatus: selectedStatus,
        currentDate: selectedDate,
        onSave: (date, status) async {
          if (titleController.text.isEmpty) return;
          await http.post(
            Uri.parse('https://lionayang.my.id/lam/tasks/add'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "uid": _uid,
              "task_title": titleController.text,
              "task_description": descController.text,
              "task_date": DateFormat('yyyy-MM-dd').format(date),
              "status": status
            }),
          );
          if (mounted) Navigator.pop(context);
          _fetchTasks();
        },
      ),
    );
  }

  // --- FORM EDIT ---
  void _showEditTaskForm(dynamic task) {
    TextEditingController titleController = TextEditingController(text: task['task_title']);
    TextEditingController descController = TextEditingController(text: task['task_description']);
    String currentStatus = task['status'] ?? "To Do";
    DateTime currentDate = DateTime.parse(task['task_date']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTaskSheet(
        title: "Edit Task",
        titleCtrl: titleController,
        descCtrl: descController,
        isEdit: true,
        currentStatus: currentStatus,
        currentDate: currentDate,
        onDelete: () async {
          await http.delete(Uri.parse('https://lionayang.my.id/lam/tasks/delete/${task['id']}'));
          if (mounted) Navigator.pop(context);
          _fetchTasks();
        },
        onSave: (date, status) async {
          await http.put(
            Uri.parse('https://lionayang.my.id/lam/tasks/edit/${task['id']}'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "task_title": titleController.text,
              "task_description": descController.text,
              "task_date": DateFormat('yyyy-MM-dd').format(date),
              "status": status,
            }),
          );
          if (mounted) Navigator.pop(context);
          _fetchTasks();
        },
      ),
    );
  }

  // --- MODAL REUSABLE COMPONENT ---
  Widget _buildTaskSheet({
    required String title,
    required TextEditingController titleCtrl,
    required TextEditingController descCtrl,
    required Function(DateTime, String) onSave,
    bool isEdit = false,
    VoidCallback? onDelete,
    String? currentStatus,
    DateTime? currentDate,
  }) {
    String status = currentStatus ?? "To Do";
    DateTime date = currentDate ?? DateTime.now();

    return StatefulBuilder(
      builder: (context, setModalState) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 20),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                if (isEdit) IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: Colors.red)),
              ],
            ),
            const SizedBox(height: 20),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Task Title", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            
            // Picker Tanggal
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2025), lastDate: DateTime(2030));
                if (picked != null) setModalState(() => date = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: "Task Date", border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_month)),
                child: Text(DateFormat('yyyy-MM-dd').format(date)),
              ),
            ),
            const SizedBox(height: 15),
            
            // Dropdown Status
            DropdownButtonFormField<String>(
              dropdownColor: Colors.white,
              value: status,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Status"),
              items: ["To Do", "In Progress", "Done"].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setModalState(() => status = val!),
            ),
            const SizedBox(height: 15),
            TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () => onSave(date, status),
                child: const Text("Confirm", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}