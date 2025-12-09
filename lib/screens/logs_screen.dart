import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/log_provider.dart';
import '../widgets/log_card.dart';
import '../models/study_log.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<LogProvider>().logs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.purple.shade50, Colors.white];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Logs', style: TextStyle(fontWeight: FontWeight.bold)),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Add Log Card
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.purple.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.note_add,
                                color: isDark ? Colors.purpleAccent : Colors.purple,
                                size: 28),
                            const SizedBox(width: 12),
                            Text(
                              'Add Study Log',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _ctrl,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Write what you studied / notes...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.purpleAccent : Colors.purple,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              if (_ctrl.text.trim().isEmpty) return;
                              final log = StudyLog.create(note: _ctrl.text.trim(), minutes: 30);
                              context.read<LogProvider>().addLog(log);
                              _ctrl.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Log added successfully!')),
                              );
                              // Check for newly unlocked badges
                              context.read<LogProvider>().checkForNewlyUnlockedBadge(context);
                            },
                            icon: const Icon(Icons.save),
                            label: const Text('Add Log'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? Colors.purpleAccent : Colors.purple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: logs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history,
                                size: 80,
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'No logs yet.\nStart logging your study sessions!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: isDark ? Colors.white70 : Colors.black54,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: logs.length,
                          itemBuilder: (context, i) {
                            final log = logs[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: LogCard(
                                log: log,
                                onEdit: () => _showEditDialog(log),
                                onDelete: () => context.read<LogProvider>().removeLog(log.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  void _showEditDialog(StudyLog log) {
    final editCtrl = TextEditingController(text: log.note);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Log'),
        content: TextField(
          controller: editCtrl,
          decoration: const InputDecoration(labelText: 'Update note'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (editCtrl.text.trim().isEmpty) return;
              final updatedLog = StudyLog(
                id: log.id,
                note: editCtrl.text.trim(),
                minutes: log.minutes,
                createdAt: log.createdAt,
              );
              context.read<LogProvider>().updateLog(updatedLog);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}