import 'package:flutter/material.dart';
import 'package:agence_voyage/login_form.dart';
import 'package:agence_voyage/liste_voyage.dart';
import 'package:agence_voyage/ajout_voyage.dart';   
import 'package:agence_voyage/list_voyage_admin.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgenceVoyage App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginForm(),
        '/liste_voyage': (context) => const ListeVoyage(),
        '/admin_voyages': (context) => const ListeVoyageAdmin(),
        '/ajout_voyage': (context) => const AjoutVoyagePage(),
      },
    );
  }
}