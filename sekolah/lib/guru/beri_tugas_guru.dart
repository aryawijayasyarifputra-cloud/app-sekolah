import 'package:flutter/material.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class BeriTugasGuruPage extends StatefulWidget {
  final int teacherId;
  const BeriTugasGuruPage({super.key, required this.teacherId});

  @override
  State<BeriTugasGuruPage> createState() => _BeriTugasGuruPageState();
}

class _BeriTugasGuruPageState extends State<BeriTugasGuruPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  DateTime? _deadline;

  bool _loading = true;
  List<Map<String, dynamic>> _schedules = [];
  List<Map<String, dynamic>> _classes = [];
  Map<int, Set<String>> _classSubjects = {};

  int? _selectedClassId;
  String? _selectedSubject;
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
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat jadwal: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickDeadline() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _deadline = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClassId == null || _selectedSubject == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pilih kelas dan mapel')));
      return;
    }
    if (_deadline == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pilih deadline')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService.instance.createTask(
        teacherId: widget.teacherId,
        classId: _selectedClassId!,
        subject: _selectedSubject!,
        title: _judulController.text.trim(),
        description: _deskripsiController.text.trim(),
        deadline: _deadline!.toIso8601String().substring(0, 10),
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tugas berhasil dibuat')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat tugas: ${e.toString()}')));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beri Tugas ke Siswa',
            style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _judulController,
                      decoration: const InputDecoration(
                          labelText: 'Judul Tugas',
                          border: OutlineInputBorder()),
                      validator: (v) => v == null || v.isEmpty
                          ? 'Judul tugas tidak boleh kosong'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _deskripsiController,
                      decoration: const InputDecoration(
                          labelText: 'Deskripsi Tugas',
                          border: OutlineInputBorder()),
                      maxLines: 5,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Deskripsi tidak boleh kosong'
                          : null,
                    ),
                    const SizedBox(height: 12),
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
                            onChanged: (v) {
                              setState(() {
                                _selectedClassId = v;
                                final subs = _classSubjects[_selectedClassId] ??
                                    <String>{};
                                _selectedSubject =
                                    subs.isNotEmpty ? subs.first : null;
                              });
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
                            onChanged: (v) =>
                                setState(() => _selectedSubject = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Deadline Tugas'),
                      subtitle: Text(_deadline != null
                          ? _deadline!.toIso8601String().substring(0, 10)
                          : 'Belum dipilih'),
                      trailing: IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: _pickDeadline),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _submit,
                        icon: const Icon(Icons.send),
                        label: _saving
                            ? const Text('Menyimpan...')
                            : const Text('Kirim Tugas'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.darkBlue,
                            padding: const EdgeInsets.symmetric(vertical: 14)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
