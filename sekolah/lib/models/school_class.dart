class SchoolClass {
  final int? id;
  final String name;

  SchoolClass({this.id, required this.name});

  SchoolClass copyWith({int? id, String? name}) {
    return SchoolClass(id: id ?? this.id, name: name ?? this.name);
  }
}
