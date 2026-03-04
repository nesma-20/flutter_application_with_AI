import 'package:flutter/material.dart';
import 'package:flutter_application_1/screen/FatawaScreen.dart';
import 'package:flutter_application_1/screen/prayer_screen.dart';
import 'package:flutter_application_1/screen/QiblaScreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: Home(), debugShowCheckedModeBanner: false);
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int selectedIndex = 0;

  List<Widget> items = [FatawaScreen(), PrayerScreen(), QiblaScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: items[selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "الفتاوى"),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            label: "الصلاة",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "القبلة"),
        ],

        currentIndex: selectedIndex,
        onTap: (value) => setState(() {
          selectedIndex = value;
        }),
      ),
    );
  }
}
