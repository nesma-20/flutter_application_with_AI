import 'dart:convert';
import 'package:http/http.dart' as http;

// Future<double> fetchQiblahAngle(double latitude, double longitude) async {
//   final url = Uri.parse(
//     'https://api.mawaqit.com/qiblah?lat=$latitude&lng=$longitude',
//   );
//   final response = await http.get(url);

//   if (response.statusCode == 200) {
//     final data = jsonDecode(response.body);
//     return data['qiblah']?.toDouble() ?? 0.0;
//   } else {
//     throw Exception('خطأ في السيرفر');
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;

Future<double> fetchQiblahAngle(double latitude, double longitude) async {
  final url = Uri.parse(
    'https://api.mawaqit.com/qiblah?lat=$latitude&lng=$longitude',
  );
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['qiblah']?.toDouble() ?? 0.0;
  } else {
    throw Exception('خطأ في السيرفر');
  }
}
