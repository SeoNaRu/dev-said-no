import 'package:flutter/material.dart';
import 'particle_text_page.dart';

class HomePager extends StatefulWidget {
  const HomePager({super.key});

  @override
  State<HomePager> createState() => _HomePagerState();
}

class _HomePagerState extends State<HomePager> {
  final PageController _controller = PageController();
  int _index = 0;

  final List<Widget> _pages = const [
    ParticleTextPage(),
    _PlaceholderPage(title: 'Next Page'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _controller,
        onPageChanged: (i) => setState(() => _index = i),
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          _controller.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.blur_on_outlined), label: 'Particles'),
          NavigationDestination(icon: Icon(Icons.layers_outlined), label: 'Page 2'),
        ],
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(
        child: Text('Coming soon', style: TextStyle(color: Colors.white, fontSize: 24)),
      ),
    );
  }
}


