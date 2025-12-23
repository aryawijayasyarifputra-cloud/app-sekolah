import 'package:flutter/material.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/login_page.dart';

class SiswaProfilePage extends StatefulWidget {
  final int studentId;
  const SiswaProfilePage({super.key, required this.studentId});

  @override
  State<SiswaProfilePage> createState() => _SiswaProfilePageState();
}

class _SiswaProfilePageState extends State<SiswaProfilePage> {
  bool _loading = true;
  Map<String, dynamic>? _student;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final s = await ApiService.instance.fetchStudent(widget.studentId);
      setState(() {
        _student = {
          'id': s.id,
          'full_name': s.fullName,
          'nisn': s.nisn,
          'username': s.username,
          'class_name': s.className ?? '-',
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
          title:
              const Text('Profil Siswa', style: TextStyle(color: Colors.white)),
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
                      Text('Nama: ${_student?['full_name'] ?? ''}',
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 6),
                      Text('NISN: ${_student?['nisn'] ?? ''}'),
                      const SizedBox(height: 6),
                      Text('Username: ${_student?['username'] ?? ''}'),
                      const SizedBox(height: 6),
                      Text('Kelas: ${_student?['class_name'] ?? '-'}'),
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
