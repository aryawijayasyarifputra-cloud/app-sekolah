import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sekolah/models/student.dart';
import 'package:sekolah/models/teacher.dart';
import 'package:sekolah/models/schedule.dart';
import 'package:sekolah/models/school_class.dart';

/// ApiService singleton with simple HTTP implementation for XAMPP PHP backend.
class ApiService {
  ApiService._privateConstructor();
  static final ApiService instance = ApiService._privateConstructor();

  // Configure this to your local IP where XAMPP serves the API
  static String baseUrl = 'http://192.168.18.14/sekolah_api';

  Uri _u(String path) => Uri.parse('$baseUrl/$path');

  // helper to parse int values from JSON (handles strings)
  int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  // Auth
  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await http.post(_u('auth.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    final body = res.body.isNotEmpty ? res.body : 'Unknown error';
    throw Exception('Login failed (${res.statusCode}): $body');
  }

  // Notifications
  Future<Map<String, dynamic>> sendNotification({
    required String title,
    required String description,
    required String target, // 'siswa' or 'guru'
  }) async {
    final res = await http.post(_u('notifications.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'description': description,
          'target': target,
        }));
    if (res.statusCode == 200)
      return jsonDecode(res.body) as Map<String, dynamic>;
    throw Exception(
        'Failed to send notification: ${res.statusCode} ${res.body}');
  }

