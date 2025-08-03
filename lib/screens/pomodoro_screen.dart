import 'dart:async';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:intl/intl.dart';
import '../database_helper.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  _PomodoroScreenState createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  final dbHelper = DatabaseHelper();
  int _timerDuration = 25 * 60;
  int _remainingTime = 25 * 60;
  Timer? _timer;
  bool _isTimerRunning = false;
  String _timerType = 'Focus';

  void _startTimer() {
    _isTimerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _timer?.cancel();
          _isTimerRunning = false;
          if (_timerType == 'Focus') {
            dbHelper.insertPomodoroSession({
              'date': DateFormat.yMMMd().format(DateTime.now()),
              'focus_time': _timerDuration,
            });
            _setTimer('Short Break');
          } else {
            _setTimer('Focus');
          }
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingTime = _timerDuration;
      _isTimerRunning = false;
    });
  }

  void _setTimer(String type) {
    _timer?.cancel();
    setState(() {
      _timerType = type;
      if (type == 'Focus') {
        _timerDuration = 25 * 60;
      } else if (type == 'Short Break') {
        _timerDuration = 5 * 60;
      } else if (type == 'Long Break') {
        _timerDuration = 15 * 60;
      }
      _remainingTime = _timerDuration;
      _isTimerRunning = false;
    });
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularPercentIndicator(
          radius: 120.0,
          lineWidth: 13.0,
          percent: _remainingTime / _timerDuration,
          center: Text(
            _formatTime(_remainingTime),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          progressColor: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _isTimerRunning ? _pauseTimer : _startTimer,
              child: Text(_isTimerRunning ? 'Pause' : 'Start'),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: _resetTimer,
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: () => _setTimer('Focus'),
              child: const Text('Focus'),
            ),
            TextButton(
              onPressed: () => _setTimer('Short Break'),
              child: const Text('Short Break'),
            ),
            TextButton(
              onPressed: () => _setTimer('Long Break'),
              child: const Text('Long Break'),
            ),
          ],
        ),
      ],
    );
  }
}
