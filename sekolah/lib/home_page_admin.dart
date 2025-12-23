import 'package:flutter/material.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/widgets/shared_widgets.dart';

import 'package:sekolah/login_page.dart';
import 'admin/manage_students.dart';
import 'admin/manage_teachers.dart';
import 'admin/manage_classes.dart';
import 'admin/manage_schedule.dart';
import 'admin/admin_notifications.dart';
import 'admin/admin_profile.dart';

class HomePageAdmin extends StatefulWidget {
  const HomePageAdmin({super.key});

  @override
  State<HomePageAdmin> createState() => _HomePageAdminState();
}

class _HomePageAdminState extends State<HomePageAdmin> {
  int _currentIndex = 0;

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget page,
  }) {
    return InkWell(
      onTap: () => _navigateTo(context, page),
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

  Widget _buildHeaderCardAdmin() {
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
              child: const Icon(Icons.admin_panel_settings,
                  color: Colors.white, size: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Admin',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('username: admin',
                      style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginPage()));
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // index 0 -> dashboard
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeaderCardAdmin(),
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
                        icon: Icons.school,
                        title: 'Kelola Siswa',
                        subtitle: 'Tambah, edit, dan hapus data siswa',
                        page: const ManageStudentsPage(),
                      ),
                      _buildMenuCard(
                        context: context,
                        icon: Icons.group,
                        title: 'Kelola Guru',
                        subtitle: 'Tambah, edit, dan hapus data guru',
                        page: const ManageTeachersPage(),
                      ),
                      _buildMenuCard(
                        context: context,
                        icon: Icons.class_,
                        title: 'Kelola Kelas',
                        subtitle: 'Tambah, edit, dan hapus data kelas',
                        page: const ManageClassesPage(),
                      ),
                      _buildMenuCard(
                        context: context,
                        icon: Icons.schedule,
                        title: 'Kelola Jadwal',
                        subtitle: 'Atur jadwal pelajaran per kelas',
                        page: const ManageSchedulePage(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // index 1 -> notifications
      const AdminNotificationsPage(),

      // index 2 -> profile
      const AdminProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin',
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
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
