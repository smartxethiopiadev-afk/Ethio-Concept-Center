import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/content/content_support_service.dart';
import '../../widgets/common/ecc_ui.dart';

const String _kAppVersion = 'v1.0.17 (17)';
const String _kSupportTelegramUrl = 'https://t.me/Ethioconcept_centerteam';

/// Dedicated full-screen Developer Profile & Direct Contact page.

class DeveloperProfilePage extends StatefulWidget {
  final bool isDarkMode;
  final String languageCode;

  const DeveloperProfilePage({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
  });

  @override
  State<DeveloperProfilePage> createState() => _DeveloperProfilePageState();
}

class _DeveloperProfilePageState extends State<DeveloperProfilePage> {
  static const String _developerName = 'Habtamu Yifiru';
  static const String _developerPhone = '0980684388';
  static const String _developerTelegramHandle = '@HabIT_Dev';
  static const String _developerTelegramUrl = 'https://t.me/HabIT_Dev';
  static const String _developerEmail = 'habtamu.yifiru.official@gmail.com';

  Future<void> _copyValue(String value, String labelAm, String labelEn) async {
    final isAm = widget.languageCode == 'am';
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAm ? '$labelAm ተቀድቷል፡ $value' : '$labelEn copied: $value',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAm = widget.languageCode == 'am';
    final Color card = widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final Color text = widget.isDarkMode ? Colors.white : const Color(0xFF0F172A);
    Widget tile(IconData icon, String title, String value, VoidCallback onTap, {VoidCallback? onLongPress}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: card,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              leading: Icon(icon, color: const Color(0xFF2563EB)),
              title: Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: text)),
              subtitle: Text(value, style: const TextStyle(color: Color(0xFF7C8AA0))),
              trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF7C8AA0)),
              onTap: onTap,
              onLongPress: onLongPress,
            ),
          ),
        );
    return Scaffold(
      backgroundColor: Ecc.paper(widget.isDarkMode),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: BackButton(color: text)),
      body: SafeArea(top: false, child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Ecc.ink, Ecc.inkEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const CircleAvatar(radius: 46, backgroundColor: Colors.white, child: Text('HY', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF2563EB)))),
                const SizedBox(height: 14),
                const Text(_developerName, textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 4),
                Text(isAm ? 'የአፑ ገንቢ' : 'App Developer', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 26),
          tile(Icons.call_rounded, isAm ? 'ደውል' : 'Call', _developerPhone,
              () => ContactService.callSupport(context, phone: _developerPhone, isAmharic: isAm),
              onLongPress: () => _copyValue(_developerPhone, 'ስልክ', 'Phone')),
          tile(Icons.send_rounded, 'Telegram', _developerTelegramHandle,
              () => ContactService.openTelegram(context, customUrl: _developerTelegramUrl, isAmharic: isAm)),
          tile(Icons.mail_rounded, isAm ? 'ኢሜይል' : 'Email', _developerEmail,
              () => ContactService.emailSupport(context, email: _developerEmail, isAmharic: isAm),
              onLongPress: () => _copyValue(_developerEmail, 'ኢሜይል', 'Email')),
        ],
      )),
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  final bool isDarkMode;
  final String languageCode;

  const PrivacyPolicyPage({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
  });

  static const String _policyUrl =
      'https://smartxethiopiadev-afk.github.io/ethio-concept-center-privacy/';

  Future<void> _openOnlinePolicy(BuildContext context) async {
    final uri = Uri.parse(_policyUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageCode == 'am'
                  ? 'የመስመር ላይ የግላዊነት መመሪያውን መክፈት አልተቻለም።'
                  : 'Unable to open online privacy policy link.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAm = languageCode == 'am';
    final bool isLight = !isDarkMode;
    final Color bgColor =
        isLight ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final Color cardBg = isLight ? Colors.white : const Color(0xFF1E293B);
    final Color textColor = isLight ? const Color(0xFF0F172A) : Colors.white;
    final Color subColor =
        isLight ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
    final Color borderColor =
        isLight ? const Color(0xFFE2E8F0) : const Color(0xFF334155);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isAm ? 'የግላዊነት መመሪያ (Privacy Policy)' : 'Privacy Policy',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: borderColor, height: 1),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF5C7FB8),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.privacy_tip_rounded,
                            color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isAm
                                ? 'የግላዊነት እና የመረጃ ጥበቃ መመሪያ'
                                : 'Privacy & Student Data Policy',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAm
                          ? 'ይህ የግላዊነት መመሪያ መተግበሪያችን የተማሪዎችን መረጃ እንዴት እንደሚሰበስብ፣ እንደሚጠብቅ እና ለትምህርታዊ አገልግሎት ብቻ እንደሚጠቀምበት በግልጽ ያብራራል።'
                          : 'This policy explains clearly what limited student information this learning app collects, how it is protected, and how you control your data.',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 12.2,
                        color: Colors.white.withValues(alpha: 0.92),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _InfoSectionCard(
                icon: Icons.verified_user_rounded,
                iconColor: const Color(0xFF0284C7),
                title: isAm
                    ? '1. የምንሰበስበው መረጃ (Information We Collect)'
                    : '1. Information We Collect',
                body: isAm
                    ? 'መተግበሪያው ለትምህርት አገልግሎት እና ለመለያዎ ደህንነት አስፈላጊ የሆኑ መሰረታዊ መረጃዎችን ብቻ ይጠይቃል፦\n• ሙሉ ስም (Full Name)\n• የስልክ ቁጥር (ለመለያ መግቢያ እና ለፓኬጅ ማረጋገጫ)\n• የክፍል ደረጃ እና ዘርፍ (Grade 9-12, Natural/Social)\n• የመሣሪያ መለያ (Single-device session ለመጠበቅ ብቻ)\n\nከዚህ ውጭ ቦታ (GPS Location)፣ የግል ፎቶዎች፣ የስልክ ማውጫ (Contacts) ወይም የባንክ ሚስጥር ቁጥር በፍጹም አንሰበስብም።'
                    : 'We collect only the minimum student information necessary to operate your learning account:\n• Full Name (to personalize your profile and progress report)\n• Phone Number (to sign in and link verified course packages)\n• Grade Level & Stream (to load the right curriculum content)\n• Active Device Session Token (strictly for single-device account protection)\n\nWe never collect GPS location, contact lists, background audio, or banking passwords.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.lock_rounded,
                iconColor: const Color(0xFF4F46E5),
                title: isAm
                    ? '2. የይለፍ ቃል እና የክፍለ-ጊዜ ጥበቃ'
                    : '2. Password & Session Security',
                body: isAm
                    ? 'የሚመርጡት የይለፍ ቃል በዳታቤዝ ውስጥ በCryptographic Salt እና SHA-256 ተመስጥሮ (Hashed) ይቀመጣል፤ በጽሑፍ መልክ (Plain Text) አይቀመጥም። እንዲሁም አንድ መለያ በአንድ ጊዜ በአንድ ስልክ ላይ ብቻ እንዲከፈት የSession Lock ጥበቃ ተዘጋጅቷል።'
                    : 'Your account password is protected using cryptographic salting and SHA-256 hashing on our server and is never stored in readable plain text. Single-device session locking ensures unauthorized devices cannot access your active premium subscription.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.receipt_long_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: isAm
                    ? '3. የክፍያ ደረሰኝ እና ማረጋገጫ'
                    : '3. Payment Receipts & Verification',
                body: isAm
                    ? 'ፕሪሚየም ፓኬጅ ለመክፈት የምትልኩት የባንክ ወይም የቴሌብር ደረሰኝ ምስል እና የትራንዛክሽን መረጃ የሚያገለግለው የክፍያዎን ትክክለኛነት ለማረጋገጥ ብቻ ነው። ያልተመዘገቡ እንግዶች (Guest Users) የማንኛውንም ተማሪ የክፍያ ደረሰኝ መረጃ ማየትም ሆነ ማውጣት አይችሉም።'
                    : 'Payment receipt screenshots and transaction references are used strictly by administrators to verify and unlock your requested study package. Guest users cannot query, fetch, or view payment receipt records from the database.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.devices_rounded,
                iconColor: const Color(0xFF059669),
                title: isAm
                    ? '4. የስልክ ማከማቻ እና Offline ይዘት'
                    : '4. Local Device Storage & Offline Privacy',
                body: isAm
                    ? 'የወረዱ አጫጭር ማስታወሻዎች (PDFs)፣ የልምምድ ጥያቄዎች እና የመማሪያ እድገት መረጃዎች በስልክዎ የመተግበሪያ ማከማቻ ውስጥ በጥንቃቄ ይቀመጣሉ። የተማሪ መረጃ ለሦስተኛ ወገን ማስታወቂያ ሰጪዎች (Third-Party Advertisers) በፍጹም አይሸጥም ወይም አይተላለፍም።'
                    : 'Downloaded short notes, quiz practice sets, and video thumbnails are cached inside protected app storage for offline study. We do not sell, rent, or share student data with third-party ad networks or data brokers.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.play_circle_outline_rounded,
                iconColor: const Color(0xFFDC2626),
                title: isAm
                    ? '5. የቪዲዮ ትምህርቶች እና የውጭ አገናኞች'
                    : '5. Streaming Media & External Content',
                body: isAm
                    ? 'አንዳንድ የትምህርት ቪዲዮዎች በመተግበሪያው ውስጥ በተከተተ ማጫወቻ (Streaming) ይታያሉ፤ የቅጂ መብትን ለመጠበቅ የYouTube ቪዲዮዎች እንዳይወርዱ (Streaming Only) ሆነው ተገድበዋል።'
                    : 'Curriculum streaming videos play safely inside the built-in player. To respect educational content rights, embedded YouTube streams are streaming-only and disabled from offline downloading.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.manage_accounts_rounded,
                iconColor: const Color(0xFFD97706),
                title: isAm
                    ? '6. የተማሪ መብቶች እና መለያ መዝጋት'
                    : '6. Student Rights, Logout & Data Control',
                body: isAm
                    ? 'በማንኛውም ጊዜ ከመለያዎ መውጣት (Log Out) ወይም የስልክዎን የመተግበሪያ ማከማቻ (Clear Storage) ማጽዳት ይችላሉ። ከወጡ በኋላ የነበረው የፕሪሚየም ክፍለ-ጊዜ ወዲያውኑ ይቋረጣል። መረጃዎን ለማስተካከል ወይም ለማጥፋት የውስጥ የድጋፍ ገጽን መጠቀም ይችላሉ።'
                    : 'You may sign out at any time from the Account tab or Menu Drawer. Logging out or clearing app storage automatically revokes your active premium package session on that device. You can request account updates or deletion through Feedback & Reports.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.support_agent_rounded,
                iconColor: const Color(0xFF0284C7),
                title: isAm
                    ? '7. የመመሪያ ጥያቄዎች እና መገናኛ'
                    : '7. Privacy Contact & Policy Updates',
                body: isAm
                    ? 'ስለዚህ የግላዊነት መመሪያ ማንኛውም ጥያቄ ካለዎት በመተግበሪያው ውስጥ ያለውን "Feedback & Reports" ገጽ በመጠቀም በቀጥታ መጠየቅ ይችላሉ።'
                    : 'If you have any questions about this Privacy Policy or how your data is handled, reach out directly through the in-app Feedback & Reports page.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openOnlinePolicy(context),
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: Text(
                    isAm ? 'ሙሉውን መመሪያ በድረገጽ ክፈት' : 'Open Full Online Policy',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0284C7),
                    side: BorderSide(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dedicated full-screen Terms & Policies page for Navigation Drawer.
class TermsPoliciesPage extends StatelessWidget {
  final bool isDarkMode;
  final String languageCode;

  const TermsPoliciesPage({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAm = languageCode == 'am';
    final bool isLight = !isDarkMode;
    final Color bgColor =
        isLight ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final Color cardBg = isLight ? Colors.white : const Color(0xFF1E293B);
    final Color textColor = isLight ? const Color(0xFF0F172A) : Colors.white;
    final Color subColor =
        isLight ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
    final Color borderColor =
        isLight ? const Color(0xFFE2E8F0) : const Color(0xFF334155);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isAm ? 'ህግጋት እና ደንቦች' : 'Terms & Policies',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: borderColor, height: 1),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoSectionCard(
                icon: Icons.sell_rounded,
                iconColor: const Color(0xFF0891B2),
                title: isAm
                    ? '1. ፓኬጆች፣ ክፍል እና የአገልግሎት ጊዜ'
                    : '1. Plans, Grade & Access Period',
                body: isAm
                    ? '• ፓኬጅ የሚከፍተው በክፍያ ጊዜ የመረጡትን ክፍል ብቻ ነው፤ ሌሎች ክፍሎችን አይከፍትም።\n• ሳምንታዊ 7 ቀን፣ ወርሃዊ 30 ቀን፣ ዓመታዊ 365 ቀን ነው።\n• አገልግሎቱ በደረሰኝ ማረጋገጫ ከተከፈተ ጀምሮ እስከ ማብቂያ ቀን ድረስ ይቆያል።\n• እድሳት በእጅ ነው፤ በራስ-ሰር ገንዘብ አይቆረጥም።'
                    : '• A plan unlocks only the grade you chose when paying, never other grades.\n• Weekly is 7 days, monthly 30 days, yearly 365 days.\n• Access runs from the day your payment is confirmed until the expiry date.\n• Renewal is manual. You are never charged automatically.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.phonelink_lock_rounded,
                iconColor: const Color(0xFF2563EB),
                title: isAm
                    ? '2. የአንድ ስልክ መለያ ፈቃድ'
                    : '2. Single-Device Account License',
                body: isAm
                    ? 'የተመዘገበ የተማሪ መለያ በአንድ ስልክ ላይ ብቻ ለግል ጥናት ያገለግላል። በሌላ ስልክ ለመግባት መጀመሪያ ከቀድሞው ስልክ መውጣት (Log Out) ያስፈልጋል። ከወጡ ወይም የመተግበሪያ ማከማቻ ካጸዱ ክፍለ-ጊዜዎ ወዲያውኑ ይዘጋል።'
                    : 'Each registered student account is licensed for personal study on one active device at a time. To move to another phone, sign out from your previous device first. Logging out or clearing app storage automatically revokes the active premium session.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.copyright_rounded,
                iconColor: const Color(0xFF059669),
                title: isAm
                    ? '3. የትምህርት ይዘት አጠቃቀም እና የቅጂ መብት'
                    : '3. Educational Content & Copyright',
                body: isAm
                    ? 'በመተግበሪያው ውስጥ ያሉ አጫጭር ማስታወሻዎች፣ የልምምድ ጥያቄዎች፣ የመግቢያ ፈተናዎች እና የቪዲዮ ትምህርቶች ለግል ትምህርት ብቻ የተዘጋጁ ናቸው። ያለ ፈቃድ ማባዛት፣ መቅዳት ወይም ለንግድ ማሰራጨት የተከለከለ ነው።'
                    : 'All short notes, practice questions, entrance exam sets, and video lessons are provided strictly for personal study. Unauthorized redistribution, screen-recording for resale, or commercial sharing is prohibited.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.fact_check_rounded,
                iconColor: const Color(0xFFD97706),
                title: isAm
                    ? '4. የክፍያ ደረሰኝ መላኪያ እና ማረጋገጫ'
                    : '4. Payment Verification & Activation',
                body: isAm
                    ? 'የክፍያ ደረሰኝ ከመላክዎ በፊት የተማሪ መለያ መመዝገብ እና መግባት ግዴታ ነው። የተላኩ ደረሰኞች በትክክለኛነታቸው ተፈትሸው የመረጡት የትምህርት ፓኬጅ ይከፈታል። የተሳሳተ ወይም የውሸት ደረሰኝ መላክ መለያን ሊያዘጋ ይችላል።'
                    : 'Students must register and log in before submitting a payment receipt. Submitted receipts are reviewed to confirm transaction authenticity before activating your selected package. Submitting altered or duplicate receipts may lead to account suspension.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.rule_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: isAm
                    ? '5. የተገቢ አጠቃቀም ደንቦች'
                    : '5. Fair Use & Community Standards',
                body: isAm
                    ? 'የጥያቄ ስህተት ሪፖርት እና አስተያየት (Feedback) ሲልኩ ግልጽ እና አክባሪ ቋንቋ መጠቀም ይጠበቅብዎታል። የመተግበሪያውን ስርዓት ለማዛባት መሞከር በጥብቅ የተከለከለ ነው።'
                    : 'When using Feedback & Issue Reports, please keep descriptions respectful and focused on improving educational accuracy. Attempts to bypass paywalls or tamper with stored sessions are strictly prohibited.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 12),
              _InfoSectionCard(
                icon: Icons.contact_support_rounded,
                iconColor: const Color(0xFF0284C7),
                title: isAm
                    ? '6. ድጋፍ እና የደንበኞች አገልግሎት'
                    : '6. Technical Support & Inquiries',
                body: isAm
                    ? 'ለማንኛውም የቴክኒክ ድጋፍ፣ የክፍያ ጥያቄ ወይም የፓኬጅ እገዛ በመተግበሪያው ውስጥ ያለውን "Feedback & Reports" ገጽ ይጠቀሙ።'
                    : 'For technical support, account recovery, or package assistance, reach out through the in-app Feedback & Reports page.',
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                subColor: subColor,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subColor;

  const _InfoSectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 13,
              color: subColor,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
