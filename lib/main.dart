import 'package:flutter/material.dart';
import 'package:kanggoro/dashboard/dashboard_view.dart';
import 'package:kanggoro/kangoroo%20words/kangooro_words_view.dart';
import 'package:kanggoro/math%20game/math_game_view.dart';
import 'package:kanggoro/pouch%20packer/pouch_packer_view.dart';
import 'package:kanggoro/sort%20puzzle/sort_puzzle.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
      ),debugShowCheckedModeBanner: false,
      home: DashboardScreen()
    );
  }
}