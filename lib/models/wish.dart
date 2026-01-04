class Wish {
  final String id;
  final String title;
  final String? description;
  final DateTime? deadline;
  final int intensity;
  final DateTime createdAt;

  Wish({
    required this.id,
    required this.title,
    this.description,
    this.deadline,
    required this.intensity,
    required this.createdAt,
  }) : assert(
         intensity >= 1 && intensity <= 10,
         'Intensity must be between 1 and 10',
       );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'intensity': intensity,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Wish.fromMap(Map<String, dynamic> map) {
    return Wish(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'] as String)
          : null,
      intensity: map['intensity'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Wish copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? deadline,
    int? intensity,
    DateTime? createdAt,
  }) {
    return Wish(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      intensity: intensity ?? this.intensity,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
