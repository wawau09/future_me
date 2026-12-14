
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:future_me/problem.dart';

class SubjectDetailScreen extends StatefulWidget {
  final String subject;

  const SubjectDetailScreen(this.subject, {super.key});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  bool isLoading = true;
  List<String> chapters = [];

  Color getSubjectColor() {
    switch (widget.subject) {
      case 'English Novel':
        return const Color(0xFFFFD4D4);
      case '고전 시가':
        return const Color(0xFFD8F5CB);
      case '현대 시':
        return const Color(0xFFDDCDCD);
      case '통합 과학':
        return const Color.fromARGB(255, 215, 254, 255);
      case '통합 사회':
        return const Color.fromARGB(255, 190, 129, 190);
      default:
        return const Color(0xFFD2FFF7);
    }
  }

  @override
  void initState() {
    super.initState();
    loadChapters();
  }

  // Supabase에서 과목의 단원 목록 가져오기
  Future<void> loadChapters() async {
    try {
      final data = await Supabase.instance.client
          .from('questions')
          .select('chapter')
          .eq('subject', widget.subject);

      final chapterList = data
          .map((item) => item['chapter'] as String?)
          .where((chapter) => chapter != null && chapter.trim().isNotEmpty)
          .map((chapter) => chapter!)
          .toSet()
          .toList();

      if (!mounted) return;

      setState(() {
        chapters = chapterList;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('단원 불러오기 오류: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // 퀴즈 화면으로 이동
  void openQuiz(String chapter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizScreen(
          subject: widget.subject,
          chapter: chapter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth - 42;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 뒤로 가기
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      top: 12,
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: Color(0xFFD9D9D9),
                        size: 30,
                      ),
                    ),
                  ),

                  // 과목 카드
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 21,
                    ),
                    child: Container(
                      width: cardWidth,
                      height: 230,
                      decoration: BoxDecoration(
                        color: getSubjectColor(),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3F000000),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(19),
                        child: Text(
                          widget.subject,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 단원 목록
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 21,
                    ),
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : chapters.isEmpty
                            ? const Center(
                                child: Text(
                                  '등록된 단원이 없습니다.',
                                  style: TextStyle(
                                    color: Colors.black54,
                                  ),
                                ),
                              )
                            : Column(
                                children: chapters.map((chapter) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 7,
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: 50,
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            openQuiz(chapter),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Colors.black,
                                          side: const BorderSide(
                                            color: Color(0xFFD9D9D9),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          alignment: Alignment.centerLeft,
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 15,
                                          ),
                                        ),
                                        child: Text(
                                          chapter,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
