import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/category/category_bloc.dart';
import 'blocs/note/note_bloc.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/category/category_screen.dart';
import 'screens/category/category_form_screen.dart';
import 'screens/note/note_screen.dart';
import 'screens/note/note_detail_screen.dart';
import 'screens/note/note_form_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => CategoryBloc()),
        BlocProvider(create: (_) => NoteBloc()),
      ],
      child: MaterialApp(
        title: 'Personal Notes',
        debugShowCheckedModeBanner: false,
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/dashboard': (_) => const DashboardScreen(),
          '/categories': (_) => const CategoryScreen(),
          '/category-form': (_) => const CategoryFormScreen(),
          '/notes': (_) => const NoteScreen(),
          '/note-detail': (_) => const NoteDetailScreen(),
          '/note-form': (_) => const NoteFormScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }
}
