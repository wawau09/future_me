import 'package:flutter/material.dart';

void main() {
  runApp(const FutureMeApp());
}

class FutureMeApp extends StatelessWidget {
  const FutureMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '미래의 나에게',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

/// 카드 하나의 화면 표시 정보를 관리하는 모델.
/// 새 카드를 추가할 때는 아래 novelCards 목록에 항목만 추가하면 됩니다.
class NovelCard {
  final String id;
  final String title;
  final String subtitle;
  final Color color;

  const NovelCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

/// 카드 추가/삭제/순서 변경은 이 목록만 수정하세요.
/// id는 각 카드마다 반드시 서로 달라야 합니다.
const List<NovelCard> novelCards = [
  NovelCard(
    id: 'english',
    title: 'English Novel',
    subtitle: 'novel name.',
    color: Color(0xFFFFD1D1),
  ),
  NovelCard(
    id: 'classic',
    title: '고전 시가',
    subtitle: 'novel name.',
    color: Color(0xFFD7F5CE),
  ),
  NovelCard(
    id: 'modern',
    title: '현대 시',
    subtitle: 'novel name.',
    color: Color(0xFFDEDEDE),
  ),

  // 새 카드는 이 아래에 같은 형식으로 추가하면 됩니다.
  // NovelCard(
  //   id: 'new-card',
  //   title: '새로운 카드',
  //   subtitle: 'novel name.',
  //   color: Color(0xFFE0D7FF),
  // ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Figma 카드 기준 크기 및 겹침 간격
  static const double cardWidth = 360;
  static const double cardHeight = 230;
  static const double cardSpacing = 68;

  // null이면 기본 화면, 숫자가 있으면 해당 카드가 선택된 상태
  int? _selectedCardIndex;
  bool _openingCard = false;

  Future<void> _openCard(int index) async {
    if (_openingCard || index < 0 || index >= novelCards.length) return;

    setState(() {
      _openingCard = true;
      _selectedCardIndex = index;
    });

    // 선택하지 않은 카드들이 아래로 내려갈 시간을 줍니다.
    // 선택한 카드는 제자리에서 Hero 전환을 기다립니다.
    await Future<void>.delayed(const Duration(milliseconds: 320));

    if (!mounted) return;

    // 상세 화면으로 이동합니다. 뒤로 돌아오기 전까지 선택 상태를 유지합니다.
    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 600),
        reverseTransitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) {
          return CardDetailPage(card: novelCards[index]);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // 카드 자체는 Hero가 이동하고, 화면 배경만 부드럽게 나타납니다.
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
            reverseCurve: Curves.easeIn,
          );
          return FadeTransition(opacity: fade, child: child);
        },
      ),
    );

    // 상세 화면에서 뒤로 돌아왔을 때 실행됩니다.
    // 선택하지 않은 카드들이 원래 위치로 올라옵니다.
    if (!mounted) return;
    setState(() {
      _selectedCardIndex = null;
      _openingCard = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final displayCardWidth =
        screenWidth < cardWidth + 32 ? screenWidth - 32 : cardWidth;

    // 선택된 카드를 Stack의 가장 마지막에 배치해 다른 카드에 가리지 않게 합니다.
    final cardOrder = List<int>.generate(novelCards.length, (index) => index);
    if (_selectedCardIndex != null) {
      cardOrder.remove(_selectedCardIndex);
      cardOrder.add(_selectedCardIndex!);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '미래의 나에게',
                style: TextStyle(
                  fontSize: 27,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // 카드 개수와 관계없이 목록을 순회하므로 새 카드를 추가해도 자동 배치됩니다.
            SizedBox(
              height: cardHeight +
                  cardSpacing * (novelCards.length - 1) +
                  24,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final index in cardOrder)
                    _buildAnimatedCard(
                      index: index,
                      displayCardWidth: displayCardWidth,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCard({
    required int index,
    required double displayCardWidth,
  }) {
    final isSelected = _selectedCardIndex == index;
    final isAnotherCardSelected = _selectedCardIndex != null && !isSelected;

    return AnimatedPositioned(
      key: ValueKey(novelCards[index].id),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
      left: (MediaQuery.sizeOf(context).width - displayCardWidth) / 2,
      width: displayCardWidth,
      height: cardHeight,
      top: cardSpacing * index + (isAnotherCardSelected ? 280 : 0),
      child: IgnorePointer(
        ignoring: _selectedCardIndex != null,
        child: _WalletCard(
          card: novelCards[index],
          onTap: () => _openCard(index),
        ),
      ),
    );
  }
}

class CardDetailPage extends StatelessWidget {
  final NovelCard card;

  const CardDetailPage({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final displayCardWidth =
        screenWidth < 392 ? screenWidth - 32 : 360.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: Hero(
              tag: 'wallet-${card.id}',
              flightShuttleBuilder: (
                flightContext,
                animation,
                flightDirection,
                fromHeroContext,
                toHeroContext,
              ) {
                return Material(
                  color: Colors.transparent,
                  child: _CardFace(
                    card: card,
                    width: displayCardWidth,
                  ),
                );
              },
              child: _CardFace(
                card: card,
                width: displayCardWidth,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final NovelCard card;
  final VoidCallback onTap;

  const _WalletCard({
    required this.card,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'wallet-${card.id}',
      flightShuttleBuilder: (
        flightContext,
        animation,
        flightDirection,
        fromHeroContext,
        toHeroContext,
      ) {
        return Material(
          color: Colors.transparent,
          child: _CardFace(card: card),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: _CardFace(card: card),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final NovelCard card;
  final double width;

  const _CardFace({
    required this.card,
    this.width = 360,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: card.color,
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.18),
      borderRadius: BorderRadius.circular(25),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: width,
        height: 230,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                card.title,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                card.subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
