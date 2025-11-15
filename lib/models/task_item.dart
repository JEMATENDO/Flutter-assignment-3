class TaskItem {
  int? id;
  String title;
  int priority; // 1 = High, 2 = Medium, 3 = Low
  String description;
  bool isCompleted;

  TaskItem(
      {this.id,
      required this.title,
      required this.priority,
      required this.description,
      this.isCompleted = false});

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'title': title,
      'priority': priority,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as int?,
      title: json['title'] as String? ?? '',
      priority: json['priority'] as int? ?? 3,
      description: json['description'] as String? ?? '',
      isCompleted: (json['isCompleted'] as int? ?? 0) == 1,
    );
  }
}
