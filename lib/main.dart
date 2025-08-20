import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import 'providers/auth_provider.dart';
import 'providers/firebase_chat_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/chat/firebase_chat_list_screen.dart';
import 'screens/chat/firebase_chat_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/employee/employee_dashboard_screen.dart';
import 'utils/theme.dart';
import 'services/chat_service.dart';
import 'services/connection_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences
  await SharedPreferences.getInstance();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FirebaseChatProvider()),
        ChangeNotifierProvider(create: (_) => ConnectionService()),
      ],
      child: MaterialApp.router(
        title: 'The Third Wheel Space',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    // Auth routes
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    
    // Main app routes
    GoRoute(
      path: '/chats',
      builder: (context, state) => const FirebaseChatListScreen(),
    ),
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) {
        final chatId = state.pathParameters['chatId']!;
        final extra = state.extra as Map<String, dynamic>?;
        final title = extra?['title'] ?? 'Chat';
        return FirebaseChatScreen(chatRoomId: chatId, chatTitle: title);
      },
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/employee/dashboard',
      builder: (context, state) => const EmployeeDashboardScreen(),
    ),
  ],
  redirect: (context, state) {
    final isLoggedIn = context.read<AuthProvider>().isAuthenticated;
    final isLoginRoute = state.uri.path == '/login' || state.uri.path == '/register';

    if (!isLoggedIn && !isLoginRoute) {
      return '/login';
    }

    if (isLoggedIn && isLoginRoute) {
      final userRole = context.read<AuthProvider>().user?.role;
      if (userRole == 'admin') return '/admin/dashboard';
      if (userRole == 'employee') return '/employee/dashboard';
      return '/chats';
    }

    return null;
  },
);