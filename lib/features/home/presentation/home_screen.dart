import 'package:sosunhas/features/home/presentation/contacts_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sosunhas/features/emergency/presentation/panic_button_screen.dart';
import 'package:sosunhas/features/chat/presentation/chat_screen.dart';
import 'package:sosunhas/features/history/presentation/history_screen.dart';
import 'package:sosunhas/features/profile/presentation/profile_screen.dart';
import 'package:sosunhas/features/notifications/presentation/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Atualize aqui para passar o callback para HomeTab
  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      HomeTab(
        onProfileTap: () => _onItemTapped(3), // Troca para aba do perfil
      ),
      const ChatScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Histórico',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  // Função para trocar de aba
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}

// HomeTab exibe a tela inicial, pede permissão e mostra appBar custom e botão de pânico
class HomeTab extends StatefulWidget {
  final VoidCallback? onProfileTap; // Adicione este campo

  const HomeTab({super.key, this.onProfileTap}); // Inclua no construtor

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String? _displayName;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _askLocationPermission();
  }

  // Carrega o nome do usuário para exibir no appBar customizado
  Future<void> _loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    String displayName = user?.email ?? 'Usuária';

    if (user != null) {
      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
      if (doc.exists) {
        // Ajuste conforme o campo correto do seu documento, geralmente 'name'
        final data = doc.data();
        if (data != null && data.containsKey('name')) {
          displayName = data['name'] ?? displayName;
        }
      }
    }

    setState(() {
      _displayName = displayName;
    });
  }

  // Solicita permissão de localização ao abrir a home
  Future<void> _askLocationPermission() async {
    await Permission.locationWhenInUse.request();
    // Se quiser, adicione aqui Permission.microphone.request();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // AppBar personalizado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.pink[50],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Saudação à esquerda
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Olá, ${_displayName ?? ''}!',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Como está se sentindo hoje?',
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                // Notificação (círculo)
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(right: 10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications,
                      color: Colors.pink,
                      size: 26,
                    ),
                  ),
                ),
                // Perfil (círculo)
                GestureDetector(
                  onTap: () {
                    // Agora troca a aba, em vez de navegar para nova tela
                    if (widget.onProfileTap != null) {
                      widget.onProfileTap!();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.purple,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Espaço abaixo do appBar
          const SizedBox(height: 32),
          // Botão de pânico centralizado, como no protótipo
          const Expanded(child: PanicButtonScreen()),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ContactsScreen()),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 16, color: Colors.pink),
                      children: [
                        const TextSpan(
                          text:
                              "Deseja encontrar mais manicures que te ajudem? ",
                        ),
                        TextSpan(
                          text: "Clique aqui",
                          style: TextStyle(
                            color: Colors.pink[70],
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
