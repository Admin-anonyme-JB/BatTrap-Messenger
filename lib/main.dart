import 'package:flutter/material.dart';

void main() {
  runApp(const BatTrapApp());
}

class BatTrapApp extends StatelessWidget {
  const BatTrapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BatTrap Messenger',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1687FF),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final pages = const [
    ConversationsPage(),
    NearbyPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: pages[selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF101725),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.radar),
            label: 'À proximité',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF1677E8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.bolt,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'BATTRAP',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              const Icon(Icons.wifi_off, color: Colors.greenAccent),
              const SizedBox(width: 7),
              const Text(
                'OFFLINE',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 38),
          const Text(
            'Messages',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tes conversations, sans Internet.',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF111C2D),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF20344F)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.bluetooth_searching,
                  color: Color(0xFF379AFF),
                  size: 35,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Connecte-toi à proximité',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Trouve des appareils BatTrap autour de toi.',
                  style: TextStyle(color: Colors.grey[400]),
                ),
                const SizedBox(height: 17),
                const Text(
                  'Ouvre l’onglet À proximité pour commencer.',
                  style: TextStyle(color: Color(0xFF379AFF)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'CONVERSATIONS',
            style: TextStyle(
              color: Colors.grey,
              letterSpacing: 1.5,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.forum_outlined,
                    size: 55,
                    color: Colors.grey[700],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Aucune conversation',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tes messages apparaîtront ici.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NearbyPage extends StatelessWidget {
  const NearbyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.radar,
              size: 85,
              color: Color(0xFF379AFF),
            ),
            const SizedBox(height: 25),
            const Text(
              'Appareils à proximité',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'La découverte Bluetooth et Wi-Fi sera '
              'implémentée dans une prochaine version.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_circle_outlined, size: 90),
          SizedBox(height: 20),
          Text(
            'Mon profil',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text('Configuration du profil à venir.'),
        ],
      ),
    );
  }
}
