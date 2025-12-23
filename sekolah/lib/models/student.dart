class Student {
  final int? id;
  final String fullName;
  final String nisn;
  final String username;
  final int? classId;
  final String? className;

  Student(
      {this.id,
      required this.fullName,
      required this.nisn,
      required this.username,
      this.classId,
      this.className});

  Student copyWith(
      {int? id,
      String? fullName,
      String? nisn,
      String? username,
      int? classId,
      String? className}) {
    return Student(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nisn: nisn ?? this.nisn,
      username: username ?? this.username,
      classId: classId ?? this.classId,
      className: className ?? this.className,
    );
  }
}
