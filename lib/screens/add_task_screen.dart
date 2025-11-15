import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../db/database_helper.dart';

class AddTaskScreen extends StatefulWidget {
  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  int _priority = 3;
  String _description = '';
  bool _isCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Task')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                onSaved: (v) => _title = v!.trim(),
              ),
              DropdownButtonFormField<int>(
                value: _priority,
                items: [
                  DropdownMenuItem(value: 1, child: Text('High')),
                  DropdownMenuItem(value: 2, child: Text('Medium')),
                  DropdownMenuItem(value: 3, child: Text('Low')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? 3),
                decoration: InputDecoration(labelText: 'Priority'),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Description'),
                maxLines: 3,
                onSaved: (v) => _description = v?.trim() ?? '',
              ),
              CheckboxListTile(
                title: Text('Completed'),
                value: _isCompleted,
                onChanged: (v) => setState(() => _isCompleted = v ?? false),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                child: Text('Submit'),
                onPressed: _submit,
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final task = TaskItem(title: _title, priority: _priority, description: _description, isCompleted: _isCompleted);
    await DatabaseHelper.instance.insertTask(task);
    Navigator.pop(context, true);
  }
}