  Future<List<Map<String, dynamic>>> fetchNotifications(
      {String? target}) async {
    final uri = target != null
        ? _u('notifications.php?target=${Uri.encodeComponent(target)}')
        : _u('notifications.php');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((m) => m as Map<String, dynamic>).toList();
    }
    throw Exception(
        'Failed to load notifications: ${res.statusCode} ${res.body}');
  }

  Future<Teacher> fetchTeacher(int id) async {
    final res = await http.get(_u('teachers.php?id=$id'));
    if (res.statusCode == 200) {
      final m = jsonDecode(res.body) as Map<String, dynamic>;
      return Teacher(
        id: _toInt(m['id']),
        nuptk: (m['nuptk'] ?? '').toString(),
        fullName: (m['full_name'] ?? '').toString(),
        subject: (m['subject'] ?? '').toString(),
        waliClassId: _toInt(m['wali_class_id']),
        waliClassName: (m['wali_class'] ?? '').toString(),
        username: (m['username'] ?? '').toString(),
      );
    }
    throw Exception('Failed to load teacher: ${res.statusCode} ${res.body}');
  }

  // Tasks
  Future<Map<String, dynamic>> createTask(
      {required int teacherId,
      required int classId,
      required String subject,
      required String title,
      required String description,
      required String deadline}) async {
    final body = {
      'teacher_id': teacherId,
      'class_id': classId,
      'subject': subject,
      'title': title,
      'description': description,
      'deadline': deadline,
    };
    final res = await http.post(_u('tasks.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200)
      return jsonDecode(res.body) as Map<String, dynamic>;
    throw Exception('Failed to create task: ${res.statusCode} ${res.body}');
  }

  Future<List<Map<String, dynamic>>> fetchTasks(
      {int? teacherId, int? classId}) async {
    String path = 'tasks.php';
    final params = <String>[];
    if (teacherId != null) params.add('teacher_id=$teacherId');
    if (classId != null) params.add('class_id=$classId');
    if (params.isNotEmpty) path += '?${params.join('&')}';
    final res = await http.get(_u(path));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((m) => m as Map<String, dynamic>).toList();
    }
    throw Exception('Failed to load tasks: ${res.statusCode} ${res.body}');
  }

  // Students
  // Use the parameterized version below: fetchStudents({int? classId})

  Future<Student> createStudent(Student s, {String? password}) async {
    final body = {
      'full_name': s.fullName,
      'nisn': s.nisn,
      'username': s.username,
      'password': password ?? '123456',
      'class_id': s.classId
    };
    final res = await http.post(_u('students.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) {
      final m = jsonDecode(res.body);
      return s.copyWith(id: _toInt(m['id']));
    }
    // show backend body for easier debugging
    throw Exception('Failed to create student: ${res.statusCode} ${res.body}');
  }

  Future<Student> fetchStudent(int id) async {
    final res = await http.get(_u('students.php?id=$id'));
    if (res.statusCode == 200) {
      final m = jsonDecode(res.body) as Map<String, dynamic>;
      return Student(
        id: _toInt(m['id']),
        fullName: (m['full_name'] ?? '').toString(),
        nisn: (m['nisn'] ?? '').toString(),
        username: (m['username'] ?? '').toString(),
        classId: _toInt(m['class_id']),
        className: (m['class_name'] ?? '').toString(),
      );
    }
    throw Exception('Failed to load student: ${res.statusCode} ${res.body}');
  }

  Future<Student> updateStudent(Student s, {String? password}) async {
    final body = {
      'id': s.id,
      'full_name': s.fullName,
      'nisn': s.nisn,
      'username': s.username,
      'class_id': s.classId,
    };
    if (password != null) body['password'] = password;
    final res = await http.put(_u('students.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) return s;
    throw Exception('Failed to update student');
  }

  Future<void> deleteStudent(int id) async {
    final res = await http.delete(_u('students.php?id=$id'));
    if (res.statusCode == 200) return;
    throw Exception('Failed to delete student');
  }

  // Teachers
  Future<List<Teacher>> fetchTeachers() async {
    final res = await http.get(_u('teachers.php'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list
          .map((m) => Teacher(
                id: _toInt(m['id']),
                nuptk: (m['nuptk'] ?? '').toString(),
                fullName: (m['full_name'] ?? '').toString(),
                subject: (m['subject'] ?? '').toString(),
                waliClassId: _toInt(m['wali_class_id']),
                waliClassName: (m['wali_class'] ?? '').toString(),
                username: (m['username'] ?? '').toString(),
              ))
          .toList();
    }
    throw Exception('Failed to load teachers');
  }

  Future<Teacher> createTeacher(Teacher t, {String? password}) async {
    final body = {
      'full_name': t.fullName,
      'nuptk': t.nuptk,
      'username': t.username,
      'password': password ?? '123456',
      'wali_class_id': t.waliClassId
    };
    final res = await http.post(_u('teachers.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) {
      final m = jsonDecode(res.body);
      return t.copyWith(id: _toInt(m['id']));
    }
    throw Exception('Failed to create teacher: ${res.statusCode} ${res.body}');
  }

  Future<Teacher> updateTeacher(Teacher t, {String? password}) async {
    final body = {
      'id': t.id,
      'full_name': t.fullName,
      'nuptk': t.nuptk,
      'username': t.username,
      'wali_class_id': t.waliClassId,
    };
    if (password != null) body['password'] = password;
    final res = await http.put(_u('teachers.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) return t;
    throw Exception('Failed to update teacher');
  }

  Future<void> deleteTeacher(int id) async {
    final res = await http.delete(_u('teachers.php?id=$id'));
    if (res.statusCode == 200) return;
    throw Exception('Failed to delete teacher');
  }

  // Classes
  Future<List<SchoolClass>> fetchClasses() async {
    final res = await http.get(_u('classes.php'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list
          .map((m) => SchoolClass(id: _toInt(m['id']), name: m['name']))
          .toList();
    }
    throw Exception('Failed to load classes');
  }

  Future<SchoolClass> createClass(SchoolClass c) async {
    final res = await http.post(_u('classes.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': c.name}));
    if (res.statusCode == 200) {
      final m = jsonDecode(res.body);
      return c.copyWith(id: _toInt(m['id']));
    }
    throw Exception('Failed to create class: ${res.statusCode} ${res.body}');
  }

  Future<SchoolClass> updateClass(SchoolClass c) async {
    final res = await http.put(_u('classes.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': c.id, 'name': c.name}));
    if (res.statusCode == 200) return c;
    throw Exception('Failed to update class');
  }

  Future<void> deleteClass(int id) async {
    final res = await http.delete(_u('classes.php?id=$id'));
    if (res.statusCode == 200) return;
    throw Exception('Failed to delete class');
  }

  // Schedules
  Future<List<Schedule>> fetchSchedules({int? teacherId, int? classId}) async {
    String path = 'schedules.php';
    final params = <String>[];
    if (teacherId != null) params.add('teacher_id=$teacherId');
    if (classId != null) params.add('class_id=$classId');
    if (params.isNotEmpty) path += '?${params.join('&')}';
    final res = await http.get(_u(path));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list
          .map((m) => Schedule(
                id: _toInt(m['id']),
                day: (m['day'] ?? '').toString(),
                startTime: (m['start_time'] ?? '').toString(),
                endTime: (m['end_time'] ?? '').toString(),
                subject: (m['subject'] ?? '').toString(),
                classId: _toInt(m['class_id']),
                className: (m['class_name'] ?? '').toString(),
                teacherId: _toInt(m['teacher_id']),
                teacherName: (m['teacher_name'] ?? '').toString(),
              ))
          .toList();
    }
    throw Exception('Failed to load schedules');
  }

  // Students by class
  Future<List<Student>> fetchStudents({int? classId}) async {
    final uri = classId != null
        ? _u('students.php?class_id=$classId')
        : _u('students.php');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list
          .map((m) => Student(
                id: _toInt(m['id']),
                fullName: m['full_name'],
                nisn: m['nisn'],
                username: m['username'],
                classId: _toInt(m['class_id']),
                className: m['class_name'],
              ))
          .toList();
    }
    throw Exception('Failed to load students');
  }

  // Attendance
  Future<List<Map<String, dynamic>>> fetchAttendance(
      {required int classId, required String subject, String? date}) async {
    final d = date ?? DateTime.now().toIso8601String().substring(0, 10);
    final res = await http.get(_u(
        'attendance.php?class_id=$classId&subject=${Uri.encodeComponent(subject)}&date=$d'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((m) => m as Map<String, dynamic>).toList();
    }
    throw Exception('Failed to load attendance: ${res.statusCode} ${res.body}');
  }

  Future<void> saveAttendance(
      {required int classId,
      required int teacherId,
      required String subject,
      required String date,
      required List<Map<String, dynamic>> records}) async {
    final body = {
      'class_id': classId,
      'teacher_id': teacherId,
      'subject': subject,
      'date': date,
      'records': records,
    };
    final res = await http.post(_u('attendance.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) return;
    throw Exception('Failed to save attendance: ${res.statusCode} ${res.body}');
  }

  // Grades
  Future<List<Map<String, dynamic>>> fetchGrades(
      {required int classId, required String subject}) async {
    final res = await http.get(_u(
        'grades.php?class_id=$classId&subject=${Uri.encodeComponent(subject)}'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((m) => m as Map<String, dynamic>).toList();
    }
    throw Exception('Failed to load grades: ${res.statusCode} ${res.body}');
  }

  Future<void> saveGrades(
      {required int classId,
      required int teacherId,
      required String subject,
      required List<Map<String, dynamic>> records}) async {
    final body = {
      'class_id': classId,
      'teacher_id': teacherId,
      'subject': subject,
      'records': records
    };
    final res = await http.post(_u('grades.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) return;
    throw Exception('Failed to save grades: ${res.statusCode} ${res.body}');
  }

  Future<Schedule> createSchedule(Schedule s) async {
    final body = {
      'subject': s.subject,
      'class_id': s.classId,
      'teacher_id': s.teacherId,
      'day': s.day,
      'start_time': s.startTime,
      'end_time': s.endTime,
    };
    final res = await http.post(_u('schedules.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) {
      final m = jsonDecode(res.body);
      return s.copyWith(id: m['id']);
    }
    throw Exception('Failed to create schedule');
  }

  Future<Schedule> updateSchedule(Schedule s) async {
    final body = {
      'id': s.id,
      'subject': s.subject,
      'class_id': s.classId,
      'teacher_id': s.teacherId,
      'day': s.day,
      'start_time': s.startTime,
      'end_time': s.endTime,
    };
    final res = await http.put(_u('schedules.php'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
    if (res.statusCode == 200) return s;
    throw Exception('Failed to update schedule');
  }

  Future<void> deleteSchedule(int id) async {
    final res = await http.delete(_u('schedules.php?id=$id'));
    if (res.statusCode == 200) return;
    throw Exception('Failed to delete schedule');
  }
}
