import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LibraryManagementPage extends StatefulWidget {
  @override
  _LibraryManagementPageState createState() => _LibraryManagementPageState();
}

class _LibraryManagementPageState extends State<LibraryManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> catalog = [];
  List<Map<String, dynamic>> issuedBooks = [];
  List<Map<String, dynamic>> fines = [];
  List<Map<String, dynamic>> digitalResources = [];

  final String baseUrl = "http://localhost:4000/api/library";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    fetchLibraryData();
  }

  // ---------------- Fetch data from backend ----------------
  Future<void> fetchLibraryData() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          catalog = List<Map<String, dynamic>>.from(data['catalog']);
          issuedBooks = List<Map<String, dynamic>>.from(data['issuedBooks']);
          fines = List<Map<String, dynamic>>.from(data['fines']);
          digitalResources = List<Map<String, dynamic>>.from(data['digitalResources']);
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  // ---------------- Add item to backend ----------------
  Future<void> addItem(String type, Map<String, dynamic> body) async {
    String endpoint = "";
    if (type == "Book") endpoint = "book";
    if (type == "Issue/Return") endpoint = "issue";
    if (type == "Fine") endpoint = "fine";
    if (type == "Resource") endpoint = "resource";

    try {
      final response = await http.post(Uri.parse("$baseUrl/$endpoint"),
          headers: {"Content-Type": "application/json"},
          body: json.encode(body));
      if (response.statusCode == 200) {
        fetchLibraryData();
      }
    } catch (e) {
      print("Error adding $type: $e");
    }
  }

  // ---------------- Delete item from backend ----------------
  Future<void> deleteItem(String type, int index) async {
    // Map Flutter list name to backend type
    String backendType = "";
    if (type == "Book") backendType = "catalog";
    if (type == "Issue/Return") backendType = "issuedBooks";
    if (type == "Fine") backendType = "fines";
    if (type == "Resource") backendType = "digitalResources";

    try {
      final response = await http.delete(Uri.parse("$baseUrl/$backendType/$index"));
      if (response.statusCode == 200) {
        fetchLibraryData();
      }
    } catch (e) {
      print("Error deleting $type: $e");
    }
  }

  // ---------------- Add Dialog ----------------
  void _openAddDialog(String type) {
    final field1 = TextEditingController();
    final field2 = TextEditingController();
    final field3 = TextEditingController();

    String label1 = "";
    String label2 = "";
    String label3 = "";

    if (type == "Book") {
      label1 = "Book Title";
      label2 = "Author";
      label3 = "ISBN";
    } else if (type == "Issue/Return") {
      label1 = "Student Name";
      label2 = "Book Title";
      label3 = "Status (Issued/Returned)";
    } else if (type == "Fine") {
      label1 = "Student Name";
      label2 = "Amount (₹)";
    } else if (type == "Resource") {
      label1 = "Resource Title";
      label2 = "Link (URL)";
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Add New $type"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: field1, decoration: InputDecoration(labelText: label1)),
              TextField(controller: field2, decoration: InputDecoration(labelText: label2)),
              if (label3.isNotEmpty)
                TextField(controller: field3, decoration: InputDecoration(labelText: label3)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Map<String, dynamic> body = {};
              if (type == "Book") {
                body = {"title": field1.text, "author": field2.text, "isbn": field3.text};
              } else if (type == "Issue/Return") {
                body = {"student": field1.text, "book": field2.text, "status": field3.text};
              } else if (type == "Fine") {
                body = {"student": field1.text, "amount": field2.text};
              } else if (type == "Resource") {
                body = {"title": field1.text, "link": field2.text};
              }
              addItem(type, body);
              Navigator.pop(context);
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  void _deleteItem(String type, int index) {
    deleteItem(type, index);
  }

  // ---------------- Build UI Tabs ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Library Management"),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.white,
          tabs: [
            Tab(text: "Catalog", icon: Icon(Icons.library_books)),
            Tab(text: "Issue/Return", icon: Icon(Icons.swap_horiz)),
            Tab(text: "Fines", icon: Icon(Icons.money)),
            Tab(text: "Digital", icon: Icon(Icons.cloud_download)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCatalog(),
          _buildIssueReturn(),
          _buildFines(),
          _buildDigitalResources(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          int index = _tabController.index;
          if (index == 0) _openAddDialog("Book");
          if (index == 1) _openAddDialog("Issue/Return");
          if (index == 2) _openAddDialog("Fine");
          if (index == 3) _openAddDialog("Resource");
        },
      ),
    );
  }

  Widget _buildCatalog() {
    if (catalog.isEmpty) return Center(child: Text("No books added yet."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: catalog.length,
      itemBuilder: (context, index) {
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.book, color: Colors.blue),
            title: Text(catalog[index]["title"] ?? ""),
            subtitle: Text(
              "Author: ${catalog[index]["author"] ?? ""}\nISBN: ${catalog[index]["isbn"] ?? ""}"
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem("Book", index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIssueReturn() {
    if (issuedBooks.isEmpty) return Center(child: Text("No issue/return records yet."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: issuedBooks.length,
      itemBuilder: (context, index) {
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.swap_horiz,
                color: issuedBooks[index]["status"] == "Issued" ? Colors.red : Colors.green),
            title: Text("${issuedBooks[index]["student"] ?? ""}"),
            subtitle: Text("Book: ${issuedBooks[index]["book"] ?? ""}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  issuedBooks[index]["status"] ?? "",
                  style: TextStyle(
                    color: issuedBooks[index]["status"] == "Issued" ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteItem("Issue/Return", index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFines() {
    if (fines.isEmpty) return Center(child: Text("No fines recorded."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: fines.length,
      itemBuilder: (context, index) {
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.money, color: Colors.orange),
            title: Text(fines[index]["student"] ?? ""),
            subtitle: Text("Fine Amount: ₹${fines[index]["amount"] ?? ""}"),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem("Fine", index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDigitalResources() {
    if (digitalResources.isEmpty) return Center(child: Text("No digital resources added yet."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: digitalResources.length,
      itemBuilder: (context, index) {
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.cloud_download, color: Colors.purple),
            title: Text(digitalResources[index]["title"] ?? ""),
            subtitle: Text(digitalResources[index]["link"] ?? ""),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem("Resource", index),
            ),
          ),
        );
      },
    );
  }
}
