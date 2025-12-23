import 'package:flutter/material.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class SiswaTugasPage extends StatefulWidget {
  final int studentId;
  const SiswaTugasPage({super.key, required this.studentId});

  @override
  State<SiswaTugasPage> createState() => _SiswaTugasPageState();
}

class _SiswaTugasPageState extends State<SiswaTugasPage> {
  bool _loading = true;
  int? _classId;
  List<Map<String, dynamic>> _tasks = [];
  Map<int, String> _teacherCache = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final s = await ApiService.instance.fetchStudent(widget.studentId);
      _classId = s.classId;
      if (_classId == null || _classId == 0)
        throw Exception('Kelas tidak ditemukan');
      final list = await ApiService.instance.fetchTasks(classId: _classId);
      // collect unique teacher ids to fetch names
      final teacherIds = <int>{};
      for (var t in list) {
        final tid = t['teacher_id'] is int
            ? t['teacher_id']
            : int.tryParse(t['teacher_id'].toString());
        if (tid != null) teacherIds.add(tid);
      }
      for (var tid in teacherIds) {
        try {
          final teacher = await ApiService.instance.fetchTeacher(tid);
          _teacherCache[tid] = teacher.fullName;
        } catch (_) {
          _teacherCache[tid] = 'Guru tidak diketahui';
        }
      }
      // enrich tasks with teacher_name
      final enriched = list.map((t) {
        final tid = t['teacher_id'] is int
            ? t['teacher_id']
            : int.tryParse(t['teacher_id'].toString());
        return {
          ...t,
          'teacher_name': tid != null ? _teacherCache[tid] ?? '-' : '-',
        };
      }).toList();
      setState(() => _tasks = enriched);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat tugas: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async => await _load();

  void _openDetail(Map<String, dynamic> task) {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => TaskDetailPage(task: task)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas Saya', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh)
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? const Center(child: Text('Belum ada tugas untuk kelas Anda'))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _tasks.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, idx) {
                    final t = _tasks[idx];
                    final deadline = t['deadline'] ?? '';
                    final subject = t['subject'] ?? '';
                    final title = t['title'] ?? '';
                    final teacher = t['teacher_name'] ?? '';
                    return ListTile(
                      title: Text(title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('$subject • $teacher'),
                      trailing: Text(deadline),
                      onTap: () => _openDetail(t),
                    );
                  },
                ),
    );
  }
}

class TaskDetailPage extends StatelessWidget {
  final Map<String, dynamic> task;
  const TaskDetailPage({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final title = task['title'] ?? '';
    final desc = task['description'] ?? '';
    final subject = task['subject'] ?? '';
    final deadline = task['deadline'] ?? '';
    final teacher = task['teacher_name'] ?? '';
    final created = task['created_at'] ?? '';
    final className = task['class_name'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppTheme.darkBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mapel: $subject',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Kelas: $className'),
            const SizedBox(height: 8),
            Text('Guru: $teacher'),
            const SizedBox(height: 8),
            Text('Deadline: $deadline',
                style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            const Text('Deskripsi:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(child: SingleChildScrollView(child: Text(desc))),
            const SizedBox(height: 12),
            Text('Dibuat: $created',
                style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
