import 'package:flutter/material.dart';
import '../state/event_booking_state.dart';
import 'event_catalog_screen.dart';
import 'my_tickets_screen.dart';
import 'dashboard_screen.dart';

class MainNavigationHub extends StatefulWidget {
  final EventBookingState state;

  const MainNavigationHub({super.key, required this.state});

  @override
  State<MainNavigationHub> createState() => _MainNavigationHubState();
}

class _MainNavigationHubState extends State<MainNavigationHub> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      EventCatalogScreen(state: widget.state),
      MyTicketsScreen(state: widget.state),
      DashboardScreen(state: widget.state),
    ];

    final titles = [
      'Featured Campus Events',
      'My E-Tickets',
      'User Analytics & Dashboard',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            key: const Key('app_logout_btn'),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => widget.state.logout(),
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.indigo,
        onTap: (idx) => setState(() => _currentIndex = idx),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.event),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'My Tickets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}

