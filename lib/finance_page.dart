import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class FinancePage extends StatefulWidget {
 
  final int initialTab; // 👈 new

  FinancePage({this.initialTab = 0}); // 👈 default to 0 if not provided

  @override
  _FinancePageState createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> with SingleTickerProviderStateMixin {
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
  _tabController.index = widget.initialTab; // 👈 set initial tab
  fetchData();
}


  Future<void> fetchData() async {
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
  }

  // ---------------- Add Functions ----------------
  Future<void> addFeeCollection() async {
    String student = '';
    String amount = '';
    String status = 'Pending';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Fee Collection"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: "Student Name"),
              onChanged: (val) => student = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: "Amount"),
              keyboardType: TextInputType.number,
              onChanged: (val) => amount = val,
            ),
            DropdownButton<String>(
              value: status,
              items: ['Paid', 'Pending'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => status = val ?? 'Pending'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (student.isNotEmpty && amount.isNotEmpty) {
                await http.post(
                  Uri.parse('$baseUrl/fee-collection'),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({"studentName": student, "amount": double.parse(amount), "status": status}),
                );
                Navigator.pop(context);
                fetchData();
              }
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> addOnlinePayment() async {
    String student = '';
    String amount = '';
    String transactionId = '';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Online Payment"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: "Student Name"),
              onChanged: (val) => student = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: "Amount"),
              keyboardType: TextInputType.number,
              onChanged: (val) => amount = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: "Transaction ID"),
              onChanged: (val) => transactionId = val,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (student.isNotEmpty && amount.isNotEmpty && transactionId.isNotEmpty) {
                await http.post(
                  Uri.parse('$baseUrl/online-payments'),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({"studentName": student, "amount": double.parse(amount), "transactionId": transactionId}),
                );
                Navigator.pop(context);
                fetchData();
              }
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> addReminder() async {
    String type = 'Fee Reminder';
    String message = '';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Reminder"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<String>(
              value: type,
              items: ['Fee Reminder', 'Email Alert'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => type = val ?? 'Fee Reminder'),
            ),
            TextField(
              decoration: InputDecoration(labelText: "Message"),
              onChanged: (val) => message = val,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (message.isNotEmpty) {
                await http.post(
                  Uri.parse('$baseUrl/reminders'),
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({"type": type, "message": message}),
                );
                Navigator.pop(context);
                fetchData();
              }
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> updateAccounting() async {
    String totalIncome = accounting?['totalIncome'].toString() ?? '0';
    String expenses = accounting?['expenses'].toString() ?? '0';
    String netBalance = accounting?['netBalance'].toString() ?? '0';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Update Accounting"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: "Total Income"),
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: totalIncome),
              onChanged: (val) => totalIncome = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: "Expenses"),
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: expenses),
              onChanged: (val) => expenses = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: "Net Balance"),
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: netBalance),
              onChanged: (val) => netBalance = val,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await http.put(
                Uri.parse('$baseUrl/accounting'),
                headers: {"Content-Type": "application/json"},
                body: json.encode({
                  "totalIncome": double.parse(totalIncome),
                  "expenses": double.parse(expenses),
                  "netBalance": double.parse(netBalance)
                }),
              );
              Navigator.pop(context);
              fetchData();
            },
            child: Text("Update"),
          ),
        ],
      ),
    );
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
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          switch (_tabController.index) {
            case 0:
              addFeeCollection();
              break;
            case 1:
              addOnlinePayment();
              break;
            case 2:
              addReminder();
              break;
            case 3:
              updateAccounting();
              break;
          }
        },
      ),
    );
  }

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
