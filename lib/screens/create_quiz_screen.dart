import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/quiz_provider.dart';
import '../providers/log_provider.dart';
import '../models/quiz.dart';

class CreateQuizScreen extends StatefulWidget {
  final Quiz? quiz;
  const CreateQuizScreen({super.key, this.quiz});

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _titleCtrl = TextEditingController();
  String? _selectedSubject;
  final List<QuestionData> _questions = [];
  int _currentQuestionIndex = 0;

  final _questionCtrl = TextEditingController();
  final List<TextEditingController> _choiceCtrls = List.generate(4, (_) => TextEditingController());
  final _explanationCtrl = TextEditingController();
  int _correctIndex = 0;

  final List<String> _subjects = ['Math', 'Science', 'History', 'IT', 'Language', 'Other'];

  @override
  void initState() {
    super.initState();
    if (widget.quiz != null) {
      _titleCtrl.text = widget.quiz!.title;
      _selectedSubject = widget.quiz!.subject;
      _questions.addAll(widget.quiz!.questions.map((q) => QuestionData.fromQuestion(q)));
      if (_questions.isNotEmpty) {
        _loadCurrentQuestion();
      }
    }
  }

  void _saveCurrentQuestion() {
    if (_questions.isNotEmpty && _currentQuestionIndex < _questions.length) {
      final q = _questions[_currentQuestionIndex];
      q.correctIndex = _correctIndex;
    }
  }

