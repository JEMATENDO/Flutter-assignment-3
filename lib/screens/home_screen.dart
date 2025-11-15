import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../models/task_item.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  HomeScreen({required this.isDark, required this.onThemeChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TaskItem> tasks = [];
  bool _isDark = false;

  @override
  void initState() {
    super.initState();
    print('HomeScreen initState called');
    _isDark = widget.isDark;
    _loadTheme();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      print('Loading tasks...');
      final list = await DatabaseHelper.instance.getAllTasks();
      print('Loaded ${list.length} tasks');
      setState(() => tasks = list);
    } catch (e) {
      print('Error loading tasks: $e');
    }
  }

  Future<void> _deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    await _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    print('HomeScreen build called');
    return Scaffold(
      appBar: AppBar(title: Text('My Tasks & Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Welcome to My Tasks & Notes', style: Theme.of(context).textTheme.titleLarge),
          ),
          SwitchListTile(
            title: Text('Dark Theme'),
            value: _isDark,
            onChanged: (val) async {
              setState(() => _isDark = val);
              widget.onThemeChanged(val);
            },
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text('No tasks yet'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final t = tasks[index];
                      return ListTile(
                        title: Text(t.title),
                        subtitle: Text('${t.description}\nPriority: ${_priorityText(t.priority)}'),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(t.id!),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final created = await Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskScreen()));
          if (created == true) {
            _loadTasks();
          }
        },
      ),
    );
  }

  String _priorityText(int p) {
    switch (p) {
      case 1:
        return 'High';
      case 2:
        return 'Medium';
      default:
        return 'Low';
    }
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete task?'),
        content: Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteTask(id);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
