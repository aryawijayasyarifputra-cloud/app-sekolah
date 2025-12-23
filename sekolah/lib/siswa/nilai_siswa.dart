import 'package:flutter/material.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/theme.dart';

class SiswaNilaiPage extends StatefulWidget {
  final int studentId;
  const SiswaNilaiPage({super.key, required this.studentId});

  @override
  State<SiswaNilaiPage> createState() => _SiswaNilaiPageState();
}

class _SiswaNilaiPageState extends State<SiswaNilaiPage>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  int? _classId;
  String? _className;
  List<String> _teacherNames = [];
  Map<String, String> _subjectTeacher = {};
  List<String> _subjects = [];
  List<Map<String, dynamic>> _rows = []; // {subject, uts, uas}

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final s = await ApiService.instance.fetchStudent(widget.studentId);
      _classId = s.classId;
      _className = s.className;
      if (_classId == null || _classId == 0) {
        throw Exception('Kelas siswa tidak ditemukan');
      }
      final sched = await ApiService.instance.fetchSchedules(classId: _classId);
      final subjects = <String>{};
      final teacherSet = <String>{};
      final subjTeacher = <String, String>{};
      for (var sc in sched) {
        subjects.add(sc.subject);
        if ((sc.teacherName ?? '').isNotEmpty) {
          teacherSet.add(sc.teacherName!);
          subjTeacher[sc.subject] = sc.teacherName!;
        }
        _className ??= sc.className;
      }
      _subjects = subjects.toList()..sort();
      _teacherNames = teacherSet.toList()..sort();
      _subjectTeacher = subjTeacher;

      final rows = <Map<String, dynamic>>[];
      for (var subj in _subjects) {
        final list = await ApiService.instance
            .fetchGrades(classId: _classId!, subject: subj);
        final mine = list.firstWhere(
            (m) => (m['student_id'] is int
                ? m['student_id'] == widget.studentId
                : int.tryParse(m['student_id'].toString()) == widget.studentId),
            orElse: () => {});
        rows.add({
          'subject': subj,
          'uts': mine.isNotEmpty ? _toInt(mine['uts']) : null,
          'uas': mine.isNotEmpty ? _toInt(mine['uas']) : null,
        });
      }

      setState(() {
        _rows = rows;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat nilai: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    await _load();
  }

  Widget _buildList(String type) {
    if (_rows.isEmpty) return const Center(child: Text('Tidak ada data'));
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _rows.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, idx) {
          final r = _rows[idx];
          final grade = type == 'UTS' ? r['uts'] : r['uas'];
          return ListTile(
            leading: Container(
              decoration: BoxDecoration(
                color: AppTheme.gold,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.school, color: AppTheme.darkBlue),
            ),
            title: Text(r['subject'] ?? ''),
            subtitle: Text(_subjectTeacher[r['subject']] ?? ''),
            trailing: Text(grade != null ? grade.toString() : '-'),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rekap Nilai Saya',
                style: TextStyle(color: Colors.white)),
            const SizedBox(height: 4),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppTheme.gold,
          tabs: const [Tab(text: 'UTS'), Tab(text: 'UAS')],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _refresh)
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList('UTS'),
                _buildList('UAS'),
              ],
            ),
    );
  }
}
