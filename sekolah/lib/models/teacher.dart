class Teacher {
  final int? id;
  final String nuptk;
  final String fullName;
  final String subject;
  final int? waliClassId;
  final String? waliClassName;
  final String? username;

  Teacher(
      {this.id,
      required this.nuptk,
      required this.fullName,
      required this.subject,
      this.waliClassId,
      this.waliClassName,
      this.username});

  Teacher copyWith(
      {int? id,
      String? nuptk,
      String? fullName,
      String? subject,
      int? waliClassId,
      String? waliClassName,
      String? username}) {
    return Teacher(
      id: id ?? this.id,
      nuptk: nuptk ?? this.nuptk,
      fullName: fullName ?? this.fullName,
      subject: subject ?? this.subject,
      waliClassId: waliClassId ?? this.waliClassId,
      waliClassName: waliClassName ?? this.waliClassName,
      username: username ?? this.username,
    );
  }
}
