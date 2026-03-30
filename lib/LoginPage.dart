import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Import role pages
import 'admin_page.dart';
import 'teacher_page.dart';
import 'student_page.dart';
import 'parent_page.dart';
import 'accountant_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? selectedRole;
  bool _obscurePassword = true;
  bool _isLoading = false;

  /// ✅ Pick correct backend URL depending on platform
  String getBaseUrl() {
    if (kIsWeb) {
      return "http://localhost:4000"; // Flutter Web runs in browser
    } else {
      // For Android Emulator use 10.0.2.2
      // For iOS Simulator use localhost
      // For physical device use your PC's LAN IP
      return "http://10.0.2.2:4000";
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 🔹 First try login
      final loginResponse = await http.post(
        Uri.parse("${getBaseUrl()}/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userId": _userIdController.text.trim(),
          "password": _passwordController.text.trim(),
          "role": selectedRole
        }),
      );

      if (loginResponse.statusCode == 200) {
        // ✅ Login successful
        final data = jsonDecode(loginResponse.body);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data["token"]);
        await prefs.setString("role", data["role"]);
        _navigateToRolePage(data["role"]);
      } else if (loginResponse.statusCode == 404) {
        // ❌ User not found → Register them
        final registerResponse = await http.post(
          Uri.parse("${getBaseUrl()}/register"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "userId": _userIdController.text.trim(),
            "password": _passwordController.text.trim(),
            "role": selectedRole
          }),
        );

        if (registerResponse.statusCode == 201) {
          // ✅ Registered successfully → Try login again
          final retryLogin = await http.post(
            Uri.parse("${getBaseUrl()}/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "userId": _userIdController.text.trim(),
              "password": _passwordController.text.trim(),
              "role": selectedRole
            }),
          );

          if (retryLogin.statusCode == 200) {
            final data = jsonDecode(retryLogin.body);
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString("token", data["token"]);
            await prefs.setString("role", data["role"]);
            _navigateToRolePage(data["role"]);
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Registration failed")),
          );
        }
      } else {
        // Other errors (wrong password, etc.)
        final errorMsg =
            jsonDecode(loginResponse.body)["message"] ?? "Login failed";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  /// 🔹 Helper to navigate based on role
  void _navigateToRolePage(String role) {
    Widget nextPage;
    switch (role) {
      case "Admin":
        nextPage = AdminPage();
        break;
      case "Teacher":
        nextPage = TeacherPage();
        break;
      case "Student":
        nextPage = StudentPage();
        break;
      case "Parent":
        nextPage = ParentPage();
        break;
      case "Accountant":
        nextPage = AccountantPage();
        break;
      default:
        nextPage = StudentPage();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade100, Colors.purple.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: SizedBox(
              width: 580,
              child: Card(
                elevation: 12,
                shadowColor: Colors.black38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.blueGrey.shade300,
                          child: Icon(
                            Icons.lock,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Welcome Back",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueGrey.shade800,
                          ),
                        ),
                        SizedBox(height: 30),

                        // User ID
                        TextFormField(
                          controller: _userIdController,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            labelText: "User ID",
                            prefixIcon:
                                Icon(Icons.person, color: Colors.blueGrey),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter User ID";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15),

                        // Password
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            labelText: "Password",
                            prefixIcon:
                                Icon(Icons.lock, color: Colors.blueGrey),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.blueGrey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter Password";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15),

                        // Role Dropdown
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            labelText: "Select Role",
                            prefixIcon:
                                Icon(Icons.school, color: Colors.blueGrey),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                                value: "Admin", child: Text("Admin")),
                            DropdownMenuItem(
                                value: "Teacher", child: Text("Teacher")),
                            DropdownMenuItem(
                                value: "Student", child: Text("Student")),
                            DropdownMenuItem(
                                value: "Parent", child: Text("Parent")),
                            DropdownMenuItem(
                                value: "Accountant", child: Text("Accountant")),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedRole = value;
                            });
                          },
                          validator: (value) =>
                              value == null ? "Please select a role" : null,
                        ),
                        SizedBox(height: 25),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 6,
                              backgroundColor: Colors.blueGrey,
                            ),
                            child: _isLoading
                                ? CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    "Login",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
