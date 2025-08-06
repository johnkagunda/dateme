import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'providers/user_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_list_screen.dart';
import 'theme.dart'; // Custom Tinder-style theme

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDwFKVWxyz15VstR4VZduLh6veIG2LmJe4",
      authDomain: "webtst-65b8e.firebaseapp.com",
      databaseURL: "https://webtst-65b8e-default-rtdb.firebaseio.com",
      projectId: "webtst-65b8e",
      storageBucket: "webtst-65b8e.appspot.com",
      messagingSenderId: "237970429862",
      appId: "1:237970429862:web:9c1fa7dbaaacdb8d14a167",
      measurementId: "G-T2K2XXLP88",
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => UserProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme, // Tinder-style theme
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasData) {
            // User is already logged in
            return const ChatListScreen();
          } else {
            // Not logged in
            return const AuthScreen();
          }
        },
      ),
    );
  }
}
