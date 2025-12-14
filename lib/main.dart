import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final savedRespondentId = prefs.getString('respondentId'); // <-- saved ID

  runApp(MyApp(savedRespondentId: savedRespondentId));
}

class MyApp extends StatelessWidget {
  final String? savedRespondentId;
  const MyApp({super.key, this.savedRespondentId});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ResQ Mobile App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
        useMaterial3: true,
      ),
      home: savedRespondentId != null
          ? HomeScreen(respondentId: savedRespondentId!)
          : const LoginScreen(),
    );
  }
}
