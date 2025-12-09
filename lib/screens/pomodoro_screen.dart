import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pomodoro_provider.dart';
import '../providers/log_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/study_log.dart';


class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  bool _previouslyRunning = false;
  bool _isMounted = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pom = context.read<PomodoroProvider>();
    pom.addListener(_pomListener);
  }

  @override
  void dispose() {
    _isMounted = false;
    context.read<PomodoroProvider>().removeListener(_pomListener);
    super.dispose();
  }

  void _pomListener() {
    final pom = context.read<PomodoroProvider>();
    if (!pom.running && _previouslyRunning) {
      if (pom.isBreak) {
        final minutes = (pom.actualStudySeconds / 60).round();
        if (minutes > 0) {
          final logProvider = context.read<LogProvider>();
          if (logProvider.hasCompletedPomodoro) {
            final log = StudyLog(
              id: const Uuid().v4(),
              note: 'Completed Pomodoro session',
              createdAt: DateTime.now(),
              minutes: minutes,
            );
            logProvider.addLog(log);
          }
          pom.actualStudySeconds = 0;
          if (_isMounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logged $minutes minutes of study time!')));
            logProvider.setHasCompletedPomodoro();
            logProvider.checkForNewlyUnlockedBadge(context);
          }
        }
      } else {
        final minutes = (pom.actualStudySeconds / 60).round();
        if (minutes > 0) {
          final log = StudyLog(
            id: const Uuid().v4(),
            note: 'Paused study session',
            createdAt: DateTime.now(),
            minutes: minutes,
          );
          final logProvider = context.read<LogProvider>();
          logProvider.addLog(log);
          pom.actualStudySeconds = 0;
          if (_isMounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logged $minutes minutes of study time!')));
            logProvider.setHasCompletedPomodoro();
            logProvider.checkForNewlyUnlockedBadge(context);
            if (logProvider.logs.length == 1) {
              logProvider.checkForNewlyUnlockedBadge(context);
            }
          }
        }
      }
    }
    _previouslyRunning = pom.running;
  }

  @override
  Widget build(BuildContext context) {
    final pom = context.watch<PomodoroProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalSeconds = (pom.isBreak ? pom.breakMinutes : pom.studyMinutes) * 60;
    final progress = totalSeconds > 0 ? (totalSeconds - pom.secondsLeft) / totalSeconds : 0.0;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.red.shade50, Colors.white];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                children: [
                const SizedBox(height: 24),
                // Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: pom.isBreak
                        ? (isDark ? Colors.green.shade800 : Colors.green.shade100)
                        : (isDark ? Colors.red.shade800 : Colors.red.shade100),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    pom.isBreak ? 'Break Time' : 'Study Time',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: pom.isBreak
                          ? (isDark ? Colors.greenAccent : Colors.green.shade800)
                          : (isDark ? Colors.redAccent : Colors.red.shade800),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        backgroundColor: isDark ? Colors.white24 : Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          pom.isBreak
                              ? (isDark ? Colors.greenAccent : Colors.green)
                              : (isDark ? Colors.redAccent : Colors.red),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pom.timeFormatted,
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${pom.isBreak ? pom.breakMinutes : pom.studyMinutes} minutes',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: pom.running ? pom.pause : pom.start,
                      icon: Icon(pom.running ? Icons.pause : Icons.play_arrow, size: 28),
                      label: Text(pom.running ? 'Pause' : 'Start', style: const TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pom.isBreak
                            ? (isDark ? Colors.greenAccent : Colors.green)
                            : (isDark ? Colors.redAccent : Colors.red),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                        shadowColor: Colors.black38,
                      ),
                    ),
                    const SizedBox(width: 20),
                    OutlinedButton.icon(
                      onPressed: pom.reset,
                      icon: const Icon(Icons.refresh, size: 28),
                      label: const Text('Reset', style: TextStyle(fontSize: 18)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? Colors.white70 : Colors.black54, width: 2),
                        foregroundColor: isDark ? Colors.white : Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                // Settings
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.grey.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.settings,
                          color: isDark ? Colors.indigoAccent : Colors.indigo),
                      title: Text('Study Length: ${pom.studyMinutes} minutes',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          )),
                      trailing: Icon(Icons.edit,
                          color: isDark ? Colors.white70 : Colors.black54),
                      onTap: () {
                        showDialog(context: context, builder: (ctx) {
                          int value = pom.studyMinutes;
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            title: Text('Set Study Minutes',
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                )),
                            backgroundColor: isDark ? Colors.grey.shade800 : Colors.white,
                            content: StatefulBuilder(builder: (ctx, setState) {
                              return Column(mainAxisSize: MainAxisSize.min, children: [
                                Slider(
                                  value: value.toDouble(),
                                  min: 5,
                                  max: 60,
                                  divisions: 11,
                                  label: '$value',
                                  activeColor: isDark ? Colors.indigoAccent : Colors.indigo,
                                  onChanged: (v) => setState(() => value = v.toInt()),
                                ),
                                Text('$value minutes',
                                    style: TextStyle(
                                      color: isDark ? Colors.white70 : Colors.black54,
                                    )),
                              ]);
                            }),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text('Cancel',
                                    style: TextStyle(
                                      color: isDark ? Colors.white70 : Colors.black54,
                                    )),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  pom.studyMinutes = value;
                                  pom.reset();
                                  Navigator.pop(ctx);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark ? Colors.indigoAccent : Colors.indigo,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Save'),
                              ),
                            ],
                          );
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}