  void _loadCurrentQuestion() {
    if (_questions.isNotEmpty && _currentQuestionIndex < _questions.length) {
      final q = _questions[_currentQuestionIndex];
      _questionCtrl.text = q.question;
      for (int i = 0; i < 4; i++) {
        _choiceCtrls[i].text = q.choices.length > i ? q.choices[i] : '';
      }
      _correctIndex = q.correctIndex;
      _explanationCtrl.text = q.explanation;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.teal.shade50, Colors.white];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz != null ? 'Edit Quiz' : 'Create Quiz', style: const TextStyle(fontWeight: FontWeight.bold)),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.teal.shade50],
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
                            Icon(Icons.quiz,
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                size: 28),
                            const SizedBox(width: 12),
                            Text(
                              'Quiz Details',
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
                          controller: _titleCtrl,
                          decoration: InputDecoration(
                            hintText: 'Enter quiz title...',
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
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                            prefixIcon: Icon(Icons.title,
                                color: isDark ? Colors.white70 : Colors.black54),
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSubject,
                          items: _subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (v) => setState(() => _selectedSubject = v),
                          decoration: InputDecoration(
                            hintText: 'Select subject',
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
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                            prefixIcon: Icon(Icons.subject,
                                color: isDark ? Colors.white70 : Colors.black54),
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          dropdownColor: isDark ? Colors.grey.shade800 : Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_questions.isNotEmpty)
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [Colors.grey.shade800, Colors.grey.shade700]
                              : [Colors.white, Colors.teal.shade50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: _currentQuestionIndex > 0
                                ? () {
                                    _saveCurrentQuestion();
                                    setState(() => _currentQuestionIndex--);
                                    _loadCurrentQuestion();
                                  }
                                : null,
                            icon: Icon(Icons.arrow_back,
                                color: isDark ? Colors.white70 : Colors.black54),
                          ),
                          Expanded(
                            child: Text(
                              'Editing Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _currentQuestionIndex < _questions.length - 1
                                ? () {
                                    _saveCurrentQuestion();
                                    setState(() => _currentQuestionIndex++);
                                    _loadCurrentQuestion();
                                  }
                                : null,
                            icon: Icon(Icons.arrow_forward,
                                color: isDark ? Colors.white70 : Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.teal.shade50],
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
                            Icon(Icons.add_circle,
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                size: 28),
                            const SizedBox(width: 12),
                            Text(
                              'Add Question (${_questions.length} added)',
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
                          controller: _questionCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Enter question...',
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
                                color: isDark ? Colors.tealAccent : Colors.teal,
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
                        ...List.generate(4, (choiceIndex) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextField(
                              controller: _choiceCtrls[choiceIndex],
                              decoration: InputDecoration(
                                hintText: 'Choice ${choiceIndex + 1}',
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
                                    color: isDark ? Colors.tealAccent : Colors.teal,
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
                          );
                        }),
                        DropdownButtonFormField<int>(
                          initialValue: _correctIndex,
                          items: List.generate(4, (i) => DropdownMenuItem(value: i, child: Text('Choice ${i + 1}'))),
                          onChanged: (v) => setState(() => _correctIndex = v!),
                          decoration: InputDecoration(
                            hintText: 'Select correct answer',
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
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          dropdownColor: isDark ? Colors.grey.shade800 : Colors.white,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _explanationCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Explanation (optional)',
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
                                color: isDark ? Colors.tealAccent : Colors.teal,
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
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _addQuestion,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Question'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? Colors.tealAccent : Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                            shadowColor: Colors.black38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: _saveQuiz,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Quiz'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.tealAccent : Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 8,
                    shadowColor: Colors.black38,
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _addQuestion() {
    if (_questionCtrl.text.isEmpty || _choiceCtrls.any((c) => c.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill question and all choices')));
      return;
    }
    final q = QuestionData();
    q.questionCtrl.text = _questionCtrl.text;
    for (int i = 0; i < _choiceCtrls.length; i++) {
      q.choiceCtrls[i].text = _choiceCtrls[i].text;
    }
    q.correctIndex = _correctIndex;
    q.explanationCtrl.text = _explanationCtrl.text;
    setState(() {
      _questions.add(q);
    });
    _questionCtrl.clear();
    for (var c in _choiceCtrls) {
      c.clear();
    }
    _explanationCtrl.clear();
    _correctIndex = 0;
  }

  void _saveQuiz() {
    if (_titleCtrl.text.isEmpty || _selectedSubject == null || _questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final questions = _questions.map((q) {
      return Question(
        id: widget.quiz?.questions.length == _questions.length
            ? widget.quiz!.questions[_questions.indexOf(q)].id
            : const Uuid().v4(),
        question: q.questionCtrl.text,
        choices: q.choiceCtrls.map((c) => c.text).toList(),
        answerIndex: q.correctIndex,
        explanation: q.explanationCtrl.text,
      );
    }).toList();

    final quiz = Quiz(
      id: widget.quiz?.id ?? const Uuid().v4(),
      title: _titleCtrl.text,
      subject: _selectedSubject!,
      questions: questions,
    );

    if (widget.quiz != null) {
      context.read<QuizProvider>().updateQuiz(quiz);
    } else {
      context.read<QuizProvider>().addQuiz(quiz);
      // Check for newly unlocked badges
      context.read<LogProvider>().checkForNewlyUnlockedBadge(context);
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _questionCtrl.dispose();
    for (var c in _choiceCtrls) {
      c.dispose();
    }
    _explanationCtrl.dispose();
    for (var q in _questions) {
      q.dispose();
    }
    super.dispose();
  }
}

class QuestionData {
  String question = '';
  List<String> choices = ['', '', '', ''];
  String explanation = '';
  int correctIndex = 0;

  final TextEditingController questionCtrl = TextEditingController();
  final List<TextEditingController> choiceCtrls = List.generate(4, (_) => TextEditingController());
  final TextEditingController explanationCtrl = TextEditingController();

  QuestionData() {
    questionCtrl.addListener(() => question = questionCtrl.text);
    for (int i = 0; i < 4; i++) {
      choiceCtrls[i].addListener(() => choices[i] = choiceCtrls[i].text);
    }
    explanationCtrl.addListener(() => explanation = explanationCtrl.text);
  }

  QuestionData.fromQuestion(Question q) {
    question = q.question;
    choices = List.from(q.choices);
    explanation = q.explanation;
    correctIndex = q.answerIndex;
    questionCtrl.text = q.question;
    for (int i = 0; i < 4; i++) {
      choiceCtrls[i].text = q.choices.length > i ? q.choices[i] : '';
    }
    explanationCtrl.text = q.explanation;
  }

  void dispose() {
    questionCtrl.dispose();
    for (var c in choiceCtrls) {
      c.dispose();
    }
    explanationCtrl.dispose();
  }
}