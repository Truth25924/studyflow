import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/log_provider.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final badges = context.watch<LogProvider>().getBadges(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.purple.shade50, Colors.white];

    final unlockedCount = badges.where((b) => b.unlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements', style: TextStyle(fontWeight: FontWeight.bold)),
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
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
                    child: Row(
                      children: [
                        Icon(Icons.emoji_events,
                            color: isDark ? Colors.purpleAccent : Colors.purple,
                            size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Achievements',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$unlockedCount of ${badges.length} unlocked',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDark ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.purpleAccent : Colors.purple,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$unlockedCount/${badges.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Badges List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: badges.length,
                  itemBuilder: (context, index) {
                    final b = badges[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        elevation: b.unlocked ? 12 : 4,
                        shadowColor: b.unlocked ? Colors.purple.withOpacity(0.3) : Colors.black26,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: b.unlocked
                                  ? (isDark
                                      ? [Colors.purple.shade800, Colors.purple.shade600]
                                      : [Colors.purple.shade100, Colors.white])
                                  : (isDark
                                      ? [Colors.grey.shade800, Colors.grey.shade700]
                                      : [Colors.grey.shade100, Colors.white]),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(20),
                            leading: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: b.unlocked
                                    ? (isDark ? Colors.purpleAccent : Colors.purple)
                                    : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                                boxShadow: b.unlocked
                                    ? [
                                        BoxShadow(
                                          color: Colors.purple.withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Icon(
                                b.unlocked ? Icons.emoji_events : Icons.lock,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            title: Text(
                              b.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: b.unlocked
                                    ? (isDark ? Colors.white : Colors.black87)
                                    : (isDark ? Colors.white70 : Colors.black54),
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                b.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: b.unlocked
                                      ? (isDark ? Colors.white70 : Colors.black54)
                                      : (isDark ? Colors.white60 : Colors.black45),
                                  height: 1.4,
                                ),
                              ),
                            ),
                            trailing: b.unlocked
                                ? Icon(Icons.check_circle,
                                    color: isDark ? Colors.greenAccent : Colors.green,
                                    size: 28)
                                : Icon(Icons.lock,
                                    color: isDark ? Colors.white38 : Colors.grey,
                                    size: 28),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}