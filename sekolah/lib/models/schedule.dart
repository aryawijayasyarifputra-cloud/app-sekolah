class Schedule {
  final int? id;
  final String day;
  final String startTime;
  final String endTime;
  final String subject;
  final int? classId;
  final String? className;
  final int? teacherId;
  final String? teacherName;

  Schedule(
      {this.id,
      required this.day,
      required this.startTime,
      required this.endTime,
      required this.subject,
      this.classId,
      this.className,
      this.teacherId,
      this.teacherName});

  Schedule copyWith(
      {int? id,
      String? day,
      String? startTime,
      String? endTime,
      String? subject,
      int? classId,
      String? className,
      int? teacherId,
      String? teacherName}) {
    return Schedule(
      id: id ?? this.id,
      day: day ?? this.day,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      subject: subject ?? this.subject,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
    );
  }
}
