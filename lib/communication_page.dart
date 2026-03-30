import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CommunicationPage extends StatefulWidget {
  @override
  _CommunicationPageState createState() => _CommunicationPageState();
}

class _CommunicationPageState extends State<CommunicationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> announcements = [];
  List<Map<String, dynamic>> parentTeacherMessages = [];
  List<Map<String, dynamic>> notifications = [];

  final String baseUrl = "http://localhost:4000/api";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    fetchData();
  }

  Future<void> fetchData() async {
    final annRes = await http.get(Uri.parse('$baseUrl/announcements'));
    final msgRes = await http.get(Uri.parse('$baseUrl/messages'));
    final notifRes = await http.get(Uri.parse('$baseUrl/notifications'));

    setState(() {
      announcements = List<Map<String, dynamic>>.from(json.decode(annRes.body));
      parentTeacherMessages = List<Map<String, dynamic>>.from(json.decode(msgRes.body));
      notifications = List<Map<String, dynamic>>.from(json.decode(notifRes.body));
    });
  }

  void _addNewItem(String type) {
    TextEditingController titleController = TextEditingController();
    TextEditingController descController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add New $type"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: InputDecoration(labelText: "Title/From")),
            TextField(controller: descController, decoration: InputDecoration(labelText: "Description/Message")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              String url = '';
              Map<String, String> body = {};

              if (type == "Announcement") {
                url = '$baseUrl/announcements';
                body = {"title": titleController.text, "desc": descController.text};
              } else if (type == "Message") {
                url = '$baseUrl/messages';
                body = {"from": titleController.text, "message": descController.text};
              } else if (type == "Notification") {
                url = '$baseUrl/notifications';
                body = {"title": titleController.text, "desc": descController.text};
              }

              await http.post(Uri.parse(url), body: json.encode(body), headers: {"Content-Type": "application/json"});
              await fetchData();
              Navigator.pop(context);
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Communication"),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.white,
          tabs: [
            Tab(text: "Announcements", icon: Icon(Icons.campaign)),
            Tab(text: "Parent-Teacher", icon: Icon(Icons.chat)),
            Tab(text: "Notifications", icon: Icon(Icons.notifications)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnnouncements(),
          _buildParentTeacher(),
          _buildNotifications(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          int index = _tabController.index;
          if (index == 0) _addNewItem("Announcement");
          else if (index == 1) _addNewItem("Message");
          else _addNewItem("Notification");
        },
      ),
    );
  }

  Widget _buildAnnouncements() => ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: announcements.length,
      itemBuilder: (context, index) => Card(
        child: ListTile(
          leading: Icon(Icons.campaign, color: Colors.blue),
          title: Text(announcements[index]["title"]),
          subtitle: Text(announcements[index]["desc"]),
        ),
      ),
    );

  Widget _buildParentTeacher() => ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: parentTeacherMessages.length,
      itemBuilder: (context, index) => Card(
        child: ListTile(
          leading: Icon(Icons.chat, color: Colors.green),
          title: Text(parentTeacherMessages[index]["from"]),
          subtitle: Text(parentTeacherMessages[index]["message"]),
        ),
      ),
    );

  Widget _buildNotifications() => ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: notifications.length,
      itemBuilder: (context, index) => Card(
        child: ListTile(
          leading: Icon(Icons.notifications_active, color: Colors.red),
          title: Text(notifications[index]["title"]),
          subtitle: Text(notifications[index]["desc"]),
        ),
      ),
    );
}
