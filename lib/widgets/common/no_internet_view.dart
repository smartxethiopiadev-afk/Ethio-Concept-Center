import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'ecc_ui.dart';

/// Shown when content cannot load because the phone is offline.
class NoInternetView extends StatelessWidget {
  final bool isDarkMode;
  final String languageCode;
  final VoidCallback onRetry;

  const NoInternetView({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final am = languageCode == 'am';
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 56, color: Ecc.gold),
            const SizedBox(height: 16),
            Text(
              am ? 'የኢንተርኔት ግንኙነት የለም' : 'No internet connection',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Ecc.text(isDarkMode),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              am
                  ? 'ዳታ ወይም Wi-Fi ያብሩና እንደገና ይሞክሩ። ያወረዱትን ያለ ኢንተርኔት መጠቀም ይችላሉ።'
                  : 'Turn on data or Wi-Fi and try again. Anything you downloaded still works offline.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.5, color: Ecc.muted(isDarkMode)),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Ecc.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(180, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(am ? 'እንደገና ሞክር' : 'Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
