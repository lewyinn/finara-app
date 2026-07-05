class AppCategory {
  final int? id;
  final String name;
  final String type; // 'income' or 'expense'
  final String icon;

  AppCategory({this.id, required this.name, required this.type, required this.icon});

  factory AppCategory.fromMap(Map<String, dynamic> map) {
    return AppCategory(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      icon: map['icon'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'icon': icon,
    };
  }

  @override
  bool operator ==(Object other) => other is AppCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
