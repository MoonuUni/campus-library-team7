import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'account/profile_screen.dart';
import 'account/user_management_screen.dart';
import 'books/search_screen.dart';
import 'desk/librarian_desk_screen.dart';
import 'loans/my_loans_screen.dart';
import 'reservations/my_reservations_screen.dart';

/// Bottom navigation after sign-in. Readers and librarians get different tabs.
class HomeShell extends StatefulWidget {
  final UserModel user;

  const HomeShell({super.key, required this.user});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The role changed while the app is open: the tabs are different now.
    if (oldWidget.user.role != widget.user.role) _index = 0;
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final tabs = <(IconData, String, Widget)>[
      (Icons.search, 'Tra cứu', SearchScreen(user: user)),
      if (user.isAdmin) ...[
        (Icons.assignment, 'Quầy', const LibrarianDeskScreen()),
        (Icons.groups, 'Độc giả', UserManagementScreen(currentUid: user.id)),
      ] else ...[
        (Icons.bookmark, 'Giữ sách', MyReservationsScreen(uid: user.id)),
        (Icons.menu_book, 'Đang mượn', MyLoansScreen(uid: user.id)),
      ],
      (Icons.person, 'Hồ sơ', ProfileScreen(uid: user.id)),
    ];

    return Scaffold(
      // Each tab has its own Scaffold and AppBar. IndexedStack keeps their
      // state. If two tabs have a FloatingActionButton, give each a heroTag.
      body: IndexedStack(
        index: _index,
        children: [for (final (_, _, screen) in tabs) screen],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          for (final (icon, label, _) in tabs)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
