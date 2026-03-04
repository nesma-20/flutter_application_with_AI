import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart'
    show QiblahDirection, FlutterQiblah;

class QiblahCompassWidget extends StatelessWidget {
  const QiblahCompassWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final qiblahDirection = snapshot.data!;

        return Center(
          child: Transform.rotate(
            angle: (qiblahDirection.qiblah * (3.1415926535 / 180) * -1),
            child: Image.asset('assets/compass.png', width: 250),
          ),
        );
      },
    );
  }
}
