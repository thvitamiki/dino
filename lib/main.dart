import 'package:flutter/material.dart';
import 'game_widget.dart';

//mssv:24103089 le thuan
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: SafeArea(child: GameWidget())),
    ),
  );
}
