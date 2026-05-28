import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'widgets/simple_toast.dart';
import 'pages/home_page.dart';
import 'pages/pdd_team_page.dart';
import 'pages/publish_page.dart';
import 'pages/messages_page.dart';
import 'pages/profile_page.dart';
import 'pages/detail_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/setting_page.dart';
import 'pages/checkin_page.dart';
import 'pages/guide_page.dart';
import 'pages/support_page.dart';
import 'pages/help_page.dart';
import 'pages/help_detail_page.dart';
import 'pages/help_create_page.dart';
import 'pages/invite_page.dart';
import 'pages/feedback_page.dart';
import 'pages/redeem_page.dart';
import 'pages/lottery_notify_page.dart';
import 'widgets/tab_bar_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  final authService = AuthService();
  await authService.init();
  runApp(
    ChangeNotifierProvider.value(
      value: authService,
      child: const MiemieTuApp(),
    ),
  );
}

class MiemieTuApp extends StatelessWidget {
  const MiemieTuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '咩咩兔',
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      theme: ThemeData(
        primaryColor: const Color(0xFF55BB8A),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1F1F1F),
          elevation: 0.5,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF1F1F1F),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF55BB8A)),
      ),
      home: const MainShell(),
      routes: {
        '/main': (context) => const MainShell(),
        '/detail': (context) => const DetailPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/setting': (context) => const SettingPage(),
        '/publish': (context) => const PublishPage(),
        '/checkin': (context) => const CheckinPage(),
        '/guide': (context) => const GuidePage(),
        '/support': (context) => const SupportPage(),
        '/help': (context) => const HelpPage(),
        '/help-detail': (context) => const HelpDetailPage(),
        '/help-create': (context) => const HelpCreatePage(),
        '/invite': (context) => const InvitePage(),
        '/feedback': (context) => const FeedbackPage(),
        '/redeem': (context) => const RedeemPage(),
        '/lottery-notify': (context) => const LotteryNotifyPage(),
        '/pdd-team': (context) => const PddTeamPage(),
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int _unreadCount = 0;
  bool _showSplash = true;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(onLoadComplete: _onHomeLoaded),
      const PddTeamPage(),
      const PublishPage(),
      const MessagesPage(),
      const ProfilePage(),
    ];
    _loadUnreadCount();
  }

  void _onHomeLoaded() {
    if (_showSplash && mounted) {
      setState(() => _showSplash = false);
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final authService = context.read<AuthService>();
      if (authService.isLoggedIn) {
        final res = await ApiService.get('/messages');
        if (res['code'] == 0 && res['data'] != null) {
          final data = res['data'] as Map<String, dynamic>;
          if (mounted) {
            setState(() {
              _unreadCount = data['unread'] as int? ?? 0;
            });
          }
        }
      }
    } catch (_) {}
  }

  void _onTabChanged(int index) {
    if (index == 3 || index == 4) {
      final authService = context.read<AuthService>();
      if (!authService.isLoggedIn) {
        Navigator.pushNamed(context, '/login');
        return;
      }
    }
    setState(() {
      _currentIndex = index;
    });
    if (index == 3) {
      _loadUnreadCount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: TabBarWidget(
            currentIndex: _currentIndex,
            onTap: _onTabChanged,
            unreadCount: _unreadCount,
          ),
        ),
        if (_showSplash)
          const Positioned.fill(
            child: AppSplashScreen(),
          ),
      ],
    );
  }
}

class AppSplashScreen extends StatefulWidget {
  const AppSplashScreen({super.key});

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _opacityAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _scaleAnim = Tween(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0FFF6), Color(0xFFFFFFFF)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnim.value,
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: child,
                  ),
                );
              },
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF55BB8A).withOpacity(0.2),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/icons/app.png',
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnim.value,
                  child: child,
                );
              },
              child: const Text(
                '咩咩兔',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A1A),
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: 10),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnim.value,
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF55BB8A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  '发现更多优惠',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF55BB8A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const Spacer(flex: 2),
            Padding(
              padding: const EdgeInsets.only(bottom: 48),
              child: Column(
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF55BB8A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '加载中...',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF999999),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}