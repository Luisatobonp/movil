import 'package:url_launcher/url_launcher.dart';

class WompiService {
  WompiService._();
  static final WompiService instance = WompiService._();

  /// Reemplaza este enlace por tu Payment Link real de Wompi
  ///
  /// Ejemplo Wompi: https://checkout.wompi.co/p/ENLACE_DE_TU_COMERCIO
  final Uri _checkoutUrl = Uri.parse(
    'https://checkout.wompi.co/p/ENLACE_DE_TU_COMERCIO',
  );

  Future<bool> openCheckout() async {
    return launchUrl(
      _checkoutUrl,
      mode: LaunchMode.externalApplication,
    );
  }
}
