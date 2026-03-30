import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'student_management_page.dart';
import 'academic_management_page.dart';
import 'teacher_management_page.dart';
import 'examinations_page.dart';
import 'finance_page.dart';
import 'communication_page.dart';
import 'library_page.dart';
import 'transport_page.dart';
import 'hostel_page.dart';

class AdminPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DashboardPage(
      role: "Admin",
      modules: [
        {"title": "Student Management", "icon": Icons.people, "page": StudentManagementPage()},
        {"title": "Academic Management", "icon": Icons.book, "page": AcademicManagementPage()},
        {"title": "Teacher/Staff Management", "icon": Icons.school, "page": TeacherManagementPage()},
        {"title": "Examinations", "icon": Icons.assignment, "page": ExaminationsPage()},
        {"title": "Finance & Accounts", "icon": Icons.account_balance, "page": FinancePage()},
        {"title": "Communication", "icon": Icons.message, "page": CommunicationPage()},
        {"title": "Library", "icon": Icons.library_books, "page": LibraryManagementPage()},
        {"title": "Transport", "icon": Icons.directions_bus, "page": TransportManagementPage()},
        {"title": "Hostel", "icon": Icons.hotel, "page": HostelManagementPage()},
      ],
    );
  }
}
