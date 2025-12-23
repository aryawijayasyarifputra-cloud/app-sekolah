import 'package:flutter/material.dart';
import 'package:sekolah/theme.dart';
import 'package:sekolah/services/api_service.dart';
import 'package:sekolah/models/schedule.dart';

class JadwalSmkPage extends StatefulWidget {
  final int? teacherId;
  final int? classId;
  const JadwalSmkPage({super.key, this.teacherId, this.classId});

  @override
  State<JadwalSmkPage> createState() => _JadwalSmkPageState();
}

class _JadwalSmkPageState extends State<JadwalSmkPage> {
  bool _loading = true;
  List<Schedule> _schedules = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await ApiService.instance
          .fetchSchedules(teacherId: widget.teacherId, classId: widget.classId);
      // sort by day order then by startTime
      list.sort((a, b) {
        final da = _dayOrder(a.day);
        final db = _dayOrder(b.day);
        if (da != db) return da - db;
        return a.startTime.compareTo(b.startTime);
      });
      setState(() => _schedules = list);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat jadwal: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  int _dayOrder(String day) {
    switch (day.toLowerCase()) {
      case 'senin':
        return 1;
      case 'selasa':
        return 2;
      case 'rabu':
        return 3;
      case 'kamis':
        return 4;
      case 'jumat':
      case "juma't":
        return 5;
      case 'sabtu':
        return 6;
      case 'minggu':
        return 7;
      default:
        return 99;
    }
  }

  String _todayName() {
    final now = DateTime.now();
    switch (now.weekday) {
      case 1:
        return 'Senin';
      case 2:
        return 'Selasa';
      case 3:
        return 'Rabu';
      case 4:
        return 'Kamis';
      case 5:
        return 'Jumat';
      case 6:
        return 'Sabtu';
      case 7:
        return 'Minggu';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = _todayName();

    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.teacherId != null ? 'Jadwal Mengajar' : 'Jadwal Pelajaran',
            style: const TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.darkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
              icon: const Icon(
                Icons.refresh,
                color: Colors.white,
              ),
              onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _schedules.isEmpty
              ? const Center(child: Text('Tidak ada jadwal'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _schedules.length,
                  itemBuilder: (context, index) {
                    final s = _schedules[index];
                    final isToday = s.day == today;
                    final timeRange = '${s.startTime} - ${s.endTime}';
                    final subtitle =
                        '${s.day} • ${s.className ?? ''} • $timeRange';

                    return Card(
                      color: isToday
                          ? AppTheme.gold.withOpacity(0.12)
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.gold,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Icon(Icons.calendar_month,
                              color: AppTheme.darkBlue),
                        ),
                        title: Text(
                          s.subject,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          subtitle,
                          style: TextStyle(
                              color:
                                  isToday ? AppTheme.darkBlue : Colors.black87),
                        ),
                        trailing: isToday
                            ? Chip(
                                label: const Text('Hari Ini'),
                                backgroundColor: AppTheme.darkBlue,
                                labelStyle:
                                    const TextStyle(color: Colors.white),
                              )
                            : null,
                      ),
                    );
                  },
                ),
    );
  }
}
