import 'package:flutter/material.dart';
import '../models/task_item.dart';

class TaskTile extends StatelessWidget {
  final TaskItem task;
  final VoidCallback? onDelete;
  TaskTile({required this.task, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(task.title),
      subtitle: Text(task.description),
      trailing: IconButton(icon: Icon(Icons.delete), onPressed: onDelete),
    );
  }
}
