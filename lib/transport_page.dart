import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TransportManagementPage extends StatefulWidget {
  @override
  _TransportManagementPageState createState() =>
      _TransportManagementPageState();
}

class _TransportManagementPageState extends State<TransportManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> routes = [];
  List<Map<String, dynamic>> vehicles = [];
  List<Map<String, dynamic>> drivers = [];

  final String baseUrl = "http://localhost:4000/api"; // change if needed

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAllData();
  }

  // Fetch data from backend
  Future<void> _fetchAllData() async {
    try {
      final routesRes = await http.get(Uri.parse("$baseUrl/routes"));
      final vehiclesRes = await http.get(Uri.parse("$baseUrl/vehicles"));
      final driversRes = await http.get(Uri.parse("$baseUrl/drivers"));

      setState(() {
        routes = List<Map<String, dynamic>>.from(json.decode(routesRes.body));
        vehicles = List<Map<String, dynamic>>.from(json.decode(vehiclesRes.body));
        drivers = List<Map<String, dynamic>>.from(json.decode(driversRes.body));
      });
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  void _openAddDialog(String type) {
    final field1 = TextEditingController();
    final field2 = TextEditingController();
    final field3 = TextEditingController();

    String label1 = "";
    String label2 = "";
    String label3 = "";

    if (type == "Route") {
      label1 = "Route Name";
      label2 = "Start Point";
      label3 = "End Point";
    } else if (type == "Vehicle") {
      label1 = "Vehicle Number";
      label2 = "Bus Type/Capacity";
      label3 = "Current Location (Optional)";
    } else if (type == "Driver") {
      label1 = "Driver Name";
      label2 = "License Number";
      label3 = "Contact Number";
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
            onPressed: () async {
              Map<String, String> data = {};
              String endpoint = "";

              if (type == "Route") {
                data = {"name": field1.text, "start": field2.text, "end": field3.text};
                endpoint = "$baseUrl/routes/add";
              } else if (type == "Vehicle") {
                data = {"number": field1.text, "type": field2.text, "location": field3.text};
                endpoint = "$baseUrl/vehicles/add";
              } else if (type == "Driver") {
                data = {"name": field1.text, "license": field2.text, "contact": field3.text};
                endpoint = "$baseUrl/drivers/add";
              }

              final res = await http.post(Uri.parse(endpoint),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode(data));

              if (res.statusCode == 201) {
                Navigator.pop(context);
                _fetchAllData(); // refresh data
              } else {
                print("Error adding $type: ${res.body}");
              }
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  void _deleteItem(List list, int index) {
    setState(() {
      list.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Transport Management"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.white,
          tabs: [
            Tab(text: "Routes", icon: Icon(Icons.alt_route)),
            Tab(text: "Vehicles", icon: Icon(Icons.directions_bus)),
            Tab(text: "Drivers", icon: Icon(Icons.person)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRoutes(),
          _buildVehicles(),
          _buildDrivers(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          int index = _tabController.index;
          if (index == 0) _openAddDialog("Route");
          else if (index == 1) _openAddDialog("Vehicle");
          else _openAddDialog("Driver");
        },
      ),
    );
  }

  Widget _buildRoutes() {
    if (routes.isEmpty) return Center(child: Text("No routes added yet."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: routes.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.alt_route, color: Colors.blue),
            title: Text(routes[index]["name"] ?? ""),
            subtitle: Text("From: ${routes[index]["start"]} → To: ${routes[index]["end"]}"),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem(routes, index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVehicles() {
    if (vehicles.isEmpty) return Center(child: Text("No vehicles added yet."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.directions_bus, color: Colors.green),
            title: Text("Bus No: ${vehicles[index]["number"]}"),
            subtitle: Text(
                "Type: ${vehicles[index]["type"]}\nLocation: ${vehicles[index]["location"]}"),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem(vehicles, index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrivers() {
    if (drivers.isEmpty) return Center(child: Text("No drivers added yet."));
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: drivers.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.person, color: Colors.orange),
            title: Text(drivers[index]["name"] ?? ""),
            subtitle: Text(
                "License: ${drivers[index]["license"]}\nContact: ${drivers[index]["contact"]}"),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteItem(drivers, index),
            ),
          ),
        );
      },
    );
  }
}
