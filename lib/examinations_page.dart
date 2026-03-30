import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ExaminationsPage extends StatefulWidget {
  final int initialTab;
  ExaminationsPage({this.initialTab = 0}); 
  @override
  _ExaminationsPageState createState() => _ExaminationsPageState();
}

class _ExaminationsPageState extends State<ExaminationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> examSchedule = [];
  List<Map<String, dynamic>> grading = [];
  List<Map<String, dynamic>> reportCards = [];
  List<Map<String, dynamic>> transcripts = [];

  final String baseUrl = "http://localhost:4000/api"; // ⚡ Update if needed

  @override
void initState() {
  super.initState();
  _tabController = TabController(length: 4, vsync: this);
  _tabController.index = widget.initialTab; // 👈 Set initial tab
  _fetchAllData();
}


  Future<void> _fetchAllData() async {
    await _fetchExams();
    await _fetchGrades();
    await _fetchReportCards();
    await _fetchTranscripts();
  }

  // ---------------- API CALLS ----------------
  Future<void> _fetchExams() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/exams"));
      if (res.statusCode == 200) {
        setState(() {
          examSchedule = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching exams: $e");
    }
  }

  Future<void> _fetchGrades() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/grades"));
      if (res.statusCode == 200) {
        setState(() {
          grading = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching grades: $e");
    }
  }

  Future<void> _fetchReportCards() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/report-cards"));
      if (res.statusCode == 200) {
        setState(() {
          reportCards =
              List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching report cards: $e");
    }
  }

  Future<void> _fetchTranscripts() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/transcripts"));
      if (res.statusCode == 200) {
        setState(() {
          transcripts =
              List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching transcripts: $e");
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Examinations & Results"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.white,
          tabs: const [
            Tab(text: "Scheduling", icon: Icon(Icons.schedule)),
            Tab(text: "Grading", icon: Icon(Icons.grade)),
            Tab(text: "Report Cards", icon: Icon(Icons.description)),
            Tab(text: "Transcripts", icon: Icon(Icons.file_copy)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSchedulingTab(),
          _buildGradingTab(),
          _buildReportCardTab(),
          _buildTranscriptTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          int index = _tabController.index;
          if (index == 0) {
            _showAddExamDialog();
          } else if (index == 1) {
            _showAddGradeDialog();
          } else if (index == 2) {
            _showAddReportCardDialog();
          } else if (index == 3) {
            _showAddTranscriptDialog();
          }
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blueGrey,
      ),
    );
  }

  // ---------------- Scheduling Tab ----------------
  Widget _buildSchedulingTab() {
    return examSchedule.isEmpty
        ? Center(child: Text("No exams scheduled yet."))
        : ListView.builder(
            itemCount: examSchedule.length,
            itemBuilder: (context, index) {
              return Card(
                child: ListTile(
                  leading: Icon(Icons.event),
                  title: Text(examSchedule[index]['subject'] ?? ""),
                  subtitle: Text("Date: ${examSchedule[index]['date']}"),
                ),
              );
            },
          );
  }

  void _showAddExamDialog() {
    String subject = "";
    String date = "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Exam"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: "Subject"),
                onChanged: (val) => subject = val,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Date (YYYY-MM-DD)"),
                onChanged: (val) => date = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final res = await http.post(
                  Uri.parse("$baseUrl/exams"),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({"subject": subject, "date": date}),
                );
                if (res.statusCode == 200) {
                  _fetchExams();
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            )
          ],
        );
      },
    );
  }

  // ---------------- Grading Tab ----------------
  Widget _buildGradingTab() {
    return grading.isEmpty
        ? Center(child: Text("No grades assigned yet."))
        : ListView.builder(
            itemCount: grading.length,
            itemBuilder: (context, index) {
              return Card(
                child: ListTile(
                  title: Text("Student: ${grading[index]['student']}"),
                  subtitle: Text("Subject: ${grading[index]['subject']}"),
                  trailing: Text("Grade: ${grading[index]['grade']}"),
                ),
              );
            },
          );
  }

  void _showAddGradeDialog() {
    String student = "";
    String subject = "";
    String grade = "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Grade"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: "Student Name"),
                onChanged: (val) => student = val,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Subject"),
                onChanged: (val) => subject = val,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Grade"),
                onChanged: (val) => grade = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final res = await http.post(
                  Uri.parse("$baseUrl/grades"),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode(
                      {"student": student, "subject": subject, "grade": grade}),
                );
                if (res.statusCode == 200) {
                  _fetchGrades();
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            )
          ],
        );
      },
    );
  }

  // ---------------- Report Cards Tab ----------------
  Widget _buildReportCardTab() {
    return reportCards.isEmpty
        ? Center(child: Text("No report cards added yet."))
        : ListView.builder(
            itemCount: reportCards.length,
            itemBuilder: (context, index) {
              return Card(
                child: ListTile(
                  title: Text("Student: ${reportCards[index]['student']}"),
                  subtitle: Text("Remarks: ${reportCards[index]['remarks']}"),
                  trailing: Icon(Icons.description, color: Colors.blue),
                ),
              );
            },
          );
  }

  void _showAddReportCardDialog() {
    String student = "";
    String remarks = "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Report Card"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: "Student Name"),
                onChanged: (val) => student = val,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Remarks"),
                onChanged: (val) => remarks = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final res = await http.post(
                  Uri.parse("$baseUrl/report-cards"),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({"student": student, "remarks": remarks}),
                );
                if (res.statusCode == 200) {
                  _fetchReportCards();
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            )
          ],
        );
      },
    );
  }

  // ---------------- Transcript Tab ----------------
  Widget _buildTranscriptTab() {
    return transcripts.isEmpty
        ? Center(child: Text("No transcripts added yet."))
        : ListView.builder(
            itemCount: transcripts.length,
            itemBuilder: (context, index) {
              return Card(
                child: ListTile(
                  title: Text("Student: ${transcripts[index]['student']}"),
                  subtitle: Text("Subjects: ${transcripts[index]['subjects']}"),
                  trailing: Icon(Icons.file_copy, color: Colors.green),
                ),
              );
            },
          );
  }

  void _showAddTranscriptDialog() {
    String student = "";
    String subjects = "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Transcript"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: "Student Name"),
                onChanged: (val) => student = val,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Subjects & Marks"),
                onChanged: (val) => subjects = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final res = await http.post(
                  Uri.parse("$baseUrl/transcripts"),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({"student": student, "subjects": subjects}),
                );
                if (res.statusCode == 200) {
                  _fetchTranscripts();
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            )
          ],
        );
      },
    );
  }
}
