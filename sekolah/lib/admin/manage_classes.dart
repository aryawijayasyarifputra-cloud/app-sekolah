import 'package:flutter/material.dart';
import 'package:sekolah/models/school_class.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class ManageClassesPage extends StatefulWidget {
  const ManageClassesPage({super.key});

  @override
  State<ManageClassesPage> createState() => _ManageClassesPageState();
}

class _ManageClassesPageState extends State<ManageClassesPage> {
  late Future<List<SchoolClass>> _future;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ApiService.instance.fetchClasses();
  }

  Future<void> _showForm({SchoolClass? c}) async {
    final nameCtrl = TextEditingController(text: c?.name ?? '');
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(c == null ? 'Tambah Kelas' : 'Edit Kelas'),
        content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Nama Kelas')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama kelas wajib diisi')));
                return;
              }

              final cls = SchoolClass(id: c?.id, name: name);
              try {
                if (c == null)
                  await ApiService.instance.createClass(cls);
                else
                  await ApiService.instance.updateClass(cls);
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
        title: const Text('Hapus Kelas'),
        content: const Text('Apakah Anda yakin ingin menghapus kelas ini?'),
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
        await ApiService.instance.deleteClass(id);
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
            const Text('Kelola Kelas', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'Cari nama kelas'),
              onChanged: (v) =>
                  setState(() => _search = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<SchoolClass>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(child: CircularProgressIndicator());
                  if (snapshot.hasError)
                    return Center(child: Text('Error: ${snapshot.error}'));
                  final items = snapshot.data ?? [];
                  final filtered = items
                      .where((c) =>
                          _search.isEmpty ||
                          c.name.toLowerCase().contains(_search))
                      .toList();
                  if (filtered.isEmpty)
                    return const Center(child: Text('Tidak ada data'));
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final c = filtered[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(c.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  onPressed: () => _showForm(c: c),
                                  icon: const Icon(Icons.edit),
                                  color: AppTheme.darkBlue),
                              IconButton(
                                  onPressed: () => _confirmDelete(c.id!),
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
          child: const Icon(Icons.add)),
    );
  }
}
