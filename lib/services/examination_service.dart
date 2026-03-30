import 'dart:convert';
import 'package:http/http.dart' as http;

class ExaminationService {
  static const String baseUrl = "http://localhost:4000/api/examinations";

  // ---------------- Exams ----------------
  static Future<List<dynamic>> getExams() async {
    final res = await http.get(Uri.parse("$baseUrl/exams"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  static Future<void> addExam(Map<String, dynamic> exam) async {
    await http.post(
      Uri.parse("$baseUrl/exams"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(exam),
    );
  }

  // ---------------- Grades ----------------
  static Future<List<dynamic>> getGrades() async {
    final res = await http.get(Uri.parse("$baseUrl/grades"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  static Future<void> addGrade(Map<String, dynamic> grade) async {
    await http.post(
      Uri.parse("$baseUrl/grades"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(grade),
    );
  }

  // ---------------- Report Cards ----------------
  static Future<List<dynamic>> getReportCards() async {
    final res = await http.get(Uri.parse("$baseUrl/report-cards"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  static Future<void> addReportCard(Map<String, dynamic> card) async {
    await http.post(
      Uri.parse("$baseUrl/report-cards"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(card),
    );
  }

  // ---------------- Transcripts ----------------
  static Future<List<dynamic>> getTranscripts() async {
    final res = await http.get(Uri.parse("$baseUrl/transcripts"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  static Future<void> addTranscript(Map<String, dynamic> transcript) async {
    await http.post(
      Uri.parse("$baseUrl/transcripts"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(transcript),
    );
  }
}
