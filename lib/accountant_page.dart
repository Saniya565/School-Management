import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AccountantPage extends StatefulWidget {
  @override
  _AccountantPageState createState() => _AccountantPageState();
}

class _AccountantPageState extends State<AccountantPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final String baseUrl = "http://localhost:4000/api";

  List<Map<String, dynamic>> feeCollections = [];
  List<Map<String, dynamic>> onlinePayments = [];
  List<Map<String, dynamic>> reminders = [];
  Map<String, dynamic>? accounting;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    fetchData();
  }

  // ---------------- Fetch Data ----------------
  Future<void> fetchData() async {
    try {
      final feeRes = await http.get(Uri.parse('$baseUrl/fee-collection'));
      final onlineRes = await http.get(Uri.parse('$baseUrl/online-payments'));
      final reminderRes = await http.get(Uri.parse('$baseUrl/reminders'));
      final accountingRes = await http.get(Uri.parse('$baseUrl/accounting'));

      setState(() {
        feeCollections = List<Map<String, dynamic>>.from(json.decode(feeRes.body));
        onlinePayments = List<Map<String, dynamic>>.from(json.decode(onlineRes.body));
        reminders = List<Map<String, dynamic>>.from(json.decode(reminderRes.body));
        accounting = accountingRes.body.isNotEmpty ? json.decode(accountingRes.body) : null;
      });
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  // ---------------- Build UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Finance & Accounts"),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "Fee Collection", icon: Icon(Icons.payment)),
            Tab(text: "Online Payments", icon: Icon(Icons.credit_card)),
            Tab(text: "Reminders", icon: Icon(Icons.notifications)),
            Tab(text: "Accounting", icon: Icon(Icons.account_balance)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeeCollection(),
          _buildOnlinePayments(),
          _buildReminders(),
          _buildAccounting(),
        ],
      ),
    );
  }

  // ---------------- Tab Builders ----------------
  Widget _buildFeeCollection() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: feeCollections.map((item) {
        return ListTile(
          leading: Icon(Icons.person),
          title: Text("Student: ${item['studentName']}"),
          subtitle: Text("${item['status']} Fee: ₹${item['amount']}"),
          trailing: item['status'] == 'Paid'
              ? Icon(Icons.check_circle, color: Colors.green)
              : ElevatedButton(
                  child: Text("Collect"),
                  onPressed: () {},
                ),
        );
      }).toList(),
    );
  }

  Widget _buildOnlinePayments() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: onlinePayments.map((item) {
        return ListTile(
          leading: Icon(Icons.credit_card),
          title: Text("Student: ${item['studentName']}"),
          subtitle: Text("₹${item['amount']} - TxnID: ${item['transactionId']}"),
        );
      }).toList(),
    );
  }

  Widget _buildReminders() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: reminders.map((item) {
        return ListTile(
          leading: Icon(Icons.notifications_active, color: Colors.red),
          title: Text(item['type']),
          subtitle: Text(item['message']),
          trailing: ElevatedButton(
            child: Text(item['sent'] ? "Sent" : "Send"),
            onPressed: () {},
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAccounting() {
    if (accounting == null) return Center(child: Text("No accounting data"));
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: Icon(Icons.arrow_downward, color: Colors.green),
            title: Text("Total Income"),
            subtitle: Text("₹${accounting!['totalIncome']} collected this month"),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.arrow_upward, color: Colors.red),
            title: Text("Expenses"),
            subtitle: Text("₹${accounting!['expenses']} spent this month"),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.account_balance_wallet, color: Colors.blue),
            title: Text("Net Balance"),
            subtitle: Text("₹${accounting!['netBalance']}"),
          ),
        ),
      ],
    );
  }
}
