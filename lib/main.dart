import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/home_controller.dart';
import 'controllers/add_feed_controller.dart';
import 'views/login_screen.dart';
import 'views/home_screen.dart';
import 'views/add_feed_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final ThemeData theme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Color(0xFF111111),
    textTheme: TextTheme(bodyText2: TextStyle(color: Colors.white)),
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => HomeController()),
        ChangeNotifierProvider(create: (_) => AddFeedController()),
      ],
      child: MaterialApp(
        title: 'EduCare',
        theme: theme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (_) => LoginScreen(),
          '/home': (_) => HomeScreen(),
          '/add_feed': (_) => AddFeedScreen(),
        },
      ),
    );
  }
}
