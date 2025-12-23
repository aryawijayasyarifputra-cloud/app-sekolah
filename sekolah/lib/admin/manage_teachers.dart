import 'package:flutter/material.dart';
import 'package:sekolah/models/teacher.dart';
import 'package:sekolah/models/school_class.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class ManageTeachersPage extends StatefulWidget {
  const ManageTeachersPage({super.key});

  @override
  State<ManageTeachersPage> createState() => _ManageTeachersPageState();
}

class _ManageTeachersPageState extends State<ManageTeachersPage> {
  late Future<List<Teacher>> _teachersFuture;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _teachersFuture = ApiService.instance.fetchTeachers();
  }

  Future<void> _showForm({Teacher? t}) async {
    // ================= CONTROLLERS =================
    final nuptkCtrl = TextEditingController(text: t?.nuptk ?? '');
    final nameCtrl = TextEditingController(text: t?.fullName ?? '');
    final subjCtrl = TextEditingController(text: t?.subject ?? '');
    final usernameCtrl = TextEditingController(text: t?.username ?? '');
    final passwordCtrl = TextEditingController();

    List<SchoolClass> classes = [];
    int? selectedClassId = t?.waliClassId;
    try {
      classes = await ApiService.instance.fetchClasses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data kelas: ${e.toString()}')),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t == null ? 'Tambah Guru' : 'Edit Guru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nuptkCtrl,
                decoration: const InputDecoration(labelText: 'NUPTK'),
              ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              TextField(
                controller: subjCtrl,
                decoration: const InputDecoration(labelText: 'Mata Pelajaran'),
              ),
              TextField(
                controller: usernameCtrl,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password (kosong = tidak diubah)',
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int?>(
                value: selectedClassId,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('— Tidak Ada Wali Kelas —'),
                  ),
                  ...classes.map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  ),
                ],
                onChanged: (v) => selectedClassId = v,
                decoration:
                    const InputDecoration(labelText: 'Wali Kelas (opsional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Basic validation
              if (nameCtrl.text.trim().isEmpty ||
                  usernameCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Nama dan username wajib diisi')));
                return;
              }

              final teacher = Teacher(
                id: t?.id,
                nuptk: nuptkCtrl.text.trim(),
                fullName: nameCtrl.text.trim(),
                subject: subjCtrl.text.trim(),
                waliClassId: selectedClassId,
                waliClassName: classes
                    .firstWhere(
                      (c) => c.id == selectedClassId,
                      orElse: () => SchoolClass(id: null, name: ''),
                    )
                    .name,
                username: usernameCtrl.text.trim(),
              );

              try {
                if (t == null) {
                  // CREATE
                  await ApiService.instance.createTeacher(
                    teacher,
                    password: passwordCtrl.text.trim(),
                  );
                } else {
                  // UPDATE
                  await ApiService.instance.updateTeacher(
                    teacher,
                    password: passwordCtrl.text.trim().isEmpty
                        ? null
                        : passwordCtrl.text.trim(),
                  );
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

    if (result == true) {
      setState(_load);
    }
  }

  Future<void> _confirmDelete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Guru'),
        content: const Text('Apakah Anda yakin ingin menghapus guru ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (ok == true) {
      try {
        await ApiService.instance.deleteTeacher(id);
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
        title: const Text('Kelola Guru', style: TextStyle(color: Colors.white)),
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
                hintText: 'Cari nama, NUPTK atau mata pelajaran',
              ),
              onChanged: (v) =>
                  setState(() => _search = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Teacher>>(
                future: _teachersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final teachers = snapshot.data ?? [];
                  final filtered = teachers.where((t) {
                    final q = _search;
                    return q.isEmpty ||
                        t.fullName.toLowerCase().contains(q) ||
                        t.nuptk.toLowerCase().contains(q) ||
                        t.subject.toLowerCase().contains(q);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(child: Text('Tidak ada data'));
                  }

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final t = filtered[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            t.fullName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${t.nuptk} • ${t.subject}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _showForm(t: t),
                                icon: const Icon(Icons.edit),
                                color: AppTheme.darkBlue,
                              ),
                              IconButton(
                                onPressed: () => _confirmDelete(t.id!),
                                icon: const Icon(Icons.delete),
                                color: Colors.redAccent,
                              ),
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
