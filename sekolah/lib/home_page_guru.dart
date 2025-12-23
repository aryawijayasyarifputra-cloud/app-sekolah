import 'package:flutter/material.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/widgets/shared_widgets.dart';
import 'package:sekolah/services/api_service.dart';
import 'guru/absensi_siswa.dart';
import 'guru/notifications_guru.dart';
import 'guru/profile_guru.dart';
import 'guru/input_nilai_guru.dart';
import 'jadwal_page.dart';
import 'guru/beri_tugas_guru.dart';
import 'login_page.dart';

class HomePageGuruSMK extends StatefulWidget {
  final int teacherId;
  const HomePageGuruSMK({super.key, required this.teacherId});

  @override
  State<HomePageGuruSMK> createState() => _HomePageGuruSMKState();
}

class _HomePageGuruSMKState extends State<HomePageGuruSMK> {
  int _currentIndex = 0;
  String _teacherName = 'Guru';
  String _teacherUsername = '';
  String _teacherNuptk = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final t = await ApiService.instance.fetchTeacher(widget.teacherId);
      setState(() {
        _teacherName = t.fullName;
        _teacherUsername = t.username ?? '';
        _teacherNuptk = t.nuptk;
      });
    } catch (e) {
      // ignore
    }
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget page,
  }) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      borderRadius: BorderRadius.circular(14),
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

  Widget _buildHomeContent() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildHeaderCardTeacher(),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                int cross = 2; // compact default for phones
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
                      icon: Icons.checklist_rtl,
                      title: 'Absensi Siswa',
                      subtitle: 'Absensi per kelas dan mapel',
                      page: AbsensiSiswaPage(teacherId: widget.teacherId),
                    ),
                    _buildMenuCard(
                      context: context,
                      icon: Icons.edit_note,
                      title: 'Input Nilai (UTS & UAS)',
                      subtitle: 'Masukkan nilai ujian siswa',
                      page: InputNilaiGuruPage(teacherId: widget.teacherId),
                    ),
                    _buildMenuCard(
                      context: context,
                      icon: Icons.assignment,
                      title: 'Input Tugas',
                      subtitle: 'Berikan tugas untuk kelas Anda',
                      page: BeriTugasGuruPage(teacherId: widget.teacherId),
                    ),
                    _buildMenuCard(
                      context: context,
                      icon: Icons.schedule,
                      title: 'Lihat Jadwal Mengajar',
                      subtitle: 'Lihat jadwal per hari',
                      page: JadwalSmkPage(teacherId: widget.teacherId),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, int value) {
    return Chip(
      backgroundColor: AppTheme.gold,
      label: Text('$label: $value',
          style:
              TextStyle(color: AppTheme.darkBlue, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildHeaderCardTeacher() {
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
                  Text(_teacherName,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                      'username: ${_teacherUsername.isNotEmpty ? _teacherUsername : '-'}',
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(
                      'NUPTK: ${_teacherNuptk.isNotEmpty ? _teacherNuptk : '-'}',
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  void _onTab(int idx) => setState(() => _currentIndex = idx);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      GuruNotificationsPage(teacherId: widget.teacherId),
      GuruProfilePage(teacherId: widget.teacherId),
    ];

    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              title: const Text("Dashboard Guru",
                  style: TextStyle(color: Colors.white)),
              centerTitle: true,
              backgroundColor: AppTheme.darkBlue,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Keluar',
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                ),
              ],
            )
          : null,
      body: pages[_currentIndex],
      bottomNavigationBar:
          BottomNavBar(currentIndex: _currentIndex, onTap: _onTab),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text(
          "Apakah Anda yakin ingin keluar dari aplikasi?",
        ),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Keluar"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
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
