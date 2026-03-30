import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'communication_page.dart';

class TeacherPage extends StatefulWidget {
  @override
  _TeacherPageState createState() => _TeacherPageState();
}

class _TeacherPageState extends State<TeacherPage> {
  final String academicApiUrl = "http://localhost:4000/api/academic";
  final String studentApiUrl = "http://localhost:4000/api/students/all";
  final String gradingApiUrl = "http://localhost:4000/api/grades";
  final String teacherApiUrl = "http://localhost:4000/api/teachers"; // ✅ for leave records

  List<Map<String, dynamic>> timetable = [];
  List<Map<String, dynamic>> assignments = [];
  List<Map<String, dynamic>> attendance = [];
  List<Map<String, dynamic>> grading = [];
  List<Map<String, dynamic>> leaveRecords = []; // ✅ leave data

  bool loading = false;

  // ---------------- Fetch Academic Data ----------------
  Future<void> fetchAcademicData() async {
    try {
      final res = await http.get(Uri.parse(academicApiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          timetable = data
              .where((e) => e["type"] == "Timetable")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
          assignments = data
              .where((e) => e["type"] == "Assignment")
              .map((e) => Map<String, dynamic>.from(e["data"]))
              .toList();
        });
      }
    } catch (e) {
      print("Error fetching academic data: $e");
    }
  }

  // ---------------- Fetch Attendance ----------------
  Future<void> fetchAttendance() async {
    try {
      final res = await http.get(Uri.parse(studentApiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          attendance = data.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      print("Error fetching attendance: $e");
    }
  }

  // ---------------- Fetch Grading ----------------
  Future<void> fetchGrading() async {
    try {
      final res = await http.get(Uri.parse(gradingApiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          grading = data.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      print("Error fetching grading: $e");
    }
  }

  // ---------------- Fetch Leave Records (from TeacherManagementPage data) ----------------
  Future<void> fetchLeaveRecords() async {
    try {
      final res = await http.get(Uri.parse(teacherApiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          // ✅ Only keep leaveStatus info
          leaveRecords = data
              .where((t) => (t["leaveStatus"] != null && t["leaveStatus"] != ""))
              .map((t) => {
                    "name": t["name"],
                    "subject": t["subject"],
                    "leaveStatus": t["leaveStatus"] ?? "None",
                  })
              .toList();
        });
      }
    } catch (e) {
      print("Error fetching leave records: $e");
    }
  }

  // ---------------- Fetch All Data ----------------
  Future<void> fetchAllData() async {
    setState(() => loading = true);
    await Future.wait([fetchAcademicData(), fetchAttendance(), fetchGrading()]);
    setState(() => loading = false);
  }

  // ---------------- Show Data Dialog ----------------
  void _showDataDialog(String title, List<Map<String, dynamic>> items) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Container(
          width: double.maxFinite,
          child: items.isEmpty
              ? Text("No $title available")
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    if (title == "Class Timetable") {
                      return ListTile(
                        title: Text("${item['day']}"),
                        subtitle: Text("${item['p1']}, ${item['p2']}"),
                      );
                    } else if (title == "Assignments") {
                      return ListTile(
                        title: Text("${item['title']}"),
                        subtitle: Text("Due: ${item['due']}"),
                      );
                    } else if (title == "Attendance") {
                      return ListTile(
                        title: Text(item["name"] ?? ""),
                        subtitle: Text("Class: ${item["class"]}"),
                        trailing: Icon(
                          (item["present"] ?? false)
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: (item["present"] ?? false)
                              ? Colors.green
                              : Colors.red,
                        ),
                      );
                    } else if (title == "Grading") {
                      return ListTile(
                        title: Text(item["student"] ?? ""),
                        subtitle: Text("Subject: ${item["subject"]}"),
                        trailing: Text("Grade: ${item["grade"] ?? ""}"),
                      );
                    } else if (title == "Leave Records") {
                      return ListTile(
                        title: Text(item["name"] ?? ""),
                        subtitle: Text("Subject: ${item["subject"]}"),
                        trailing: Text(
                          "Status: ${item["leaveStatus"]}",
                          style: TextStyle(
                            color: item["leaveStatus"] == "Approved"
                                ? Colors.green
                                : item["leaveStatus"] == "Pending"
                                    ? Colors.orange
                                    : Colors.red,
                          ),
                        ),
                      );
                    }
                    return SizedBox.shrink();
                  },
                ),
        ),
        actions: [
          TextButton(
            child: Text("Close"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Teacher Dashboard")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.all(16),
              children: [
                _buildModuleCard(
                  title: "Class Timetable",
                  icon: Icons.schedule,
                  onTap: () => _showDataDialog("Class Timetable", timetable),
                ),
                _buildModuleCard(
                  title: "Assignments",
                  icon: Icons.assignment,
                  onTap: () => _showDataDialog("Assignments", assignments),
                ),
                _buildModuleCard(
                  title: "Attendance",
                  icon: Icons.check_circle,
                  onTap: () => _showDataDialog("Attendance", attendance),
                ),
                _buildModuleCard(
                  title: "Grading",
                  icon: Icons.grade,
                  onTap: () => _showDataDialog("Grading", grading),
                ),
                _buildModuleCard(
                  title: "Leave Records",
                  icon: Icons.time_to_leave,
                  onTap: () async {
                    setState(() => loading = true);
                    await fetchLeaveRecords(); // ✅ only leaves from TeacherManagementPage
                    setState(() => loading = false);
                    _showDataDialog("Leave Records", leaveRecords);
                  },
                ),
                _buildModuleCard(
                  title: "Communication",
                  icon: Icons.message,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommunicationPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildModuleCard({
    required String title,
    required IconData icon,
    VoidCallback? onTap,
  }) {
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
