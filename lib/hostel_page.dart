import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HostelManagementPage extends StatefulWidget {
  const HostelManagementPage({super.key});

  @override
  State<HostelManagementPage> createState() => _HostelManagementPageState();
}

class _HostelManagementPageState extends State<HostelManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> rooms = [];
  List<Map<String, dynamic>> meals = [];

  // ⚠️ Replace with your actual LAN IP or emulator IP
  final String baseUrl = "http://127.0.0.1:4000/api/hostel";


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final roomsResponse = await http.get(Uri.parse('$baseUrl/rooms'));
      final mealsResponse = await http.get(Uri.parse('$baseUrl/meals'));

      if (roomsResponse.statusCode == 200 && mealsResponse.statusCode == 200) {
        setState(() {
          rooms =
              List<Map<String, dynamic>>.from(json.decode(roomsResponse.body));
          meals =
              List<Map<String, dynamic>>.from(json.decode(mealsResponse.body));
        });
      } else {
        debugPrint("Error fetching data: "
            "Rooms ${roomsResponse.statusCode}, Meals ${mealsResponse.statusCode}");
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
  }

  void _openAddDialog(String type) {
    final field1 = TextEditingController();
    final field2 = TextEditingController();
    final field3 = TextEditingController();

    bool isSubmitting = false;

    String label1 = "", label2 = "", label3 = "";
    if (type == "Room") {
      label1 = "Student Name";
      label2 = "Room Number";
      label3 = "Occupancy";
    } else {
      label1 = "Meal Type";
      label2 = "Menu";
      label3 = "Timing";
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text("Add New $type"),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                        controller: field1,
                        decoration: InputDecoration(labelText: label1)),
                    TextField(
                        controller: field2,
                        decoration: InputDecoration(labelText: label2)),
                    TextField(
                        controller: field3,
                        decoration: InputDecoration(labelText: label3)),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed:
                        isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text("Cancel")),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          setStateDialog(() => isSubmitting = true);
                          try {
                            http.Response res;
                            if (type == "Room") {
                              res = await http.post(
                                Uri.parse('$baseUrl/rooms'),
                                headers: {'Content-Type': 'application/json'},
                                body: json.encode({
                                  "student": field1.text,
                                  "room": field2.text,
                                  "occupancy": field3.text,
                                }),
                              );
                            } else {
                              res = await http.post(
                                Uri.parse('$baseUrl/meals'),
                                headers: {'Content-Type': 'application/json'},
                                body: json.encode({
                                  "type": field1.text,
                                  "menu": field2.text,
                                  "time": field3.text,
                                }),
                              );
                            }

                            if (res.statusCode == 200 ||
                                res.statusCode == 201) {
                              Navigator.pop(context); // close dialog
                              _loadData(); // refresh list
                            } else {
                              debugPrint("Failed to add $type: ${res.body}");
                              setStateDialog(() => isSubmitting = false);
                            }
                          } catch (e) {
                            debugPrint("Error adding $type: $e");
                            setStateDialog(() => isSubmitting = false);
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteItem(String type, String id) async {
    try {
      final res =
          await http.delete(Uri.parse('$baseUrl/${type.toLowerCase()}s/$id'));
      if (res.statusCode == 200) {
        _loadData();
      } else {
        debugPrint("Delete failed: ${res.body}");
      }
    } catch (e) {
      debugPrint("Error deleting $type: $e");
    }
  }

  Widget _buildRooms() {
    if (rooms.isEmpty) {
      return const Center(child: Text("No room allocations added yet."));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rooms.length,
      itemBuilder: (context, index) {
        final room = rooms[index];
        return Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.bed, color: Colors.blue),
            title: Text("${room["student"]}"),
            subtitle: Text("Room: ${room["room"]} | ${room["occupancy"]}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem("Room", room["_id"]),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMeals() {
    if (meals.isEmpty) {
      return const Center(child: Text("No meals added yet."));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];
        return Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.restaurant, color: Colors.green),
            title: Text("${meal["type"]} - ${meal["time"]}"),
            subtitle: Text("Menu: ${meal["menu"]}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem("Meal", meal["_id"]),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hostel Management"),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.white,
          tabs: const [
            Tab(text: "Room Allocation", icon: Icon(Icons.bed)),
            Tab(text: "Meal Management", icon: Icon(Icons.restaurant)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRooms(),
          _buildMeals(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          int index = _tabController.index;
          if (index == 0) {
            _openAddDialog("Room");
          } else {
            _openAddDialog("Meal");
          }
        },
      ),
    );
  }
}
