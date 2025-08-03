import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database_helper.dart';

class BreathworkScreen extends StatefulWidget {
  const BreathworkScreen({super.key});

  @override
  _BreathworkScreenState createState() => _BreathworkScreenState();
}

class _BreathworkScreenState extends State<BreathworkScreen> with TickerProviderStateMixin {
  final dbHelper = DatabaseHelper();
  late AnimationController _controller;
  String _breathType = '4-7-8';
  String _instruction = 'Inhale';
  bool _isBreathing = false;
  Timer? _sessionTimer;
  int _sessionDuration = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  void _startBreathing() {
    _isBreathing = true;
    _sessionDuration = 0;
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _sessionDuration++;
    });
    _animateBreath();
  }

  void _animateBreath() {
    if (!_isBreathing) return;

    if (_breathType == '4-7-8') {
      _controller.duration = const Duration(seconds: 4);
      setState(() => _instruction = 'Inhale');
      _controller.forward(from: 0).whenComplete(() {
        if (!_isBreathing) return;
        setState(() => _instruction = 'Hold');
        Future.delayed(const Duration(seconds: 7), () {
          if (!_isBreathing) return;
          _controller.duration = const Duration(seconds: 8);
          setState(() => _instruction = 'Exhale');
          _controller.reverse(from: 1).whenComplete(() {
            _animateBreath();
          });
        });
      });
    } else if (_breathType == 'Box') {
      _controller.duration = const Duration(seconds: 4);
      setState(() => _instruction = 'Inhale');
      _controller.forward(from: 0).whenComplete(() {
        if (!_isBreathing) return;
        setState(() => _instruction = 'Hold');
        Future.delayed(const Duration(seconds: 4), () {
          if (!_isBreathing) return;
          setState(() => _instruction = 'Exhale');
          _controller.reverse(from: 1).whenComplete(() {
            if (!_isBreathing) return;
            setState(() => _instruction = 'Hold');
            Future.delayed(const Duration(seconds: 4), () {
              _animateBreath();
            });
          });
        });
      });
    }
  }

  void _stopBreathing() {
    _controller.stop();
    _sessionTimer?.cancel();
    dbHelper.insertBreathingLog({
      'date': DateFormat.yMMMd().format(DateTime.now()),
      'time': DateFormat.Hms().format(DateTime.now()),
      'duration': _sessionDuration,
    });
    setState(() {
      _isBreathing = false;
      _instruction = 'Inhale';
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _sessionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.lerp(
                  Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  Theme.of(context).colorScheme.primary,
                  _controller.value,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 32),
        Text(
          _instruction,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _isBreathing ? _stopBreathing : _startBreathing,
              child: Text(_isBreathing ? 'Stop' : 'Start'),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: () => setState(() => _breathType = '4-7-8'),
              child: const Text('4-7-8'),
            ),
            TextButton(
              onPressed: () => setState(() => _breathType = 'Box'),
              child: const Text('Box Breathing'),
            ),
          ],
        ),
      ],
    );
  }
}
