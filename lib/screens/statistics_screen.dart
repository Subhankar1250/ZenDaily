import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database_helper.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _habits = [];
  List<Map<String, dynamic>> _journalEntries = [];
  int _completedTasks = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  void _loadStatistics() async {
    final habits = await dbHelper.queryAllHabits();
    final journalEntries = await dbHelper.queryAllJournalEntries();
    final tasks = await dbHelper.queryAllTasks();

    setState(() {
      _habits = habits;
      _journalEntries = journalEntries;
      _completedTasks = tasks.where((task) => task['is_completed'] == 1).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Completed Tasks', style: Theme.of(context).textTheme.headlineSmall),
              Text(_completedTasks.toString(), style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 32),
              Text('Habit Streaks', style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    barGroups: _habits.map((habit) {
                      return BarChartGroupData(
                        x: habit['id'],
                        barRods: [
                          BarChartRodData(
                            toY: habit['streak'].toDouble(),
                            color: Theme.of(context).colorScheme.primary,
                            width: 16,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }).toList(),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final habit = _habits.firstWhere((h) => h['id'] == value.toInt());
                            return Text(habit['name'], style: const TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text('Mood Distribution', style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: _getMoodDistribution().entries.map((entry) {
                      return PieChartSectionData(
                        color: _getMoodColor(entry.key),
                        value: entry.value.toDouble(),
                        title: '${entry.key} (${entry.value})',
                        radius: 80,
                        titleStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, int> _getMoodDistribution() {
    final Map<String, int> moodCounts = {};
    for (final entry in _journalEntries) {
      final mood = entry['mood'];
      moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
    }
    return moodCounts;
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case '😊':
        return Colors.green;
      case '😍':
        return Colors.pink;
      case '😐':
        return Colors.grey;
      case '😢':
        return Colors.blue;
      case '😠':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
