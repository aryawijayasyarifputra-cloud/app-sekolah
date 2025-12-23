import 'package:flutter/material.dart';
import 'package:sekolah/models/student.dart';
import 'package:sekolah/models/school_class.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class ManageStudentsPage extends StatefulWidget {
  const ManageStudentsPage({super.key});

  @override
  State<ManageStudentsPage> createState() => _ManageStudentsPageState();
}

class _ManageStudentsPageState extends State<ManageStudentsPage> {
  late Future<List<Student>> _studentsFuture;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _studentsFuture = ApiService.instance.fetchStudents();
  }

  Future<void> _showForm({Student? s}) async {
    final nisnCtrl = TextEditingController(text: s?.nisn ?? '');
    final fullNameCtrl = TextEditingController(text: s?.fullName ?? '');
    final usernameCtrl = TextEditingController(text: s?.username ?? '');
    final passwordCtrl = TextEditingController();

    List<SchoolClass> classes = [];
    int? selectedClassId;
    try {
      classes = await ApiService.instance.fetchClasses();
      selectedClassId =
          s?.classId ?? (classes.isNotEmpty ? classes.first.id : null);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data kelas: ${e.toString()}')),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s == null ? 'Tambah Siswa' : 'Edit Siswa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: fullNameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap')),
              TextField(
                  controller: nisnCtrl,
                  decoration: const InputDecoration(labelText: 'NISN')),
              TextField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(labelText: 'Username')),
              TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Password (kosong = tidak diubah)')),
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
              if (fullNameCtrl.text.trim().isEmpty ||
                  nisnCtrl.text.trim().isEmpty ||
                  usernameCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua field wajib diisi')));
                return;
              }
              if (selectedClassId == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Pilih kelas terlebih dahulu. Tambah kelas jika belum ada.')));
                return;
              }

              final student = Student(
                fullName: fullNameCtrl.text.trim(),
                nisn: nisnCtrl.text.trim(),
                username: usernameCtrl.text.trim(),
                classId: selectedClassId,
                id: s?.id,
                className: classes
                    .firstWhere((c) => c.id == selectedClassId,
                        orElse: () => SchoolClass(id: null, name: ''))
                    .name,
              );

              try {
                if (s == null) {
                  await ApiService.instance.createStudent(student,
                      password: passwordCtrl.text.trim());
                } else {
                  await ApiService.instance.updateStudent(student,
                      password: passwordCtrl.text.trim().isEmpty
                          ? null
                          : passwordCtrl.text.trim());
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
        title: const Text('Hapus Siswa'),
        content: const Text('Apakah Anda yakin ingin menghapus siswa ini?'),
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
        await ApiService.instance.deleteStudent(id);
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
            const Text('Kelola Siswa', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Cari nama, NIS atau kelas'),
              onChanged: (v) =>
                  setState(() => _search = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Student>>(
                future: _studentsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(child: CircularProgressIndicator());
                  if (snapshot.hasError)
                    return Center(child: Text('Error: ${snapshot.error}'));
                  final students = snapshot.data ?? [];
                  final filtered = students.where((s) {
                    final q = _search;
                    return q.isEmpty ||
                        s.fullName.toLowerCase().contains(q) ||
                        s.nisn.toLowerCase().contains(q) ||
                        (s.className ?? '').toLowerCase().contains(q);
                  }).toList();
                  if (filtered.isEmpty)
                    return const Center(child: Text('Tidak ada data'));
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final s = filtered[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(s.fullName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${s.nisn} • ${s.className ?? ""}'),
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
          ],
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
