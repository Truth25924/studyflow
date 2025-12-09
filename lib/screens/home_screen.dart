import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/schedule_screen.dart';
import '../screens/pomodoro_screen.dart';
import '../screens/logs_screen.dart';
import '../screens/flashcard_screen.dart';
import '../screens/badges_screen.dart';
import '../screens/quiz_list_screen.dart';
import '../screens/resources_screen.dart';
import '../providers/music_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  double _greetingOpacity = 0.0;

  // RAndom motiv content
  final List<String> _quotes = [
    "The only way to do great work is to love what you do. - Steve Jobs",
    "Believe you can and you're halfway there. - Theodore Roosevelt",
    "The future belongs to those who believe in the beauty of their dreams. - Eleanor Roosevelt",
    "You miss 100% of the shots you don't take. - Wayne Gretzky",
    "The best way to predict the future is to create it. - Peter Drucker",
    "Success is not final, failure is not fatal: It is the courage to continue that counts. - Winston Churchill",
    "The only limit to our realization of tomorrow will be our doubts of today. - Franklin D. Roosevelt",
    "Don't watch the clock; do what it does. Keep going. - Sam Levenson",
    "The secret of getting ahead is getting started. - Mark Twain",
    "Your time is limited, so don't waste it living someone else's life. - Steve Jobs",
  ];

  final List<String> _studyTips = [
    "Break your study sessions into 25-minute focused intervals with 5-minute breaks (Pomodoro technique).",
    "Use active recall: Test yourself on the material instead of just re-reading notes.",
    "Teach the concept to someone else or explain it out loud to reinforce understanding.",
    "Create mind maps to visualize connections between different topics.",
    "Review material right before sleep - your brain processes information while you rest.",
    "Use the Feynman Technique: Explain complex ideas in simple terms as if teaching a child.",
    "Space out your study sessions over time rather than cramming all at once.",
    "Create flashcards for key concepts and review them regularly.",
    "Find your optimal study environment - quiet, well-lit, and comfortable.",
    "Stay hydrated and take regular breaks to maintain focus and energy.",
  ];

  final List<String> _productivityAdvice = [
    "Start your day by planning the top 3 most important tasks to accomplish.",
    "Use the 2-minute rule: If a task takes less than 2 minutes, do it immediately.",
    "Batch similar tasks together to maintain focus and efficiency.",
    "Set specific, measurable goals with deadlines to stay motivated.",
    "Eliminate distractions by creating a dedicated workspace and time-blocking your schedule.",
    "Practice the 'eat the frog' method: Tackle your most difficult task first each day.",
    "Use the Eisenhower Matrix to prioritize tasks by urgency and importance.",
    "Take regular breaks using the 52/17 rule: 52 minutes work, 17 minutes break.",
    "Review your progress daily and adjust your approach as needed.",
    "Celebrate small wins to maintain motivation and momentum.",
  ];

  late String _randomQuote;
  late String _randomTip;
  late String _randomAdvice;

  @override
  void initState() {
    super.initState();
    // Check due schedules 
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ScheduleProvider>(context, listen: false)
          .checkDueSchedulesAndNotify();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _greetingOpacity = 1.0);
      }
    });

    // for random motivation
    _initializeRandomContent();
  }

  void _initializeRandomContent() {
    final random = Random();
    _randomQuote = _quotes[random.nextInt(_quotes.length)];
    _randomTip = _studyTips[random.nextInt(_studyTips.length)];
    _randomAdvice = _productivityAdvice[random.nextInt(_productivityAdvice.length)];
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final schedules = context.watch<ScheduleProvider>().schedules;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.purple.shade100, Colors.blue.shade100, Colors.teal.shade100, Colors.white];

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('StudyFlow', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          // Music  button
          Consumer<MusicProvider>(
            builder: (context, music, _) {
              return IconButton(
                icon: Icon(
                  music.isPlaying ? Icons.music_note : Icons.music_off,
                  color: music.isPlaying ? Colors.green : null,
                ),
                onPressed: () {
                  music.toggleMusic(context);
                },
              );
            },
          ),
          // Dark/Light mode 
          IconButton(
            icon: Icon(
              context.watch<ThemeProvider>().isDark
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () {
              context.read<ThemeProvider>().toggleTheme();
            },
          ),
        ],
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
            child: ListView(
              children: [
                // hello greet depend what time
                AnimatedOpacity(
                  opacity: _greetingOpacity,
                  duration: const Duration(seconds: 1),
                  child: Card(
                    elevation: 8,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [Colors.purple.shade800, Colors.pink.shade600]
                              : [Colors.white, Colors.purple.shade50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(Icons.waving_hand,
                                color: isDark ? Colors.amberAccent : Colors.amber,
                                size: 32),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                '${_getGreeting()}, Welcome to StudyFlow!',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // sched today
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [Colors.green.shade800, Colors.teal.shade600]
                          : [Colors.white, Colors.green.shade50],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.today,
                                  color: isDark ? Colors.greenAccent : Colors.green,
                                  size: 28),
                              const SizedBox(width: 12),
                              Text(
                                'Today\'s Schedule',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (schedules.isEmpty)
                            Text(
                              'No schedules for today. Add one to get reminders.',
                              style: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            )
                          else
                            ...schedules.map(
                              (s) => Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.black26 : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.schedule,
                                        color: isDark ? Colors.greenAccent : Colors.green,
                                        size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(s.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: isDark ? Colors.white : Colors.black87,
                                              )),
                                          Text(
                                            '${s.subject} • ${s.scheduledAt.hour.toString().padLeft(2, '0')}:${s.scheduledAt.minute.toString().padLeft(2, '0')}',
                                            style: TextStyle(
                                              color: isDark ? Colors.white70 : Colors.black54,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // card ng motiv
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.indigo.shade800, Colors.purple.shade600]
                            : [Colors.white, Colors.indigo.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.psychology,
                                  color: isDark ? Colors.amberAccent : Colors.amber,
                                  size: 28),
                              const SizedBox(width: 12),
                              Text(
                                '🌟 Daily Motivation Hub',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Quote 
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black12 : Colors.purple.shade50.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.format_quote,
                                        color: isDark ? Colors.amberAccent : Colors.amber,
                                        size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Motivational Quote',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _randomQuote,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    color: isDark ? Colors.white70 : Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Study Tip 
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black12 : Colors.blue.shade50.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.lightbulb,
                                        color: isDark ? Colors.yellowAccent : Colors.yellow.shade700,
                                        size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Study Tip',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _randomTip,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white70 : Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Productivity Advice 
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black12 : Colors.green.shade50.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.trending_up,
                                        color: isDark ? Colors.greenAccent : Colors.green,
                                        size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Productivity Advice',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _randomAdvice,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white70 : Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple, Colors.blue, Colors.teal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Text('StudyFlow', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Pomodoro'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PomodoroScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Schedules'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Logs'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LogsScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: const Text('Flashcards'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const FlashcardScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text('Quiz'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizListScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: const Text('Resources'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ResourcesScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Badges'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const BadgesScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}