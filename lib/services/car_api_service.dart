import 'dart:convert';
import 'dart:io';

import 'package:arac_tanima1/services/api_config.dart';
import 'package:http/http.dart' as http;

import '../models/car_record.dart';

class CarApiService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<CarRecord> predictCar(File imageFile, {int topK = 3}) async {
    final uri = Uri.parse('$baseUrl/predict?top_k=$topK');
    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception(
        'Sunucu hatası (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rawList = data['tahminler'] as List<dynamic>;

    if (rawList.isEmpty) {
      throw Exception('Model herhangi bir tahmin döndürmedi.');
    }

    final predictions = rawList
        .map((e) => CarPrediction.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final best = predictions.first;

    return CarRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      imagePath: imageFile.path,
      gorunenAd: best.gorunenAd,
      guven: best.guven,
      tahminler: predictions,
      tarih: DateTime.now(),
    );
  }
}
