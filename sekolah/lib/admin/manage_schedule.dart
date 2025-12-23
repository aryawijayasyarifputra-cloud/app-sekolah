import 'package:flutter/material.dart';
import 'package:sekolah/models/schedule.dart';
import 'package:sekolah/models/teacher.dart';
import 'package:sekolah/models/school_class.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class ManageSchedulePage extends StatefulWidget {
  const ManageSchedulePage({super.key});

  @override
  State<ManageSchedulePage> createState() => _ManageSchedulePageState();
}

class _ManageSchedulePageState extends State<ManageSchedulePage> {
  late Future<List<Schedule>> _sFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _sFuture = ApiService.instance.fetchSchedules();
  }

  Future<void> _showForm({Schedule? s}) async {
    final dayCtrl = TextEditingController(text: s?.day ?? '');
    final startCtrl = TextEditingController(text: s?.startTime ?? '');
    final endCtrl = TextEditingController(text: s?.endTime ?? '');
    final subjCtrl = TextEditingController(text: s?.subject ?? '');

    // fetch classes and teachers for dropdowns
    List<SchoolClass> classes = [];
    List<Teacher> teachers = [];
    int? selectedClassId;
    int? selectedTeacherId;
    try {
      classes = await ApiService.instance.fetchClasses();
      teachers = await ApiService.instance.fetchTeachers();
      selectedClassId =
          s?.classId ?? (classes.isNotEmpty ? classes.first.id : null);
      selectedTeacherId =
          s?.teacherId ?? (teachers.isNotEmpty ? teachers.first.id : null);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data: ${e.toString()}')),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s == null ? 'Tambah Jadwal' : 'Edit Jadwal'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: dayCtrl,
                  decoration: const InputDecoration(labelText: 'Hari')),
              TextField(
                  controller: startCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Mulai (HH:MM)')),
              TextField(
                  controller: endCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Selesai (HH:MM)')),
              TextField(
                  controller: subjCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Mata Pelajaran')),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: selectedClassId,
                items: classes
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => selectedClassId = v,
                decoration: const InputDecoration(labelText: 'Kelas'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: selectedTeacherId,
                items: teachers
                    .map((t) =>
                        DropdownMenuItem(value: t.id, child: Text(t.fullName)))
                    .toList(),
                onChanged: (v) => selectedTeacherId = v,
                decoration: const InputDecoration(labelText: 'Guru'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              // Basic validation
              if (dayCtrl.text.trim().isEmpty ||
                  startCtrl.text.trim().isEmpty ||
                  endCtrl.text.trim().isEmpty ||
                  subjCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua field wajib diisi')));
                return;
              }
              if (selectedClassId == null || selectedTeacherId == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content:
                        Text('Kelas dan guru harus dipilih terlebih dahulu')));
                return;
              }

              final sch = Schedule(
                id: s?.id,
                day: dayCtrl.text.trim(),
                startTime: startCtrl.text.trim(),
                endTime: endCtrl.text.trim(),
                subject: subjCtrl.text.trim(),
                classId: selectedClassId,
                className: classes
                    .firstWhere((c) => c.id == selectedClassId,
                        orElse: () => SchoolClass(id: null, name: ''))
                    .name,
                teacherId: selectedTeacherId,
                teacherName: teachers
                    .firstWhere((t) => t.id == selectedTeacherId,
                        orElse: () => Teacher(
                            id: null, nuptk: '', fullName: '', subject: ''))
                    .fullName,
              );

              try {
                if (s == null) {
                  await ApiService.instance.createSchedule(sch);
                } else {
                  await ApiService.instance.updateSchedule(sch);
                }
                Navigator.pop(context, true);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan: ${e.toString()}')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result == true) setState(_load);
  }

  Future<void> _confirmDelete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: const Text('Apakah Anda yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );

    if (ok == true) {
      try {
        await ApiService.instance.deleteSchedule(id);
        setState(_load);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Kelola Jadwal', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: FutureBuilder<List<Schedule>>(
          future: _sFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return Center(child: Text('Error: ${snapshot.error}'));
            final items = snapshot.data ?? [];
            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final s = items[index];
                final day = s.day;
                final subject = s.subject;
                final className = s.className ?? '';
                final start = s.startTime;
                final end = s.endTime;
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text('$day • $subject',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$className • $start - $end'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            onPressed: () => _showForm(s: s),
                            icon: const Icon(Icons.edit),
                            color: AppTheme.darkBlue),
                        IconButton(
                            onPressed: () => _confirmDelete(s.id!),
                            icon: const Icon(Icons.delete),
                            color: Colors.redAccent),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.darkBlue,
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
