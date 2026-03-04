import 'package:flutter/material.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Prayer Timer')),
        // body: PrayerTimer(
        //   apiUrl:
        //       'https://api.aladhan.com/v1/timingsByCity?city=Dhaka&country=Bangladesh&method=2',
        //   city: 'Dhaka',
        //   country: 'Bangladesh',
        //   method: 2,
        //   progressBarSize: 250.0,
        //   progressBarColor: Colors.blue,
        //   progressBarBackgroundColor: Colors.grey[200],
        //   fontColor: Colors.deepPurple,
        //   fontName: 'Hind Siliguri',
        //   containerHeight: '250', // Custom font color
        // ),
      ),
    );
  }
}
