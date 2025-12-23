import 'package:flutter/material.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/login_page.dart';

class GuruProfilePage extends StatefulWidget {
  final int teacherId;
  const GuruProfilePage({super.key, required this.teacherId});

  @override
  State<GuruProfilePage> createState() => _GuruProfilePageState();
}

class _GuruProfilePageState extends State<GuruProfilePage> {
  bool _loading = true;
  Map<String, dynamic>? _teacher;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final t = await ApiService.instance.fetchTeacher(widget.teacherId);
      setState(() {
        _teacher = {
          'id': t.id,
          'full_name': t.fullName,
          'nuptk': t.nuptk,
          'username': t.username,
          'wali_class': t.waliClassName ?? ''
        };
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat profil: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _logout() {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Profil', style: TextStyle(color: Colors.white)),
          centerTitle: true,
          backgroundColor: AppTheme.darkBlue,
          iconTheme: const IconThemeData(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _loading
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Profil',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text('Nama: ${_teacher?['full_name'] ?? ''}',
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 6),
                      Text('NUPTK: ${_teacher?['nuptk'] ?? ''}'),
                      const SizedBox(height: 6),
                      Text('Username: ${_teacher?['username'] ?? ''}'),
                      const SizedBox(height: 6),
                      Text('Wali Kelas: ${_teacher?['wali_class'] ?? '-'}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.darkBlue),
                        onPressed: _logout,
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
