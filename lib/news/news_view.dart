import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({Key? key}) : super(key: key);

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  List<dynamic> _newsList = [];
  bool _isLoading = true;
  bool _isHR = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String div = prefs.getString('division') ?? "";
    setState(() {
      _isHR = div == "HR & General Affair";
    });
    await _fetchNews();
  }

  Future<void> _fetchNews() async {
    try {
      final response = await http.get(Uri.parse('https://lionayang.my.id/lam/news'));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        setState(() {
          _newsList = res['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error News: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteNews(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Berita?"),
        content: const Text("Data yang dihapus tidak bisa dikembalikan."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      final response = await http.delete(Uri.parse('https://lionayang.my.id/lam/news/delete/$id'));
      if (response.statusCode == 200) {
        _fetchNews(); 
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berita berhasil dihapus")));
        }
      }
    } catch (e) {
      debugPrint("Error Delete: $e");
    }
  }

  void _showAddNewsForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddNewsSheet(onSuccess: _fetchNews),
    );
  }

  void _showEditNewsForm(dynamic news) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditNewsSheet(news: news, onSuccess: _fetchNews),
    );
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
        title: const Text("Company News", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          if (_isHR)
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: AppColors.primaryBlue, size: 28),
              onPressed: _showAddNewsForm,
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : RefreshIndicator(
              onRefresh: _fetchNews,
              child: _newsList.isEmpty
                  ? const Center(child: Text("Belum ada berita."))
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          _buildFeaturedNews(_newsList[0]),
                          const SizedBox(height: 25),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text("Latest Updates", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          ),
                          _buildNewsList(),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
            ),
    );
  }

  Widget _buildFeaturedNews(dynamic item) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => NewsDetailPage(news: item))),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        height: 240,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          image: DecorationImage(
            image: NetworkImage(item['image_url'] ?? 'https://via.placeholder.com/800x400'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withOpacity(0.9), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(10)),
                    child: Text(item['category'] ?? "News", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  if (_isHR) _buildAdminActions(item),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item['title'] ?? "",
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: _newsList.length - 1,
      itemBuilder: (context, index) {
        final item = _newsList[index + 1];
        String date = item['created_at'] != null 
          ? DateFormat('dd MMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(item['created_at']['_seconds'] * 1000))
          : "--";

        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => NewsDetailPage(news: item))),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(item['image_url'] ?? 'https://via.placeholder.com/150', width: 85, height: 85, fit: BoxFit.cover),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item['category'] ?? "General", style: const TextStyle(color: AppColors.primaryBlue, fontSize: 10, fontWeight: FontWeight.bold)),
                          if (_isHR) _buildSmallAdminActions(item),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(item['title'] ?? "", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Text(date, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminActions(dynamic item) {
    return Row(
      children: [
        CircleAvatar(
          radius: 15, backgroundColor: Colors.white24,
          child: IconButton(icon: const Icon(Icons.edit, size: 14, color: Colors.white), onPressed: () => _showEditNewsForm(item)),
        ),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 15, backgroundColor: Colors.white24,
          child: IconButton(icon: const Icon(Icons.delete, size: 14, color: Colors.white), onPressed: () => _deleteNews(item['id'])),
        ),
      ],
    );
  }

  Widget _buildSmallAdminActions(dynamic item) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showEditNewsForm(item),
          child: const Icon(Icons.edit, size: 16, color: Colors.grey)
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => _deleteNews(item['id']), 
          child: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent)
        ),
      ],
    );
  }
}

// ==========================================================
// FORM ADD NEWS
// ==========================================================
class AddNewsSheet extends StatefulWidget {
  final VoidCallback onSuccess;
  const AddNewsSheet({Key? key, required this.onSuccess}) : super(key: key);

  @override
  State<AddNewsSheet> createState() => _AddNewsSheetState();
}

class _AddNewsSheetState extends State<AddNewsSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _category = "General";
  File? _image;
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _image = File(pickedFile.path));
  }

  Future<void> _submitNews() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) return;
    setState(() => _isUploading = true);
    try {
      var request = http.MultipartRequest('POST', Uri.parse('https://lionayang.my.id/lam/news/add'));
      request.fields['title'] = _titleController.text;
      request.fields['content'] = _contentController.text;
      request.fields['category'] = _category;
      request.fields['author'] = "Admin LAM";
      if (_image != null) request.files.add(await http.MultipartFile.fromPath('file', _image!.path));
      var streamedResponse = await request.send();
      if (streamedResponse.statusCode == 201 || streamedResponse.statusCode == 200) {
        Navigator.pop(context);
        widget.onSuccess();
      }
    } catch (e) { debugPrint(e.toString()); } 
    finally { if (mounted) setState(() => _isUploading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 20),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Post New News", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150, width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15)),
                child: _image == null 
                  ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey)
                  : ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.file(_image!, fit: BoxFit.cover)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Title", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _category,
              items: ["General", "HR Info", "Achievement", "Event", "Company Vision"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _category = val!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(controller: _contentController, maxLines: 5, decoration: const InputDecoration(labelText: "Content", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _isUploading ? null : _submitNews, child: Text(_isUploading ? "Uploading..." : "Post Now"))),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// FORM EDIT NEWS (NEW!)
// ==========================================================
class EditNewsSheet extends StatefulWidget {
  final dynamic news;
  final VoidCallback onSuccess;
  const EditNewsSheet({Key? key, required this.news, required this.onSuccess}) : super(key: key);

  @override
  State<EditNewsSheet> createState() => _EditNewsSheetState();
}

class _EditNewsSheetState extends State<EditNewsSheet> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late String _category;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.news['title']);
    _contentController = TextEditingController(text: widget.news['content']);
    _category = widget.news['category'] ?? "General";
  }

  Future<void> _updateNews() async {
    setState(() => _isUpdating = true);
    try {
      final response = await http.put(
        Uri.parse('https://lionayang.my.id/lam/news/edit/${widget.news['id']}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "title": _titleController.text,
          "content": _contentController.text,
          "category": _category,
        }),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context);
        widget.onSuccess();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berita Berhasil Diperbarui!")));
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 20),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Edit News", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Title", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _category,
              items: ["General", "HR Info", "Achievement", "Event", "Company Vision"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _category = val!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(controller: _contentController, maxLines: 5, decoration: const InputDecoration(labelText: "Content", border: OutlineInputBorder())),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _isUpdating ? null : _updateNews, child: Text(_isUpdating ? "Updating..." : "Update News"))),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class NewsDetailPage extends StatelessWidget {
  final dynamic news;
  const NewsDetailPage({Key? key, required this.news}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    String date = news['created_at'] != null ? DateFormat('EEEE, dd MMMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(news['created_at']['_seconds'] * 1000)) : "--";
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320, pinned: true, backgroundColor: AppColors.primaryBlue,
            flexibleSpace: FlexibleSpaceBar(background: Image.network(news['image_url'] ?? 'https://via.placeholder.com/800x400', fit: BoxFit.cover)),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(news['category'] ?? "General", style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(news['title'] ?? "", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Divider(height: 40),
                  Text(news['content'] ?? "", style: const TextStyle(fontSize: 16, height: 1.8)),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}