import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StudentManagementPage extends StatefulWidget {
  final int initialTabIndex; // just declare it, no @override needed

  StudentManagementPage({this.initialTabIndex = 0}); // constructor with default value

  @override
  _StudentManagementPageState createState() => _StudentManagementPageState();
}

class _StudentManagementPageState extends State<StudentManagementPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController classController = TextEditingController();
  final TextEditingController parentContactController = TextEditingController();

  List<Map<String, dynamic>> students = []; // fetched from DB

  late TabController _tabController;

  final String baseUrl = "http://localhost:4000/api/students"; // backend URL

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex, // use the passed index
    );
    fetchStudents();
  }

  // ---------------- Fetch Students ----------------
  Future<void> fetchStudents() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/all"));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          students = data.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      print("❌ Error fetching students: $e");
    }
  }

  // ---------------- Save Student ----------------
  Future<void> saveStudent() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await http.post(
          Uri.parse("$baseUrl/add"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "name": nameController.text,
            "class": classController.text,
            "parent": parentContactController.text,
          }),
        );

        if (response.statusCode == 201) {
          nameController.clear();
          classController.clear();
          parentContactController.clear();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("✅ Student added successfully")),
          );

          fetchStudents(); // refresh list
        } else {
          print("❌ Error: ${response.body}");
        }
      } catch (e) {
        print("❌ Save student error: $e");
      }
    }
  }

  // ---------------- Update Attendance ----------------
  Future<void> updateAttendance(String id, bool present) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/attendance/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"present": present}),
      );

      if (response.statusCode == 200) {
        fetchStudents(); // refresh
      }
    } catch (e) {
      print("❌ Attendance update error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Student Management", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.teal,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: Icon(Icons.add, color: Colors.blue),
              child: Text("Admission", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
            Tab(
              icon: Icon(Icons.people, color: Colors.green),
              child: Text("Profiles", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ),
            Tab(
              icon: Icon(Icons.check, color: Colors.orange),
              child: Text("Attendance", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            ),
            Tab(
              icon: Icon(Icons.badge, color: Colors.purple),
              child: Text("ID Cards", style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ---------------- Admission ----------------
          SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("New Admission", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 16),

                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: "Student Name",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) => value == null || value.isEmpty ? "Enter student name" : null,
                      ),
                      SizedBox(height: 12),

                      TextFormField(
                        controller: classController,
                        decoration: InputDecoration(
                          labelText: "Class",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          prefixIcon: Icon(Icons.school),
                        ),
                        validator: (value) => value == null || value.isEmpty ? "Enter class" : null,
                      ),
                      SizedBox(height: 12),

                      TextFormField(
                        controller: parentContactController,
                        decoration: InputDecoration(
                          labelText: "Parent Contact",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          prefixIcon: Icon(Icons.phone),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) => value == null || value.isEmpty ? "Enter contact number" : null,
                      ),
                      SizedBox(height: 20),

                      Center(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: saveStudent,
                          child: Text("Save", style: TextStyle(fontSize: 18, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---------------- Profiles ----------------
          students.isEmpty
              ? Center(child: Text("No students added yet"))
              : ListView.builder(
                  padding: EdgeInsets.all(10),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(Icons.person, color: Colors.teal),
                        title: Text(student["name"]),
                        subtitle: Text("Class: ${student["class"]} | Parent: ${student["parent"]}"),
                      ),
                    );
                  },
                ),

          // ---------------- Attendance ----------------
          students.isEmpty
              ? Center(child: Text("No students for attendance"))
              : ListView.builder(
                  padding: EdgeInsets.all(10),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return Card(
                      child: CheckboxListTile(
                        title: Text(student["name"]),
                        subtitle: Text("Class: ${student["class"]}"),
                        value: student["present"] ?? false,
                        onChanged: (value) {
                          updateAttendance(student["_id"], value ?? false);
                        },
                      ),
                    );
                  },
                ),

          // ---------------- ID Cards ----------------
          students.isEmpty
              ? Center(child: Text("No students to generate ID cards"))
              : ListView.builder(
                  padding: EdgeInsets.all(10),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return Card(
                      color: Colors.teal.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("STUDENT ID CARD",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.teal)),
                            Divider(),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  child: Icon(Icons.person, size: 30),
                                ),
                                SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Name: ${student["name"]}",
                                        style: TextStyle(fontSize: 16)),
                                    Text("Class: ${student["class"]}"),
                                    Text("Parent: ${student["parent"]}"),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
