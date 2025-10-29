import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/LoginScreen.dart';
import 'screens/RegisterScreen.dart';
import 'screens/ClienteHomeScreen.dart';
import 'screens/AdminHomeScreen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Obtiene el rol guardado para redirigir automáticamente
  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role'); // 'empresa' o 'cliente'
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcommerceApp',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FutureBuilder<String?>(
        future: getUserRole(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final role = snapshot.data;
          if (role == null) return LoginScreen();
          if (role.toLowerCase() == 'empresa') return AdminHomeScreen();
          return ClienteHomeScreen();
        },
      ),
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/clienteHome': (context) => ClienteHomeScreen(),
        '/adminHome': (context) => AdminHomeScreen(),
      },
    );
  }
}
