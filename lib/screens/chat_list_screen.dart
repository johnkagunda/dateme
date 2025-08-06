import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart'; // Add this import
import '../providers/user_provider.dart';
import '../screens/chat_screen.dart';
import '../screens/bot_screen.dart';
import '../models/user_model.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<UserModel> _matches = [];
  bool _isLoading = true;
  bool _showGuide = false;
  bool _guideCompleted = false;
  bool _showLoadingAnimation = true; // New state for loading animation
  int _guideStep = 0;
  final List<String> _guideMessages = [
    "👋 Hi there! I'm Harmony, your matchmaking guide!",
    "I see you're new here. Let me show you around!",
    "Tap the 💬 AI matchmaker to find your perfect matches!",
    "The AI will ask you a few questions to understand you better",
    "Then it will find people who share your interests!",
    "Ready to get started? Let's go! 👇",
  ];

  @override
  void initState() {
    super.initState();
    _startLoadingSequence();
  }

  Future<void> _startLoadingSequence() async {
    // Show loading animation for 5 seconds
    await Future.delayed(const Duration(seconds: 5));

    if (mounted) {
      setState(() {
        _showLoadingAnimation = false;
      });
    }

    // Then check if first time user and load matches
    await _checkFirstTimeUser();
    await _loadMatches();
  }

  Future<void> _checkFirstTimeUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstTime = prefs.getBool('first_time') ?? true;

    if (isFirstTime && mounted) {
      setState(() {
        _showGuide = true;
      });
      await prefs.setBool('first_time', false);
    }
  }

  Future<void> _loadMatches() async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;

      final matchesQuery = await _firestore
          .collection('matches')
          .where('users', arrayContains: currentUserId)
          .get();

      final matchedUserIds = matchesQuery.docs
          .expand((doc) => (doc.data()['users'] as List).cast<String>())
          .where((id) => id != currentUserId)
          .toSet()
          .toList();

      if (matchedUserIds.isNotEmpty) {
        final usersQuery = await _firestore
            .collection('users')
            .where(FieldPath.documentId, whereIn: matchedUserIds)
            .get();

        if (mounted) {
          setState(() {
            _matches = usersQuery.docs
                .map((doc) => UserModel.fromFirestore(doc))
                .toList();
            _isLoading = false;
          });
        }
      } else if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading matches: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _nextGuideStep() {
    if (_guideStep < _guideMessages.length - 1) {
      setState(() {
        _guideStep++;
      });
    } else {
      setState(() {
        _guideCompleted = true;
      });
    }
  }

  void _skipGuide() {
    setState(() {
      _guideCompleted = true;
      _showGuide = false;
    });
  }

  // ... (keep existing _nextGuideStep and _skipGuide methods)

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final currentUser = userProvider.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: Stack(
        children: [
          // Loading Animation (shows for first 5 seconds)
          if (_showLoadingAnimation)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    'assets/animations/love is blind.json', // Path to your animation
                    width: 300,
                    height: 300,
                    fit: BoxFit.cover,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Finding your perfect matches...',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),

          // Main Content (shows after loading)
          if (!_showLoadingAnimation) ...[
            ListView(
              children: [
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.smart_toy)),
                  title: const Text('💬 AI matchmaker'),
                  subtitle: const Text('Find your best match!'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BotScreen()),
                    );
                  },
                ),
                const Divider(),
                if (_matches.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No matches yet. Chat with MatchBot to find people!',
                    ),
                  )
                else
                  ..._matches.map(
                    (match) => ListTile(
                      leading: CircleAvatar(
                        child: Text(match.name[0].toUpperCase()),
                      ),
                      title: Text(match.name),
                      subtitle: Text('${match.age} years old'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              currentUserId: _auth.currentUser!.uid,
                              receiverId: match.uid,
                              receiverEmail: match.email,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(currentUser?.displayName ?? 'Guest'),
                  subtitle: const Text("You're logged in"),
                ),
              ],
            ),

            // Guide overlay
            if (_showGuide && !_guideCompleted)
              Container(
                color: Colors.black54,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircleAvatar(
                                radius: 40,
                                child: Icon(Icons.smart_toy, size: 40),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _guideMessages[_guideStep],
                                style: const TextStyle(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: _skipGuide,
                                    child: const Text('Skip'),
                                  ),
                                  ElevatedButton(
                                    onPressed: _nextGuideStep,
                                    child: Text(
                                      _guideStep == _guideMessages.length - 1
                                          ? 'Got it!'
                                          : 'Next',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_guideStep == _guideMessages.length - 1)
                      Positioned(
                        bottom: 100,
                        left: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            _skipGuide();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BotScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.symmetric(horizontal: 40),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                '👉 Tap here to start matching!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
