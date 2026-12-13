
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math' as math;
import 'package:future_me/problem.dart';

int Top = 20;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jjrnsrrzusustchtqkwn.supabase.co',
    publishableKey: 'sb_publishable_tStRvG0hjKXaTAGHLSdSpQ_m-UJvBxe',
  );

  runApp(const FigmaToCodeApp());
}

class FigmaToCodeApp extends StatelessWidget {
  const FigmaToCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
        fontFamily: 'Instrument Sans',
      ),
      home: const WalletPage(),
    );
  }
}

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: LayoutBuilder(
            builder: (context, constraints) {
              const designWidth = 402.0;
              const designHeight = 874.0;

              // 화면 너비에 비례하는 배율
              final scale = constraints.maxWidth / designWidth;

              // 실제 화면 너비를 그대로 사용
              final canvasWidth = constraints.maxWidth;
              final canvasHeight = designHeight * scale;

              return SingleChildScrollView(
                child: SizedBox(
                  width: canvasWidth,
                  height: math.max(
                    canvasHeight,
                    constraints.maxHeight,
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: canvasWidth * (21 / 402),
                        top: Top * scale,
                        child: Text(
                          '미래의 나에게',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 30 * scale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                      Positioned(
                        left: canvasWidth * (21 / 402),
                        top: (Top + 75) * scale,
                        child: SubjectCard(
                          width: canvasWidth * (360 / 402),
                          height: 230 * scale,
                          title: 'English Novel',
                          subtitle: 'novel name.',
                          color: const Color(0xFFFFD4D4),
                          scale: scale,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QuizScreen("science"),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned(
                        left: canvasWidth * (21 / 402),
                        top: (Top + 150) * scale,
                        child: SubjectCard(
                          width: canvasWidth * (360 / 402),
                          height: 230 * scale,
                          title: '고전 시가',
                          subtitle: 'novel name.',
                          color: const Color(0xFFD8F5CB),
                          scale: scale,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QuizScreen("고전 시가"),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned(
                        left: canvasWidth * (21 / 402),
                        top: (Top + 225) * scale,
                        child: SubjectCard(
                          width: canvasWidth * (360 / 402),
                          height: 230 * scale,
                          title: '현대 시',
                          subtitle: 'novel name.',
                          color: const Color(0xFFDDCDCD),
                          scale: scale,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QuizScreen("현대 시"),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned(
                        left: canvasWidth * (21 / 402),
                        top: (Top + 300) * scale,
                        child: SubjectCard(
                          width: canvasWidth * (360 / 402),
                          height: 230 * scale,
                          title: '통합 과학',
                          subtitle: 'novel name.',
                          color: const Color.fromARGB(255, 215, 254, 255),
                          scale: scale,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QuizScreen("통합 과학"),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned(
                        left: canvasWidth * (21 / 402),
                        top: (Top + 375) * scale,
                        child: SubjectCard(
                          width: canvasWidth * (360 / 402),
                          height: 230 * scale,
                          title: '통합 사회',
                          subtitle: 'novel name.',
                          color: const Color.fromARGB(255, 190, 129, 190),
                          scale: scale,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QuizScreen("통합 사회"),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          )
      ),
    );
  }
}

// 과목 카드 위젯
class SubjectCard extends StatelessWidget {
  final double width;
  final double height;
  final String title;
  final String subtitle;
  final Color color;
  final double scale;
  final VoidCallback onPressed;

  const SubjectCard({
    super.key,
    required this.width,
    required this.height,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.scale,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20 * scale),
          boxShadow: [
            BoxShadow(
              color: const Color(0x3F000000),
              blurRadius: 5 * scale,
              offset: Offset(0, 2 * scale),
            ),
          ],
        ),
        child: Stack(
          children: [
            // 카드 제목
            Positioned(
              left: 19 * scale,
              top: 18 * scale,
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20 * scale,
                  fontFamily: 'Instrument Sans',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            // 카드 설명
            Positioned(
              left: 19 * scale,
              top: 48 * scale,
              child: Text(
                subtitle,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 10 * scale,
                  fontFamily: 'Instrument Sans',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}