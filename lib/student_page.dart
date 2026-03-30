import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Import other pages
import 'library_page.dart';
import 'transport_page.dart';

class StudentPage extends StatelessWidget {
  const StudentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Student Dashboard")),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          ModuleCard(
            title: "Profile",
            icon: Icons.person,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePage()),
              );
            },
          ),
          ModuleCard(
            title: "Attendance",
            icon: Icons.check_box,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AttendancePage()),
              );
            },
          ),
          ModuleCard(
            title: "Timetable",
            icon: Icons.schedule,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TimetablePage()),
              );
            },
          ),
          ModuleCard(
            title: "Assignments",
            icon: Icons.assignment,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AssignmentPage()),
              );
            },
          ),
          ModuleCard(
            title: "Library",
            icon: Icons.library_books,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LibraryManagementPage()),
              );
            },
          ),
          ModuleCard(
            title: "Transport",
            icon: Icons.directions_bus,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TransportManagementPage()),
              );
            },
          ),
          // ✅ Grading -> Open only Report Cards
          ModuleCard(
            title: "Grading",
            icon: Icons.description,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReportCardsPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------- ModuleCard ----------------
class ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ModuleCard({
    required this.title,
    required this.icon,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      child: ListTile(
        leading: Icon(icon, size: 32, color: Colors.blueAccent),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ---------------- Profile Page ----------------
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<Map<String, dynamic>> students = [];
  final String apiUrl = "http://localhost:4000/api/students/all";

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          students = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching students: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Student Profiles")),
      body: students.isEmpty
          ? Center(child: Text("No students added yet"))
          : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: students.length,
              itemBuilder: (_, i) {
                final student = students[i];
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.person, color: Colors.teal),
                    title: Text(student["name"]),
                    subtitle: Text(
                        "Class: ${student["class"]} | Parent: ${student["parent"]}"),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- Attendance Page ----------------
class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  _AttendancePageState createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  List<Map<String, dynamic>> students = [];
  final String apiUrl = "http://localhost:4000/api/students/all";

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          students = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching students: $e");
    }
  }

  Future<void> updateAttendance(String id, bool present) async {
    try {
      await http.put(
        Uri.parse("http://localhost:4000/api/students/attendance/$id"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"present": present}),
      );
      fetchStudents();
    } catch (e) {
      print("Error updating attendance: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Attendance")),
      body: students.isEmpty
          ? Center(child: Text("No students for attendance"))
          : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: students.length,
              itemBuilder: (_, i) {
                final student = students[i];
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
    );
  }
}

// ---------------- Timetable Page ----------------
class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  _TimetablePageState createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  List<Map<String, dynamic>> timetable = [];
  final String apiUrl = "http://localhost:4000/api/academic";

  @override
  void initState() {
    super.initState();
    fetchTimetable();
  }

  Future<void> fetchTimetable() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        setState(() {
          timetable = data
              .where((e) => e["type"] == "Timetable")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
        });
      }
    } catch (e) {
      print("Error fetching timetable: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Timetable")),
      body: timetable.isEmpty
          ? Center(child: Text("No timetable available"))
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: timetable.length,
              itemBuilder: (_, i) {
                final item = timetable[i];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text("${item['day']}"),
                    subtitle:
                        Text("Period 1: ${item['p1']}\nPeriod 2: ${item['p2']}"),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- Assignment Page ----------------
class AssignmentPage extends StatefulWidget {
  const AssignmentPage({super.key});

  @override
  _AssignmentPageState createState() => _AssignmentPageState();
}

class _AssignmentPageState extends State<AssignmentPage> {
  List<Map<String, dynamic>> assignments = [];
  final String apiUrl = "http://localhost:4000/api/academic";

  @override
  void initState() {
    super.initState();
    fetchAssignments();
  }

  Future<void> fetchAssignments() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        setState(() {
          assignments = data
              .where((e) => e["type"] == "Assignment")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
        });
      }
    } catch (e) {
      print("Error fetching assignments: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Assignments")),
      body: assignments.isEmpty
          ? Center(child: Text("No assignments available"))
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: assignments.length,
              itemBuilder: (_, i) {
                final item = assignments[i];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(item['title']),
                    subtitle: Text("Due Date: ${item['due']}"),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- Report Cards Page ----------------
class ReportCardsPage extends StatefulWidget {
  const ReportCardsPage({super.key});

  @override
  _ReportCardsPageState createState() => _ReportCardsPageState();
}

class _ReportCardsPageState extends State<ReportCardsPage> {
  List<Map<String, dynamic>> reportCards = [];
  final String apiUrl = "http://localhost:4000/api/report-cards";

  @override
  void initState() {
    super.initState();
    fetchReportCards();
  }

  Future<void> fetchReportCards() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          reportCards = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching report cards: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Report Cards")),
      body: reportCards.isEmpty
          ? Center(child: Text("No report cards available"))
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: reportCards.length,
              itemBuilder: (_, i) {
                final item = reportCards[i];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text("Student: ${item['student']}"),
                    subtitle: Text("Remarks: ${item['remarks']}"),
                    trailing: Icon(Icons.description, color: Colors.blue),
                  ),
                );
              },
            ),
    );
  }
}
