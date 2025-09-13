import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'routes/app_router.dart';
import 'firebase_options.dart'; // создан FlutterFire CLI
import 'screens/auth/login_screen.dart'; // путь к твоему экрану логина
import 'screens/home/home_screen.dart';  // экран после входа

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "TourHive",
      onGenerateRoute: AppRouter.generateRoute,
      // Проверяем статус пользователя и выбираем стартовый экран
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const HomeScreen(); // если пользователь вошёл
          }
          return const LoginScreen(); // если нет
        },
      ),
    );
  }
}
