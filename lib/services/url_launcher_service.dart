import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherService {
  static String sahibindenUrl(String carName) =>
      'https://www.sahibinden.com/kelime-ile-arama?query_text=${Uri.encodeComponent(carName)}';

  static String arabamUrl(String carName) =>
      'https://www.arabam.com/ikinci-el?searchText=${Uri.encodeComponent(carName)}';

  static String youtubeUrl(String carName) =>
      'https://www.youtube.com/results?search_query=${Uri.encodeComponent('$carName test sürüşü inceleme')}';

  static Future<void> openExternalUrl(
    BuildContext context,
    String urlString,
  ) async {
    final uri = Uri.parse(urlString);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }
}
