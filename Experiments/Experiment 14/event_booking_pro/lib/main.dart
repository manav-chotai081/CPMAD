import 'package:flutter/material.dart';
import 'state/event_booking_state.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_hub.dart';

void main() {
  runApp(const EventBookingProApp());
}

class EventBookingProApp extends StatefulWidget {
  final EventBookingState? state;

  const EventBookingProApp({super.key, this.state});

  @override
  State<EventBookingProApp> createState() => _EventBookingProAppState();
}

class _EventBookingProAppState extends State<EventBookingProApp> {
  late EventBookingState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? EventBookingState();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'EventPass Pro',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            useMaterial3: true,
          ),
          home: _state.isLoggedIn
              ? MainNavigationHub(state: _state)
              : LoginScreen(state: _state),
        );
      },
    );
  }
}
