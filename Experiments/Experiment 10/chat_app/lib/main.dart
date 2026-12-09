import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/chat_service.dart';
import 'screens/chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ChatService chatService;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    chatService = RealFirestoreChatService();
  } catch (e) {
    debugPrint('Firebase initialization notice: using mock fallback ($e)');
    chatService = MockFirestoreChatService();
  }

  runApp(RealTimeChatApp(chatService: chatService));
}

class RealTimeChatApp extends StatelessWidget {
  final ChatService? chatService;

  const RealTimeChatApp({super.key, this.chatService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Real-Time Chat App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: ChatScreen(chatService: chatService),
    );
  }
}
