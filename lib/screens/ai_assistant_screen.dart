import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../ad_helper.dart';
import '../database_helper.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  _AiAssistantScreenState createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final dbHelper = DatabaseHelper();
  String _suggestion = 'Click the button to get a suggestion!';

  void _getSuggestion() async {
    final suggestion = await dbHelper.getRandomSuggestion();
    setState(() {
      _suggestion = suggestion['content'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _suggestion,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ).animate().fade(),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _getSuggestion,
              child: const Text('Get a new suggestion'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                AdHelper.showRewardedAd(() {
                  _getSuggestion();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('You earned a new suggestion!')),
                  );
                });
              },
              child: const Text('Unlock more suggestions'),
            ),
          ],
        ),
      ),
    );
  }
}
