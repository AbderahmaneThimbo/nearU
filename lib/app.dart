import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import 'package:near_u/providers/chat_provider.dart';
import 'package:near_u/providers/home_provider.dart';
import 'package:near_u/providers/profile_provider.dart';
import 'package:near_u/providers/theme_provider.dart';
import 'package:near_u/screens/home_screen.dart';
import 'package:near_u/widgets/custom_bottom_bar.dart';
import 'package:provider/provider.dart';
import 'screens/chats_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class NearUApp extends StatelessWidget {
  const NearUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ThemeProvider en premier pour être accessible partout
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        // Stream pour l'authentification
        StreamProvider<fb_auth.User?>(
          create: (_) => fb_auth.FirebaseAuth.instance.authStateChanges(),
          initialData: null,
        ),

        // Autres providers
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'NearU',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode, // Utilise le thème du provider
            debugShowCheckedModeBanner: false,
            home: const _Root(),
          );
        },
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<fb_auth.User?>(
      stream: fb_auth.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (_showSplash ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return const _HomeShell();
      },
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _currentIndex = 1;
  final _screens = const [
    ChatsScreen(),
    HomeScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: context.read<ChatProvider>().getUnreadCount(),
      initialData: 0,
      builder: (context, snapshot) {
        final unreadCount = snapshot.data ?? 0;
        return Scaffold(
          body: _screens[_currentIndex],
          bottomNavigationBar: CustomBottomBar(
            currentIndex: _currentIndex,
            onTap: _onItemTapped,
            badgeCount: unreadCount,
          ),
        );
      },
    );
  }
}
