import 'package:flutter/material.dart';
import 'pomodoro_screen.dart';
import 'breathwork_screen.dart';

class ResetScreen extends StatelessWidget {
  const ResetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: const Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TabBar(
                tabs: [
                  Tab(text: 'Pomodoro'),
                  Tab(text: 'Breathwork'),
                ],
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PomodoroScreen(),
            BreathworkScreen(),
          ],
        ),
      ),
    );
  }
}
