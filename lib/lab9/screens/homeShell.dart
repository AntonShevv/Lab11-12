import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/appState.dart';
import '../widgets.dart';
import 'discoverScreen.dart';
import 'favoritesScreen.dart';
import 'managePostsScreen.dart';
import 'postFormScreen.dart';
import 'profileScreen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DiscoverScreen(onOpenProfile: () => _select(4)),
      const FavoritesScreen(),
      const SizedBox.shrink(),
      const ManagePostsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: (value) {
          if (value == 2) {
            _openAddPost();
            return;
          }
          setState(() => _index = value);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle, size: 40, color: Colors.deepOrange),
            label: '',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.tune), label: 'Manage'),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _select(int index) {
    if (!mounted) return;
    setState(() => _index = index);
  }

  void _openAddPost() {
    if (!context.read<AppState>().canManagePosts) {
      showAppSnack(context, 'Добавлять посты может только администратор');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PostFormScreen()),
    );
  }
}
