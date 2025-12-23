import 'package:flutter/material.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/services/api_service.dart';

class GuruNotificationsPage extends StatefulWidget {
  final int teacherId;
  const GuruNotificationsPage({super.key, required this.teacherId});

  @override
  State<GuruNotificationsPage> createState() => _GuruNotificationsPageState();
}

class _GuruNotificationsPageState extends State<GuruNotificationsPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _notes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final l = await ApiService.instance.fetchNotifications(target: 'guru');
      setState(() => _notes = l);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat notifikasi: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: _loading
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()))
                : _notes.isEmpty
                    ? const SizedBox(
                        height: 120,
                        child: Center(child: Text('Tidak ada notifikasi')))
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _notes.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, idx) {
                          final n = _notes[idx];
                          return ListTile(
                            title: Text(n['title'] ?? ''),
                            subtitle: Text(n['description'] ?? ''),
                            trailing: Text(n['created_at'] ?? ''),
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }
}
