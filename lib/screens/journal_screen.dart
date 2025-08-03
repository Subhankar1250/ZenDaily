import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import '../ad_helper.dart';
import '../database_helper.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  _JournalScreenState createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final dbHelper = DatabaseHelper();
  final _noteController = TextEditingController();
  String _selectedMood = '😊';
  Map<String, dynamic>? _todayEntry;
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _loadJournalEntry();
    _bannerAd = AdHelper.createBannerAd()..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadJournalEntry() async {
    String today = DateFormat.yMMMd().format(DateTime.now());
    final entry = await dbHelper.queryJournalEntryByDate(today);
    if (entry != null) {
      setState(() {
        _todayEntry = entry;
        _selectedMood = entry['mood'];
        _noteController.text = entry['note'];
      });
    }
  }

  void _saveJournalEntry() async {
    String today = DateFormat.yMMMd().format(DateTime.now());
    final note = _noteController.text;

    if (_todayEntry == null) {
      await dbHelper.insertJournalEntry({
        'date': today,
        'mood': _selectedMood,
        'note': note,
      });
    } else {
      await dbHelper.updateJournalEntry({
        'id': _todayEntry!['id'],
        'date': today,
        'mood': _selectedMood,
        'note': note,
      });
    }
    _loadJournalEntry();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Journal entry saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How are you feeling today?', style: Theme.of(context).textTheme.headlineSmall).animate().fade().slideX(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['😊', '😢', '😐', '😠', '😍'].map((mood) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedMood = mood;
                      });
                    },
                    child: Text(
                      mood,
                      style: TextStyle(
                        fontSize: 40,
                        color: _selectedMood == mood ? Theme.of(context).colorScheme.primary : Colors.grey,
                      ),
                    ),
                  ).animate(target: _selectedMood == mood ? 1 : 0).scale(duration: 300.ms);
                }).toList(),
              ),
              const SizedBox(height: 32),
              Text('What are you grateful for today?', style: Theme.of(context).textTheme.headlineSmall).animate().fade().slideX(delay: 200.ms),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Write your gratitude note here...',
                  border: OutlineInputBorder(),
                ),
              ).animate().fade(delay: 400.ms),
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: _saveJournalEntry,
                  child: const Text('Save Entry'),
                ),
              ),
            ],
          ),
        ),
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
