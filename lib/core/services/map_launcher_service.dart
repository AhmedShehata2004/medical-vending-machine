import 'package:url_launcher/url_launcher.dart';

class MapLauncherService {
  static Future<bool> openOsmLocation({
    required double latitude,
    required double longitude,
  }) 
  async {
    final osmUrl = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=16/$latitude/$longitude',
    );

    if (await canLaunchUrl(osmUrl)) {
      return await launchUrl(
        osmUrl,
        mode: LaunchMode.externalApplication,
      );
    }
    return false;
  }
}