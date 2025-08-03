import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import '../ad_helper.dart';
import '../database_helper.dart';
import '../notification_helper.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  _HabitsScreenState createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _habits = [];
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _refreshHabitList();
    _bannerAd = AdHelper.createBannerAd()..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _refreshHabitList() async {
    final data = await dbHelper.queryAllHabits();
    setState(() {
      _habits = data;
    });
  }

  void _showHabitDialog({Map<String, dynamic>? habit}) {
    final nameController = TextEditingController(text: habit?['name']);
    String frequency = habit?['frequency'] ?? 'Daily';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(habit == null ? 'Add Habit' : 'Edit Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Habit Name'),
                autofocus: true,
              ),
              StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Column(
                    children: [
                      DropdownButton<String>(
                        value: frequency,
                        items: <String>['Daily', 'Weekly'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            frequency = newValue!;
                          });
                        },
                      ),
                      ListTile(
                        title: const Text('Set Reminder'),
                        trailing: const Icon(Icons.notifications_active),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            final now = DateTime.now();
                            final scheduledTime = DateTime(
                              now.year,
                              now.month,
                              now.day,
                              time.hour,
                              time.minute,
                            );
                            await NotificationHelper.scheduleNotification(
                              id: habit?['id'] ?? 0,
                              title: 'Time for your habit!',
                              body: nameController.text,
                              scheduledTime: scheduledTime,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Reminder set!'),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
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
                final name = nameController.text;
                if (name.isNotEmpty) {
                  if (habit == null) {
                    await dbHelper.insertHabit({
                      'name': name,
                      'frequency': frequency,
                      'streak': 0,
                    });
                  } else {
                    await dbHelper.updateHabit({
                      'id': habit['id'],
                      'name': name,
                      'frequency': frequency,
                      'streak': habit['streak'],
                      'last_done_date': habit['last_done_date'],
                    });
                  }
                  Navigator.of(context).pop();
                  _refreshHabitList();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _trackHabit(Map<String, dynamic> habit) async {
    DateTime now = DateTime.now();
    String today = DateFormat.yMMMd().format(now);
    String? lastDoneDate = habit['last_done_date'];
    int streak = habit['streak'];

    if (lastDoneDate != today) {
      DateTime lastDone = lastDoneDate != null ? DateFormat.yMMMd().parse(lastDoneDate) : DateTime.now().subtract(const Duration(days: 2));
      if (now.difference(lastDone).inDays == 1) {
        streak++;
      } else {
        streak = 1;
      }

      await dbHelper.updateHabit({
        'id': habit['id'],
        'name': habit['name'],
        'frequency': habit['frequency'],
        'streak': streak,
        'last_done_date': today,
      });
      _refreshHabitList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits'),
      ),
      body: Animate(
        effects: const [FadeEffect(), SlideEffect()],
        child: ListView.builder(
          itemCount: _habits.length,
          itemBuilder: (context, index) {
            final habit = _habits[index];
            bool isDoneToday = habit['last_done_date'] == DateFormat.yMMMd().format(DateTime.now());
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: Text(habit['name']),
                subtitle: Text('Streak: ${habit['streak']}'),
                trailing: IconButton(
                  icon: Icon(
                    isDoneToday ? Icons.check_box : Icons.check_box_outline_blank,
                    color: isDoneToday ? Colors.green : null,
                  ),
                  onPressed: () => _trackHabit(habit),
                ),
                onTap: () => _showHabitDialog(habit: habit),
              ),
            ).animate().fade(delay: (100 * index).ms);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showHabitDialog(),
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
