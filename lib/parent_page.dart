import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'communication_page.dart';

class ParentPage extends StatelessWidget {
  const ParentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Parent Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          ModuleCard(
            title: "Results & Reports",
            icon: Icons.insert_chart,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReportCardsScreen()),
              );
            },
          ),
          ModuleCard(
            title: "Fee Payments",
            icon: Icons.payment,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FeeCollectionScreen()),
              );
            },
          ),
          ModuleCard(
            title: "Timetable",
            icon: Icons.schedule,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TimetableScreen()),
              );
            },
          ),
          ModuleCard(
            title: "Communication",
            icon: Icons.chat,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CommunicationPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ----------------- FEE COLLECTION SCREEN -----------------

class FeeCollectionScreen extends StatefulWidget {
  @override
  State<FeeCollectionScreen> createState() => _FeeCollectionScreenState();
}

class _FeeCollectionScreenState extends State<FeeCollectionScreen> {
  List<Map<String, dynamic>> feeCollections = [];
  final String baseUrl = "http://localhost:4000/api";

  @override
  void initState() {
    super.initState();
    fetchFeeCollection();
  }

  Future<void> fetchFeeCollection() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/fee-collection'));
      if (res.statusCode == 200) {
        setState(() {
          feeCollections =
              List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching fee collection: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Fee Collection"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
      ),
      body: feeCollections.isEmpty
          ? Center(child: Text("No fee collection data available"))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: feeCollections.length,
              itemBuilder: (context, i) {
                final item = feeCollections[i];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: Icon(Icons.person),
                    title: Text("Student: ${item['studentName']}"),
                    subtitle: Text("${item['status']} Fee: ₹${item['amount']}"),
                    trailing: item['status'] == 'Paid'
                        ? Icon(Icons.check_circle, color: Colors.green)
                        : ElevatedButton(
                            child: Text("Collect"),
                            onPressed: () {},
                          ),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------- TIMETABLE SCREEN -----------------

class TimetableScreen extends StatefulWidget {
  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  List timetable = [];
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
        final List data = jsonDecode(res.body);
        setState(() {
          timetable = data
              .where((e) => e["type"] == "Timetable")
              .map((e) => e["data"])
              .toList();
        });
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Timetable"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
      ),
      body: timetable.isEmpty
          ? Center(child: Text("No timetable data available"))
          : ListView(
              children: timetable.map((item) {
                return ListTile(
                  leading: Icon(Icons.calendar_today, color: Colors.blueAccent),
                  title: Text("${item['day']}"),
                  subtitle: Text("P1: ${item['p1']} | P2: ${item['p2']}"),
                );
              }).toList(),
            ),
    );
  }
}

// ----------------- REPORT CARDS SCREEN -----------------

class ReportCardsScreen extends StatefulWidget {
  @override
  _ReportCardsScreenState createState() => _ReportCardsScreenState();
}

class _ReportCardsScreenState extends State<ReportCardsScreen> {
  List<Map<String, dynamic>> reportCards = [];
  final String baseUrl = "http://localhost:4000/api";

  @override
  void initState() {
    super.initState();
    _fetchReportCards();
  }

  Future<void> _fetchReportCards() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/report-cards"));
      if (res.statusCode == 200) {
        setState(() {
          reportCards = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      }
    } catch (e) {
      print("Error fetching reports: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Report Cards"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
      ),
      body: reportCards.isEmpty
          ? Center(child: Text("No report cards available yet"))
          : ListView.builder(
              itemCount: reportCards.length,
              itemBuilder: (_, i) {
                final card = reportCards[i];
                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    leading: Icon(Icons.description, color: Colors.blueAccent),
                    title: Text("Student: ${card['student']}"),
                    subtitle: Text("Remarks: ${card['remarks']}"),
                  ),
                );
              },
            ),
    );
  }
}

// ----------------- MODULE CARD -----------------

class ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const ModuleCard(
      {required this.title, required this.icon, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, size: 32, color: Colors.blueAccent),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
