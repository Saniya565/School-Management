import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class Teacher {
  String id;
  String name;
  String subject;
  bool isPresent;
  String? leaveStatus;
  String? classAssigned;

  Teacher({
    required this.id,
    required this.name,
    required this.subject,
    this.isPresent = false,
    this.leaveStatus,
    this.classAssigned,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      subject: json['subject'] ?? '',
      isPresent: json['isPresent'] ?? false,
      leaveStatus: json['leaveStatus'],
      classAssigned: json['classAssigned'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "subject": subject,
      "isPresent": isPresent,
      "leaveStatus": leaveStatus,
      "classAssigned": classAssigned,
    };
  }
}

class TeacherManagementPage extends StatefulWidget {
  @override
  _TeacherManagementPageState createState() => _TeacherManagementPageState();
}

class _TeacherManagementPageState extends State<TeacherManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Teacher> teachers = [];

  late String baseUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // ✅ Auto-detect API base URL
    if (kIsWeb) {
      final host = Uri.base.host;
      baseUrl = "http://$host:4000/api/teachers";
    } else {
      baseUrl = "http://10.0.2.2:4000/api/teachers";
    }

    _fetchTeachers();
  }

  Future<void> _fetchTeachers() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          teachers =
              data.map((e) => Teacher.fromJson(e as Map<String, dynamic>)).toList();
        });
      }
    } catch (e) {
      print("Fetch error: $e");
    }
  }

  Future<void> _saveTeacher(Teacher teacher, {String? id}) async {
    try {
      http.Response res;
      if (id == null || id.isEmpty) {
        // Add
        res = await http.post(
          Uri.parse(baseUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(teacher.toJson()),
        );
        if (res.statusCode == 201 || res.statusCode == 200) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          final serverTeacher = Teacher.fromJson(body);
          setState(() => teachers.add(serverTeacher));
        }
      } else {
        // Update
        res = await http.put(
          Uri.parse("$baseUrl/$id"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(teacher.toJson()),
        );
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          final serverTeacher = Teacher.fromJson(body);
          setState(() {
            final index = teachers.indexWhere((t) => t.id == id);
            if (index != -1) teachers[index] = serverTeacher;
          });
        }
      }
    } catch (e) {
      print("Save error: $e");
    }
  }

  Future<void> _deleteTeacher(int index) async {
    final id = teachers[index].id;
    try {
      final res = await http.delete(Uri.parse("$baseUrl/$id"));
      if (res.statusCode == 200) {
        setState(() => teachers.removeAt(index));
      }
    } catch (e) {
      print("Delete error: $e");
    }
  }

  void _showTeacherDialog({Teacher? teacher, int? index}) {
    final nameController = TextEditingController(text: teacher?.name ?? "");
    final subjectController = TextEditingController(text: teacher?.subject ?? "");
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(teacher == null ? "Add Teacher" : "Edit Teacher"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: InputDecoration(labelText: "Name")),
              TextField(controller: subjectController, decoration: InputDecoration(labelText: "Subject")),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                final newTeacher = Teacher(
                  id: teacher?.id ?? "",
                  name: nameController.text,
                  subject: subjectController.text,
                  isPresent: teacher?.isPresent ?? false,
                  leaveStatus: teacher?.leaveStatus,
                  classAssigned: teacher?.classAssigned,
                );
                _saveTeacher(newTeacher, id: teacher?.id);
                Navigator.pop(context);
              },
              child: Text("Save"),
            )
          ],
        );
      },
    );
  }

  void _showClassAssignDialog(Teacher teacher) {
    final classController = TextEditingController(text: teacher.classAssigned ?? "");
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Assign Class to ${teacher.name}"),
          content: TextField(
            controller: classController,
            decoration: InputDecoration(labelText: "Enter Class Name"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (classController.text.trim().isNotEmpty) {
                  setState(() {
                    teacher.classAssigned = classController.text.trim();
                  });
                  _saveTeacher(teacher, id: teacher.id);
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showAddClassDialog() {
    if (teachers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No teachers available to assign class.")),
      );
      return;
    }

    String? selectedTeacherId;
    final classController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Add Class Allocation"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                hint: Text("Select Teacher"),
                items: teachers
                    .map((t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(t.name),
                        ))
                    .toList(),
                onChanged: (val) {
                  selectedTeacherId = val;
                },
              ),
              SizedBox(height: 10),
              TextField(
                controller: classController,
                decoration: InputDecoration(labelText: "Enter Class Name"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (selectedTeacherId != null &&
                    classController.text.trim().isNotEmpty) {
                  final teacher = teachers.firstWhere((t) => t.id == selectedTeacherId);
                  setState(() {
                    teacher.classAssigned = classController.text.trim();
                  });
                  _saveTeacher(teacher, id: teacher.id);
                  Navigator.pop(context);
                }
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Teacher Management"),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "Profiles", icon: Icon(Icons.person)),
            Tab(text: "Attendance", icon: Icon(Icons.check_circle)),
            Tab(text: "Leaves", icon: Icon(Icons.leave_bags_at_home)),
            Tab(text: "Class Allocation", icon: Icon(Icons.class_)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfilesTab(),
          _buildAttendanceTab(),
          _buildLeavesTab(),
          _buildClassAllocationTab(),
        ],
      ),
      floatingActionButton: _tabController.index == 3
          ? FloatingActionButton(
              child: Icon(Icons.add),
              onPressed: _showAddClassDialog, // ✅ Add class via form
            )
          : FloatingActionButton(
              child: Icon(Icons.add),
              onPressed: () => _showTeacherDialog(), // Add teacher
            ),
    );
  }

  Widget _buildProfilesTab() {
    return teachers.isEmpty
        ? Center(child: Text("No teachers added yet."))
        : ListView.builder(
            itemCount: teachers.length,
            itemBuilder: (ctx, i) {
              final t = teachers[i];
              return Card(
                child: ListTile(
                  title: Text(t.name),
                  subtitle: Text("Subject: ${t.subject}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showTeacherDialog(teacher: t, index: i),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteTeacher(i),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildAttendanceTab() {
    return ListView.builder(
      itemCount: teachers.length,
      itemBuilder: (ctx, i) {
        final t = teachers[i];
        return Card(
          child: CheckboxListTile(
            title: Text(t.name),
            subtitle: Text(t.subject),
            value: t.isPresent,
            onChanged: (val) {
              setState(() => t.isPresent = val ?? false);
              _saveTeacher(t, id: t.id);
            },
          ),
        );
      },
    );
  }

  Widget _buildLeavesTab() {
    return ListView.builder(
      itemCount: teachers.length,
      itemBuilder: (ctx, i) {
        final t = teachers[i];
        return Card(
          child: ListTile(
            title: Text(t.name),
            subtitle: Text("Leave Status: ${t.leaveStatus ?? 'None'}"),
            trailing: DropdownButton<String>(
              value: t.leaveStatus,
              hint: Text("Set Leave"),
              items: ["Approved", "Pending", "Rejected"]
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) {
                setState(() => t.leaveStatus = val);
                _saveTeacher(t, id: t.id);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildClassAllocationTab() {
    return teachers.isEmpty
        ? Center(child: Text("No teachers available."))
        : ListView.builder(
            itemCount: teachers.length,
            itemBuilder: (ctx, i) {
              final t = teachers[i];
              return Card(
                child: ListTile(
                  title: Text(t.name),
                  subtitle:
                      Text("Class Assigned: ${t.classAssigned ?? 'Not Assigned'}"),
                  trailing: IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showClassAssignDialog(t),
                  ),
                ),
              );
            },
          );
  }
}
