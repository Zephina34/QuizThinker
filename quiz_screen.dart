import 'package:flutter/material.dart';
import 'dart:math';

enum QuestionType { multipleChoice, trueFalse }

class Question {
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final QuestionType type;
  final String explanation;

  Question({
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.type,
    required this.explanation,
  });

  // Returns a copy with shuffled options and correct index updated
  Question shuffled() {
    List<String> shuffledOptions = List<String>.from(options);
    int oldIndex = correctIndex;
    shuffledOptions.shuffle();
    int newCorrectIndex = shuffledOptions.indexOf(options[oldIndex]);
    return Question(
      questionText: questionText,
      options: shuffledOptions,
      correctIndex: newCorrectIndex,
      type: type,
      explanation: explanation,
    );
  }
}

// Example quiz data
final Map<String, List<Question>> quizData = {
  "Math": [
    Question(
      questionText: "What is 5 + 7?",
      options: ["10", "11", "12", "13"],
      correctIndex: 2,
      type: QuestionType.multipleChoice,
      explanation: "5 + 7 equals 12.",
    ),
    Question(
      questionText: "Is 100 a prime number?",
      options: ["True", "False"],
      correctIndex: 1,
      type: QuestionType.trueFalse,
      explanation: "100 is divisible by 2, 4, 5, etc., so it's not prime.",
    ),
  ],
  "Science": [
    Question(
      questionText: "What planet is known as the Red Planet?",
      options: ["Earth", "Mars", "Jupiter", "Venus"],
      correctIndex: 1,
      type: QuestionType.multipleChoice,
      explanation: "Mars appears red because of iron oxide on its surface.",
    ),
    Question(
      questionText: "The sun is a star.",
      options: ["True", "False"],
      correctIndex: 0,
      type: QuestionType.trueFalse,
      explanation: "Yes, the Sun is a star at the center of our solar system.",
    ),
  ],
  "Anime": [
    Question(
      questionText: "Who is Naruto’s father?",
      options: ["Itachi", "Sasuke", "Minato", "Kakashi"],
      correctIndex: 2,
      type: QuestionType.multipleChoice,
      explanation: "Minato Namikaze is Naruto’s father.",
    ),
    Question(
      questionText: "Attack on Titan is about vampires.",
      options: ["True", "False"],
      correctIndex: 1,
      type: QuestionType.trueFalse,
      explanation: "Attack on Titan is about Titans, not vampires.",
    ),
  ],
};

class QuizScreen extends StatefulWidget {
  final String category;

  const QuizScreen({super.key, required this.category});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<Question> questions;
  int currentIndex = 0;
  int score = 0;

  @override
  void initState() {
    super.initState();
    _initializeQuestions();
  }

  void _initializeQuestions() {
    final allQuestions = List<Question>.from(quizData[widget.category]!);
    allQuestions.shuffle();
    questions =
        allQuestions.take(min(5, allQuestions.length)).map((q) => q.shuffled()).toList();
  }

  void _checkAnswer(int selectedIndex) {
    final currentQuestion = questions[currentIndex];
    bool correct = selectedIndex == currentQuestion.correctIndex;

    if (correct) {
      score++;
    } else {
      score = max(0, score - 1);
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(correct ? "Correct!" : "Wrong!"),
        content: Text(correct
            ? currentQuestion.explanation
            : "That answer is incorrect."), // No spoiler for wrong
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _nextQuestion();
            },
            child: const Text("Next"),
          ),
        ],
      ),
    );
  }

  void _skipQuestion() {
    score = max(0, score - 1); // skip counts as wrong
    _nextQuestion();
  }

  void _nextQuestion() {
    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
      });
    } else {
      _showFinalScore();
    }
  }

  void _showFinalScore() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Quiz Finished!"),
        content: Text("Your final score: $score"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              _restartQuiz();
            },
            child: const Text("Restart Quiz"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to category screen
            },
            child: const Text("Choose Different Category"),
          ),
        ],
      ),
    );
  }

  void _restartQuiz() {
    setState(() {
      currentIndex = 0;
      score = 0;
      _initializeQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentIndex];

    return Scaffold(
      appBar: AppBar(title: Text("Quiz: ${widget.category}")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Question ${currentIndex + 1} of ${questions.length}",
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Text(
              currentQuestion.questionText,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ...currentQuestion.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  onPressed: () => _checkAnswer(index),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: currentQuestion.type == QuestionType.trueFalse
                        ? (option == "True" ? Colors.green : Colors.red)
                        : null,
                  ),
                  child: Text(option, style: const TextStyle(fontSize: 18)),
                ),
              );
            }),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _skipQuestion,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              child: const Text("Skip Question"),
            ),
          ],
        ),
      ),
    );
  }
}



