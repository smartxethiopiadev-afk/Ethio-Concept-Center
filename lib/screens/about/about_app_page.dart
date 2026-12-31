import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutAppPage extends StatelessWidget {
  final bool isDarkMode;
  final String languageCode;

  const AboutAppPage({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
  });

  static const _night = Color(0xFF0B3D2E);
  static const _leaf = Color(0xFF12805C);
  static const _sun = Color(0xFFFFC23C);

  String _t(String en, String am) => languageCode == 'am' ? am : en;

  @override
  Widget build(BuildContext context) {
    final bg = isDarkMode ? const Color(0xFF0E1512) : const Color(0xFFFBF7EE);
    final card = isDarkMode ? const Color(0xFF17221D) : Colors.white;
    final ink = isDarkMode ? Colors.white : const Color(0xFF14231C);
    final soft = isDarkMode ? const Color(0xFF9FB3A8) : const Color(0xFF5E6F66);
    TextStyle font(double size, Color color, [FontWeight w = FontWeight.w500]) =>
        GoogleFonts.notoSansEthiopic(
            fontSize: size, color: color, fontWeight: w, height: 1.55);

    final steps = [
      (
        Icons.play_circle_fill_rounded,
        _t('Watch', 'ይመልከቱ'),
        _t('Video lessons arranged by grade, subject and unit.',
            'በክፍል፣ በትምህርት ዓይነትና በምዕራፍ የተደረደሩ የቪዲዮ ትምህርቶች።')
      ),
      (
        Icons.menu_book_rounded,
        _t('Read', 'ያንብቡ'),
        _t('Short notes you can download and read offline.',
            'አውርደው ያለ ኢንተርኔት የሚያነቧቸው አጫጭር ማስታወሻዎች።')
      ),
      (
        Icons.edit_note_rounded,
        _t('Practice', 'ይለማመዱ'),
        _t('Practice and exam modes that show where you stand.',
            'ያሉበትን ደረጃ የሚያሳዩ የልምምድና የፈተና ጥያቄዎች።')
      ),
      (
        Icons.emoji_events_rounded,
        _t('Succeed', 'ይሳኩ'),
        _t('Prepare for the Grade 12 entrance exam with confidence.',
            'ለ12ኛ ክፍል መግቢያ ፈተና በልበ ሙሉነት ይዘጋጁ።')
      ),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: _night,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_t('About us', 'ስለ እኛ'),
            style: font(17, Colors.white, FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [_night, _leaf],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ethio Concept Center',
                    style: font(13, _sun, FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                    _t('Understand it.\nThen own it.',
                        'መሸምደድ ይብቃ፤\nይረዱት።'),
                    style: font(30, Colors.white, FontWeight.w800)),
                const SizedBox(height: 10),
                Text(
                    _t('Built for Ethiopian students in Grades 9–12. Every lesson starts with the idea, so the exam feels familiar.',
                        'ከ9ኛ እስከ 12ኛ ክፍል ላሉ ኢትዮጵያውያን ተማሪዎች የተሠራ። እያንዳንዱ ትምህርት ከፅንሰ-ሐሳቡ ይጀምራል፤ ፈተናውም አዲስ አይሆንብዎትም።'),
                    style: font(14, const Color(0xFFDCEFE6))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(_t('Your path', 'የመማር ጉዞዎ'),
                style: font(18, ink, FontWeight.w800)),
          ),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: card, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: i.isEven ? _leaf : _sun,
                      child: Icon(steps[i].$1,
                          color: i.isEven ? Colors.white : _night),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${i + 1}. ${steps[i].$2}',
                              style: font(15, ink, FontWeight.w700)),
                          Text(steps[i].$3, style: font(12.5, soft)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                border: Border.all(color: _sun, width: 2),
                borderRadius: BorderRadius.circular(22)),
            child: Text(
                _t('Our promise: clear lessons, honest practice, and a little progress every day. Your effort today opens tomorrow’s door.',
                    'ቃላችን፦ ግልጽ ትምህርት፣ እውነተኛ ልምምድና በየቀኑ ትንሽ ዕድገት። የዛሬ ጥረትዎ የነገውን በር ይከፍታል።'),
                textAlign: TextAlign.center,
                style: font(14, ink, FontWeight.w600)),
          ),
          const SizedBox(height: 18),
          Center(child: Text('Version 1.0.17', style: font(12, soft))),
        ],
      ),
    );
  }
}
