import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const WalletApp());
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF5F3FA),
      ),
      home: const WalletPage(),
    );
  }
}

// 과목 데이터
class Subject {
  final String name;
  final String subtitle;
  final Color color;
  final Color secondaryColor;
  final IconData icon;
  final int pattern;

  const Subject({
    required this.name,
    required this.subtitle,
    required this.color,
    required this.secondaryColor,
    required this.icon,
    required this.pattern,
  });
}

// 과목 목록
const List<Subject> subjects = [
  Subject(
    name: 'English Novel',
    subtitle: 'ENGLISH',
    color: Color(0xFF171D35),
    secondaryColor: Color(0xFF4267A9),
    icon: Icons.menu_book,
    pattern: 0,
  ),
  Subject(
    name: '고전 시가',
    subtitle: 'CLASSICAL POETRY',
    color: Color(0xFF4B438E),
    secondaryColor: Color(0xFF9B8BD2),
    icon: Icons.auto_stories,
    pattern: 1,
  ),
  Subject(
    name: '현대 시',
    subtitle: 'MODERN POETRY',
    color: Color(0xFF087C91),
    secondaryColor: Color(0xFF49B9BD),
    icon: Icons.edit_note,
    pattern: 2,
  ),
  Subject(
    name: '통합 사회',
    subtitle: 'SOCIAL STUDIES',
    color: Color(0xFFB66B2B),
    secondaryColor: Color(0xFFE8B46A),
    icon: Icons.public,
    pattern: 3,
  ),
  Subject(
    name: '통합 과학',
    subtitle: 'SCIENCE',
    color: Color(0xFF344F9C),
    secondaryColor: Color(0xFF39A5D6),
    icon: Icons.science,
    pattern: 4,
  ),
];

// 메인 페이지
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFF5F3FA),
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFFF5F3FA),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FA),
      body: SafeArea(
        child: Column(
          children: [
            const WalletHeader(),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = constraints.maxWidth - 48;
                  final cardHeight = cardWidth * 0.43;
                  final overlap = cardHeight * 0.62;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 25, bottom: 40),
                    child: Center(
                      child: SizedBox(
                        width: cardWidth,
                        height: cardHeight + overlap * (subjects.length - 1),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (int i = 0; i < subjects.length; i++)
                              Positioned(
                                top: overlap * i,
                                left: 0,
                                right: 0,
                                child: SubjectCard(
                                  subject: subjects[i],
                                  height: cardHeight,
                                ),
                              ),
                          ],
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
    );
  }
}

// 상단 헤더
class WalletHeader extends StatelessWidget {
  const WalletHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Row(
        children: [
          const Text(
            'Wallet',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: Colors.black,
              letterSpacing: -1.5,
            ),
          ),

          const Spacer(),

          // 추가 버튼
          _CircleButton(icon: Icons.add, onTap: () {}),

          const SizedBox(width: 12),

          // 검색 + 더보기
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.search,
                    color: Colors.black87,
                    size: 29,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.more_horiz,
                    color: Colors.black87,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 54,
          height: 54,
          child: Icon(icon, color: Colors.black87, size: 29),
        ),
      ),
    );
  }
}

// 과목 카드
class SubjectCard extends StatelessWidget {
  final Subject subject;
  final double height;

  const SubjectCard({super.key, required this.subject, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [subject.color, subject.secondaryColor],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 배경 패턴
          Positioned.fill(
            child: CustomPaint(
              painter: CardPatternPainter(
                color: Colors.white.withValues(alpha: 0.12),
                pattern: subject.pattern,
              ),
            ),
          ),

          // 카드 정보
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Row(
              children: [
                Icon(subject.icon, color: Colors.white, size: 32),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    subject.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),

                Text(
                  subject.subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 카드 배경 패턴
class CardPatternPainter extends CustomPainter {
  final Color color;
  final int pattern;

  CardPatternPainter({required this.color, required this.pattern});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    switch (pattern) {
      case 0:
        // 책 페이지 느낌
        for (int i = 0; i < 12; i++) {
          canvas.drawLine(
            Offset(size.width * 0.45 + i * 18, 0),
            Offset(size.width * 0.75 + i * 18, size.height),
            paint,
          );
        }
        break;

      case 1:
        // 고전 문양
        for (int i = 0; i < 8; i++) {
          canvas.drawCircle(
            Offset(size.width * 0.8, size.height * 0.5),
            15.0 + i * 12,
            paint,
          );
        }
        break;

      case 2:
        // 시의 흐름
        for (int i = 0; i < 7; i++) {
          final path = Path()
            ..moveTo(0, size.height * (i / 7))
            ..quadraticBezierTo(
              size.width * 0.5,
              size.height * ((i + 1) / 7),
              size.width,
              size.height * (i / 7),
            );
          canvas.drawPath(path, paint);
        }
        break;

      case 3:
        // 지리적 패턴
        for (int i = 0; i < 10; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(size.width * 0.8, size.height * 0.5),
              width: 40.0 + i * 15,
              height: 20.0 + i * 8,
            ),
            paint,
          );
        }
        break;

      case 4:
        // 과학 분자 패턴
        for (int i = 0; i < 6; i++) {
          final x = size.width * 0.7 + (i % 3) * 35;
          final y = size.height * 0.3 + (i ~/ 3) * 35;

          canvas.drawCircle(Offset(x, y), 12, paint);

          if (i < 5) {
            canvas.drawLine(Offset(x, y), Offset(x + 35, y + 20), paint);
          }
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CardPatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pattern != pattern;
  }
}
