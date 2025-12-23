import 'package:flutter/material.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/widgets/shared_widgets.dart';
import 'package:sekolah/siswa/nilai_siswa.dart';

import 'package:sekolah/jadwal_page.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/siswa/notifications_siswa.dart';
import 'package:sekolah/siswa/profile_siswa.dart';
import 'package:sekolah/siswa/tugas_siswa.dart';
import 'package:sekolah/login_page.dart';

class HomePageMurid extends StatefulWidget {
  final int studentId;
  const HomePageMurid({super.key, required this.studentId});

  @override
  State<HomePageMurid> createState() => _HomePageMuridState();
}

class _HomePageMuridState extends State<HomePageMurid> {
  bool _loading = true;
  Map<String, dynamic>? _student;
  int _currentIndex = 0;
  int _taskCount = 0;
  int _notifCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final s = await ApiService.instance.fetchStudent(widget.studentId);
      final classId = s.classId;
      int taskCount = 0;
      int notifCount = 0;
      if (classId != null && classId != 0) {
        final tasks = await ApiService.instance.fetchTasks(classId: classId);
        taskCount = tasks.length;
      }
      final notes =
          await ApiService.instance.fetchNotifications(target: 'siswa');
      notifCount = notes.length;
      setState(() => _student = {
            'full_name': s.fullName,
            'class_name': s.className ?? '',
            'class_id': s.classId,
            'username': s.username,
            'nisn': s.nisn,
          });
      setState(() {
        _taskCount = taskCount;
        _notifCount = notifCount;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat profil: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeWidget = Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildHeaderCardStudent(),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                int cross = 2; // compact for phones
                if (constraints.maxWidth >= 1000)
                  cross = 4;
                else if (constraints.maxWidth >= 600) cross = 3;
                return GridView.count(
                  crossAxisCount: cross,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.05,
                  children: [
                    _buildMenuCard(
                      context: context,
                      icon: Icons.calendar_today,
                      title: 'Lihat Jadwal Pelajaran',
                      subtitle: 'Jadwal sesuai kelas Anda',
                      page: JadwalSmkPage(classId: _student?['class_id']),
                    ),
                    _buildMenuCard(
                      context: context,
                      icon: Icons.bar_chart,
                      title: 'Lihat Nilai',
                      subtitle: 'Nilai UTS & UAS Anda',
                      page: SiswaNilaiPage(studentId: widget.studentId),
                    ),
                    _buildMenuCard(
                      context: context,
                      icon: Icons.assignment,
                      title: 'Lihat Tugas',
                      subtitle: 'Tugas yang diberikan untuk kelas Anda',
                      page: SiswaTugasPage(studentId: widget.studentId),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );

    final pages = [
      _loading ? const Center(child: CircularProgressIndicator()) : homeWidget,
      SiswaNotificationsPage(studentId: widget.studentId),
      SiswaProfilePage(studentId: widget.studentId),
    ];

    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              title: const Text("Dashboard Murid SMK",
                  style: TextStyle(color: Colors.white)),
              centerTitle: true,
              backgroundColor: AppTheme.darkBlue,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  tooltip: 'Keluar',
                  onPressed: () => _showLogoutDialog(context),
                ),
              ],
            )
          : null,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i)),
    );
  }

  Widget _buildHeaderCardStudent() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.person, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_student?['full_name'] ?? '-',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('username: ${_student?['username'] ?? '-'}',
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text('NISN: ${_student?['nisn'] ?? '-'}',
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox.shrink()
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
      {required BuildContext context,
      required IconData icon,
      required String title,
      String? subtitle,
      required Widget page}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(icon, size: 36, color: AppTheme.darkBlue),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah Anda yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.pop(context)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar'),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginPage()));
            },
          ),
        ],
      ),
    );
  }
}
