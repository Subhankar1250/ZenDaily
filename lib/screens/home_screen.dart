import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final dbHelper = DatabaseHelper();
  int _tasksToday = 0;
  int _habitsCompletedToday = 0;
  String _moodToday = 'Not set';

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  void _loadOverview() async {
    final tasks = await dbHelper.queryAllTasks();
    final habits = await dbHelper.queryAllHabits();
    final today = DateFormat.yMMMd().format(DateTime.now());
    final journalEntry = await dbHelper.queryJournalEntryByDate(today);

    setState(() {
      _tasksToday = tasks.where((task) {
        if (task['due_date'] == null) return false;
        return DateFormat.yMMMd().format(DateTime.parse(task['due_date'])) == today;
      }).length;

      _habitsCompletedToday = habits.where((habit) => habit['last_done_date'] == today).length;

      if (journalEntry != null) {
        _moodToday = journalEntry['mood'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today\'s Overview'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome to ZenDaily!', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 32),
            _buildOverviewCard(
              icon: Icons.task_alt_outlined,
              title: 'Tasks due today',
              value: _tasksToday.toString(),
            ).animate().fade(duration: 500.ms).slideY(begin: 0.5),
            const SizedBox(height: 16),
            _buildOverviewCard(
              icon: Icons.repeat_on_outlined,
              title: 'Habits completed',
              value: _habitsCompletedToday.toString(),
            ).animate().fade(duration: 500.ms, delay: 200.ms).slideY(begin: 0.5),
            const SizedBox(height: 16),
            _buildOverviewCard(
              icon: Icons.emoji_emotions_outlined,
              title: 'Today\'s mood',
              value: _moodToday,
            ).animate().fade(duration: 500.ms, delay: 400.ms).slideY(begin: 0.5),
            const Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: _exportData,
                child: const Text('Export Data'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _exportData() async {
    final tasks = await dbHelper.queryAllTasks();
    final habits = await dbHelper.queryAllHabits();

    final data = {
      'tasks': tasks,
      'habits': habits,
    };

    final jsonString = jsonEncode(data);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/zendaily_export.json');
    await file.writeAsString(jsonString);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Data exported to ${file.path}')),
    );
  }

  Widget _buildOverviewCard({required IconData icon, required String title, required String value}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                Text(value, style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
