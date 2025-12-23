import 'package:flutter/material.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class InputNilaiGuruPage extends StatefulWidget {
  final int teacherId;
  const InputNilaiGuruPage({super.key, required this.teacherId});

  @override
  State<InputNilaiGuruPage> createState() => _InputNilaiGuruPageState();
}

class _InputNilaiGuruPageState extends State<InputNilaiGuruPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _schedules = [];
  List<Map<String, dynamic>> _classes = [];
  Map<int, Set<String>> _classSubjects = {};

  int? _selectedClassId;
  String? _selectedSubject;

  List<Map<String, dynamic>> _students =
      []; // {student_id, full_name, uts, uas}
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    setState(() => _loading = true);
    try {
      final sch =
          await ApiService.instance.fetchSchedules(teacherId: widget.teacherId);
      _schedules = sch
          .map((s) => {
                'id': s.id,
                'class_id': s.classId,
                'class_name': s.className ?? '',
                'subject': s.subject,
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
      setState(() => _loading = false);
    }
  }

  Future<void> _loadStudents() async {
    if (_selectedClassId == null || _selectedSubject == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ApiService.instance
          .fetchGrades(classId: _selectedClassId!, subject: _selectedSubject!);
      // rows: student_id, full_name, uts, uas
      _students = rows
          .map((r) => {
                'student_id': r['student_id'],
                'full_name': r['full_name'],
                'uts': r['uts']?.toString() ?? '',
                'uas': r['uas']?.toString() ?? '',
              })
          .toList();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat siswa/nilai: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _setUts(int idx, String v) => setState(() => _students[idx]['uts'] = v);
  void _setUas(int idx, String v) => setState(() => _students[idx]['uas'] = v);

  Future<void> _save() async {
    if (_selectedClassId == null || _selectedSubject == null) return;
    setState(() => _saving = true);
    try {
      final records = _students
          .map((s) => {
                'student_id': s['student_id'],
                'uts': s['uts']?.toString(),
                'uas': s['uas']?.toString(),
              })
          .toList();
      await ApiService.instance.saveGrades(
          classId: _selectedClassId!,
          teacherId: widget.teacherId,
          subject: _selectedSubject!,
          records: records);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Nilai tersimpan')));
      await _loadStudents(); // refresh
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan nilai: ${e.toString()}')));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Nilai (UTS & UAS)',
            style: TextStyle(color: Colors.white)),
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
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: Text(s['full_name'] ?? '')),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        width: 80,
                                        child: TextFormField(
                                          initialValue:
                                              s['uts']?.toString() ?? '',
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                              labelText: 'UTS'),
                                          onChanged: (v) => _setUts(index, v),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        width: 80,
                                        child: TextFormField(
                                          initialValue:
                                              s['uas']?.toString() ?? '',
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                              labelText: 'UAS'),
                                          onChanged: (v) => _setUas(index, v),
                                        ),
                                      ),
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
                          : const Text('Simpan Nilai'),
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
}
