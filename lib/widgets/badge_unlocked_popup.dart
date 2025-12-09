import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class BadgeUnlockedPopup extends StatefulWidget {
  final String title;

  const BadgeUnlockedPopup({super.key, required this.title});

  @override
  State<BadgeUnlockedPopup> createState() => _BadgeUnlockedPopupState();
}

class _BadgeUnlockedPopupState extends State<BadgeUnlockedPopup>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _scale;
  late ConfettiController _confetti;
  late ConfettiController _confettiBurst;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scale = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _confetti = ConfettiController(duration: const Duration(seconds: 5));
    _confettiBurst = ConfettiController(duration: const Duration(seconds: 5));

    _controller.forward();
    _confetti.play();
    _confettiBurst.play();
  }


  @override
  void dispose() {
    _controller.dispose();
    _confetti.stop();
    _confetti.dispose();
    _confettiBurst.stop();
    _confettiBurst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 400,
        height: 400,
        child: Stack(
          alignment: Alignment.center,
          children: [
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: true,
            emissionFrequency: 0.01,
            numberOfParticles: 100,
            gravity: 0.1,
          ),
          ConfettiWidget(
            confettiController: _confettiBurst,
            blastDirectionality: BlastDirectionality.directional,
            shouldLoop: true,
            emissionFrequency: 0.02,
            numberOfParticles: 50,
            gravity: 0.15,
          ),
          ConfettiWidget(
            confettiController: _confettiBurst,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: true,
            emissionFrequency: 0.015,
            numberOfParticles: 75,
            gravity: 0.12,
          ),

          ScaleTransition(
            scale: _scale,
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white,
                    isDark ? Colors.grey.shade800 : Colors.amber.shade50
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 800),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: 0.8 + (value * 0.2),
                        child: const Icon(Icons.emoji_events,
                            size: 80, color: Colors.amber),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "🎉 ACHIEVEMENT UNLOCKED! 🎉",
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 20,
                      color: Colors.amber,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.emoji_events),
                    label: const Text("CELEBRATE!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 8,
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}