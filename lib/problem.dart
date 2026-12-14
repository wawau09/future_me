
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuizScreen extends StatefulWidget {
  final String subject;
  final String chapter;

  const QuizScreen({
    super.key,
    required this.subject,
    required this.chapter,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool isLoading = true;
  bool isFinished = false;
  bool isChecked = false;
  bool isCorrect = false;

  int currentIndex = 0;

  List<Map<String, dynamic>> questions = [];

  final TextEditingController answerController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  @override
  void dispose() {
    answerController.dispose();
    super.dispose();
  }

  // Supabase에서 문제 불러오기
  // Supabase에서 문제 불러오기
  Future<void> loadQuestions() async {
    try {
      final data = await Supabase.instance.client
        .from('questions')
        .select('question, answer, explanation')
        .eq('subject', widget.subject)
        .eq('chapter', widget.chapter);
      // 문제 목록을 섞기
      final shuffledQuestions =
          List<Map<String, dynamic>>.from(data);

      shuffledQuestions.shuffle();

      if (!mounted) return;

      setState(() {
        questions = shuffledQuestions;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('문제 불러오기 실패: $e');
    }
  }

  // 정답 비교
  String normalize(String text) {
    return text
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .toLowerCase();
  }

  // 정답 확인
  void checkAnswer() {
    final userAnswer = answerController.text;
    final correctAnswer = questions[currentIndex]['answer'].toString();

    if (userAnswer.trim().isEmpty) return;

    setState(() {
      isCorrect =
          normalize(userAnswer) == normalize(correctAnswer);

      isChecked = true;
    });

    FocusScope.of(context).unfocus();
  }

  // 다음 문제
  void nextPage() {
    setState(() {
      if (currentIndex < questions.length - 1) {
        currentIndex++;

        isChecked = false;
        isCorrect = false;

        answerController.clear();
      } else {
        isFinished = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text('${widget.subject}에 등록된 문제가 없습니다.'),
        ),
      );
    }

    if (isFinished) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '학습 완료!',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('돌아가기'),
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = questions[currentIndex];

    final question = currentQuestion['question'] ?? '';
    final answer = currentQuestion['answer'] ?? '';
    final explanation = currentQuestion['explanation'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;

            return Stack(
              children: [

                // 닫기 버튼
                Positioned(
                  left: 16,
                  top: 16,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.maybePop(context);
                    },
                    child: const Icon(
                      Icons.close,
                      size: 30,
                      color: Color(0xFFD9D9D9),
                    ),
                  ),
                ),

                // 문제
                Positioned(
                  left: 19,
                  right: 19,
                  top: 55,
                  child: Text(
                    question,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                // 입력창
                Positioned(
                  left: 25,
                  right: 25,
                  top: height * 0.36,
                  child: TextField(
                    controller: answerController,
                    enabled: !isChecked,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) {
                      if (!isChecked) checkAnswer();
                    },
                    decoration: InputDecoration(
                      hintText: '정답을 입력하세요',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFD9D9D9),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFD9D9D9),
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 19,
                    ),
                  ),
                ),

                // 채점 결과
                if (isChecked)
                  Positioned(
                    left: 20,
                    right: 20,
                    top: height * 0.50,
                    child: Column(
                      children: [

                        Text(
                          isCorrect ? '정답입니다!' : '오답입니다.',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            color: isCorrect
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),

                        const SizedBox(height: 15),

                        if (!isCorrect)
                          Text(
                            '정답: $answer',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                        const SizedBox(height: 12),

                        Text(
                          explanation,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                // 진행 상태
                Positioned(
                  bottom: 85,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      '${currentIndex + 1} / ${questions.length}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),

                // 버튼
                Positioned(
                  left: 21,
                  right: 21,
                  bottom: 20,
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isChecked
                          ? nextPage
                          : checkAnswer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFACC3FB),
                        foregroundColor: Colors.black,
                        elevation: 3,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(
                            color: Color(0xFFD9D9D9),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Text(
                        isChecked
                            ? (currentIndex == questions.length - 1
                                ? '학습 완료'
                                : '다음 문제')
                            : '정답 확인',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
