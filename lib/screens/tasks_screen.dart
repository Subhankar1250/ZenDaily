import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import '../ad_helper.dart';
import '../database_helper.dart';
import '../notification_helper.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  _TasksScreenState createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _tasks = [];
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _refreshTaskList();
    _bannerAd = AdHelper.createBannerAd()..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _refreshTaskList() async {
    final data = await dbHelper.queryAllTasks();
    setState(() {
      _tasks = data;
    });
  }

  void _showTaskDialog({Map<String, dynamic>? task}) {
    final titleController = TextEditingController(text: task?['title']);
    final descriptionController = TextEditingController(text: task?['description']);
    DateTime? selectedDate = task?['due_date'] != null ? DateTime.parse(task!['due_date']) : null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(task == null ? 'Add Task' : 'Edit Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                autofocus: true,
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Column(
                    children: [
                      ListTile(
                        title: Text(selectedDate == null
                            ? 'No due date'
                            : DateFormat.yMMMd().format(selectedDate!)),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2101),
                          );
                          if (pickedDate != null) {
                            setState(() {
                              selectedDate = pickedDate;
                            });
                          }
                        },
                      ),
                      ListTile(
                        title: const Text('Set Reminder'),
                        trailing: const Icon(Icons.notifications_active),
                        onTap: () async {
                          if (selectedDate != null) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (time != null) {
                              final scheduledTime = DateTime(
                                selectedDate!.year,
                                selectedDate!.month,
                                selectedDate!.day,
                                time.hour,
                                time.minute,
                              );
                              await NotificationHelper.scheduleNotification(
                                id: task?['id'] ?? 0,
                                title: titleController.text,
                                body: descriptionController.text,
                                scheduledTime: scheduledTime,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Reminder set!'),
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select a due date first.'),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              )
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                final title = titleController.text;
                if (title.isNotEmpty) {
                  if (task == null) {
                    await dbHelper.insertTask({
                      'title': title,
                      'description': descriptionController.text,
                      'due_date': selectedDate?.toIso8601String(),
                      'is_completed': 0,
                    });
                  } else {
                    await dbHelper.updateTask({
                      'id': task['id'],
                      'title': title,
                      'description': descriptionController.text,
                      'due_date': selectedDate?.toIso8601String(),
                      'is_completed': task['is_completed'],
                    });
                  }
                  Navigator.of(context).pop();
                  _refreshTaskList();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
      ),
      body: Animate(
        effects: const [FadeEffect(), SlideEffect()],
        child: ListView.builder(
          itemCount: _tasks.length,
          itemBuilder: (context, index) {
            final task = _tasks[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: Text(
                  task['title'],
                  style: TextStyle(
                    decoration: task['is_completed'] == 1 ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: task['description'] != null && task['description'].isNotEmpty
                    ? Text(task['description'])
                    : null,
                leading: Checkbox(
                  value: task['is_completed'] == 1,
                  onChanged: (bool? value) {
                    dbHelper.updateTask({
                      'id': task['id'],
                      'title': task['title'],
                      'description': task['description'],
                      'due_date': task['due_date'],
                      'is_completed': value! ? 1 : 0,
                    });
                    _refreshTaskList();
                  },
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    dbHelper.deleteTask(task['id']);
                    _refreshTaskList();
                  },
                ),
                onTap: () => _showTaskDialog(task: task),
              ),
            ).animate().fade(delay: (100 * index).ms);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: _bannerAd != null
          ? SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : null,
    );
  }
}
