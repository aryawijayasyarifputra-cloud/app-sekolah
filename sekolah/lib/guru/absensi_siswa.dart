import 'package:flutter/material.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class AbsensiSiswaPage extends StatefulWidget {
  final int teacherId;
  const AbsensiSiswaPage({super.key, required this.teacherId});

  @override
  State<AbsensiSiswaPage> createState() => _AbsensiSiswaPageState();
}

class _AbsensiSiswaPageState extends State<AbsensiSiswaPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _schedules = [];
  List<Map<String, dynamic>> _classes = [];
  Map<int, Set<String>> _classSubjects = {}; // classId -> subjects set

  int? _selectedClassId;
  String? _selectedSubject;
  String _date = DateTime.now().toIso8601String().substring(0, 10);

  List<Map<String, dynamic>> _students = []; // {student_id, full_name, status}
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    setState(() {
      _loading = true;
    });
    try {
      final sch =
          await ApiService.instance.fetchSchedules(teacherId: widget.teacherId);
      _schedules = sch
          .map((s) => {
                'id': s.id,
                'class_id': s.classId,
                'class_name': s.className ?? '',
                'subject': s.subject,
                'day': s.day,
              })
          .toList();

      final classesMap = <int, String>{};
      final classSubjects = <int, Set<String>>{};
      for (var s in _schedules) {
        final cid = s['class_id'] as int?;
        if (cid == null) continue;
        classesMap[cid] = s['class_name'] ?? '';
        classSubjects
            .putIfAbsent(cid, () => <String>{})
            .add(s['subject'] ?? '');
      }
      _classes = classesMap.entries
          .map((e) => {'id': e.key, 'name': e.value})
          .toList();
      _classSubjects = classSubjects;

      if (_classes.isNotEmpty) {
        _selectedClassId ??= _classes.first['id'] as int;
        final subs = _classSubjects[_selectedClassId] ?? <String>{};
        _selectedSubject ??= subs.isNotEmpty ? subs.first : null;
        await _loadStudents();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat jadwal: ${e.toString()}')));
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _loadStudents() async {
    if (_selectedClassId == null || _selectedSubject == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ApiService.instance.fetchAttendance(
          classId: _selectedClassId!, subject: _selectedSubject!, date: _date);
      // rows: student_id, full_name, status
      _students = rows
          .map((r) => {
                'student_id': r['student_id'],
                'full_name': r['full_name'],
                'status': (r['status'] ?? '').toString(),
              })
          .toList();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat siswa: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _setStatus(int idx, String status) {
    setState(() {
      _students[idx]['status'] = status;
    });
  }

  Future<void> _save() async {
    if (_selectedClassId == null || _selectedSubject == null) return;
    setState(() => _saving = true);
    try {
      final records = _students
          .map((s) => {
                'student_id': s['student_id'],
                'status':
                    (s['status'] ?? '').toString().isEmpty ? 'A' : s['status']
              })
          .toList();
      await ApiService.instance.saveAttendance(
          classId: _selectedClassId!,
          teacherId: widget.teacherId,
          subject: _selectedSubject!,
          date: _date,
          records: records);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Absensi tersimpan')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: ${e.toString()}')));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Absensi Siswa', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _selectedClassId,
                          decoration:
                              const InputDecoration(labelText: 'Pilih Kelas'),
                          items: _classes
                              .map((c) => DropdownMenuItem<int>(
                                  value: c['id'] as int,
                                  child: Text(c['name'] ?? '')))
                              .toList(),
                          onChanged: (v) async {
                            setState(() {
                              _selectedClassId = v;
                              // reset subject based on new class
                              final subs = _classSubjects[_selectedClassId] ??
                                  <String>{};
                              _selectedSubject =
                                  subs.isNotEmpty ? subs.first : null;
                            });
                            await _loadStudents();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedSubject,
                          decoration:
                              const InputDecoration(labelText: 'Pilih Mapel'),
                          items:
                              (_classSubjects[_selectedClassId] ?? <String>{})
                                  .map((s) => DropdownMenuItem<String>(
                                      value: s, child: Text(s)))
                                  .toList(),
                          onChanged: (v) async {
                            setState(() => _selectedSubject = v);
                            await _loadStudents();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _students.isEmpty
                        ? const Center(child: Text('Tidak ada siswa'))
                        : ListView.builder(
                            itemCount: _students.length,
                            itemBuilder: (context, index) {
                              final s = _students[index];
                              final status = (s['status'] ?? '').toString();
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  title: Text(s['full_name'] ?? ''),
                                  subtitle: Row(
                                    children: [
                                      _actionButton(
                                          'H',
                                          'Hadir',
                                          Colors.green,
                                          status == 'H',
                                          () => _setStatus(index, 'H')),
                                      const SizedBox(width: 8),
                                      _actionButton(
                                          'I',
                                          'Izin',
                                          Colors.orange,
                                          status == 'I',
                                          () => _setStatus(index, 'I')),
                                      const SizedBox(width: 8),
                                      _actionButton(
                                          'A',
                                          'Alpha',
                                          Colors.red,
                                          status == 'A',
                                          () => _setStatus(index, 'A')),
                                      const SizedBox(width: 8),
                                      _actionButton(
                                          'S',
                                          'Sakit',
                                          Colors.purple,
                                          status == 'S',
                                          () => _setStatus(index, 'S')),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.save),
                      label: _saving
                          ? const Text('Menyimpan...')
                          : const Text('Simpan Absensi'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.darkBlue,
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _actionButton(String key, String label, Color color, bool selected,
      VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
          backgroundColor: selected ? color : color.withOpacity(0.2),
          foregroundColor: selected ? Colors.white : color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
      child: Text(label),
    );
  }
}
