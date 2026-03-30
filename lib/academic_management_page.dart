import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AcademicManagementPage extends StatefulWidget {
  final int initialTab;

  AcademicManagementPage({this.initialTab = 0});

  @override
  _AcademicManagementPageState createState() => _AcademicManagementPageState();
}

class _AcademicManagementPageState extends State<AcademicManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> classes = [];
  List<Map<String, dynamic>> timetable = [];
  List<Map<String, dynamic>> assignments = [];
  List<Map<String, dynamic>> curriculum = [];

  final String apiUrl = "http://localhost:4000/api/academic"; // Backend API

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.index = widget.initialTab;
    _fetchData();
  }

  // ---------------- Fetch Data ----------------
  Future<void> _fetchData() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          classes = data
              .where((e) => e["type"] == "Class")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
          timetable = data
              .where((e) => e["type"] == "Timetable")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
          assignments = data
              .where((e) => e["type"] == "Assignment")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
          curriculum = data
              .where((e) => e["type"] == "Curriculum")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  // ---------------- Add Item ----------------
  Future<void> _addNewItem(String type, Map<String, dynamic> item) async {
    try {
      final res = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"type": type, "data": item}),
      );
      if (res.statusCode == 201) {
        _fetchData();
      }
    } catch (e) {
      print("Error adding data: $e");
    }
  }

  // ---------------- Add Dialog ----------------
  void _showAddDialog(String type) {
    String f1 = "", f2 = "", f3 = "";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add $type"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (type == "Class") ...[
                TextField(
                  onChanged: (v) => f1 = v,
                  decoration: InputDecoration(labelText: "Class Name"),
                ),
                TextField(
                  onChanged: (v) => f2 = v,
                  decoration: InputDecoration(labelText: "Strength"),
                  keyboardType: TextInputType.number,
                ),
              ],
              if (type == "Timetable") ...[
                TextField(onChanged: (v) => f1 = v, decoration: InputDecoration(labelText: "Day")),
                TextField(onChanged: (v) => f2 = v, decoration: InputDecoration(labelText: "Period 1")),
                TextField(onChanged: (v) => f3 = v, decoration: InputDecoration(labelText: "Period 2")),
              ],
              if (type == "Assignment") ...[
                TextField(onChanged: (v) => f1 = v, decoration: InputDecoration(labelText: "Title")),
                TextField(onChanged: (v) => f2 = v, decoration: InputDecoration(labelText: "Due Date")),
              ],
              if (type == "Curriculum") ...[
                TextField(onChanged: (v) => f1 = v, decoration: InputDecoration(labelText: "Subject")),
                TextField(onChanged: (v) => f2 = v, decoration: InputDecoration(labelText: "Topics")),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            child: Text("Add"),
            onPressed: () {
              Map<String, dynamic> item = {};
              if (type == "Class") item = {"name": f1, "strength": f2};
              if (type == "Timetable") item = {"day": f1, "p1": f2, "p2": f3};
              if (type == "Assignment") item = {"title": f1, "due": f2};
              if (type == "Curriculum") item = {"subject": f1, "topics": f2};

              _addNewItem(type, item);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // ---------------- Build UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Academic Management"),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "Classes"),
            Tab(text: "Timetable"),
            Tab(text: "Assignments"),
            Tab(text: "Curriculum"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTab("Class", classes),
          _buildTab("Timetable", timetable),
          _buildTab("Assignment", assignments),
          _buildTab("Curriculum", curriculum),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          switch (_tabController.index) {
            case 0:
              _showAddDialog("Class");
              break;
            case 1:
              _showAddDialog("Timetable");
              break;
            case 2:
              _showAddDialog("Assignment");
              break;
            case 3:
              _showAddDialog("Curriculum");
              break;
          }
        },
      ),
    );
  }

  Widget _buildTab(String type, List<Map<String, dynamic>> items) {
    return Column(
      children: [
        Expanded(
          child: items.isEmpty
              ? Center(child: Text("No $type added"))
              : ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (context, i) => Card(
                    elevation: 3,
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(_formatItem(type, items[i])),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  String _formatItem(String type, Map<String, dynamic> item) {
    switch (type) {
      case "Class":
        return "${item['name']} (Strength: ${item['strength']})";
      case "Timetable":
        return "${item['day']} → ${item['p1']}, ${item['p2']}";
      case "Assignment":
        return "${item['title']} (Due: ${item['due']})";
      case "Curriculum":
        return "${item['subject']} → ${item['topics']}";
      default:
        return item.toString();
    }
  }
}
