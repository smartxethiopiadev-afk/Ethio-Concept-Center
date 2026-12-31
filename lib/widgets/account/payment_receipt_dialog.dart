import '../common/ecc_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../screens/payment/payment_receipt_control_screen.dart';
import '../../services/auth/credential_auth_service.dart';
import '../../services/payment/payment_receipt_service.dart';
import '../../services/payment/subscription_service.dart';
import '../../services/content/video_service.dart';
import 'account_dialogs.dart';
import 'start_package_section.dart';

class PaymentReceiptDialog extends StatefulWidget {
  final bool isDarkMode;
  final String languageCode;
  final int defaultGrade;
  final String? defaultPackage;
  final bool openStatusAfterSubmit;

  const PaymentReceiptDialog({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
    this.defaultGrade = 9,
    this.defaultPackage,
    this.openStatusAfterSubmit = true,
  });

  static Future<bool?> show(
    BuildContext context, {
    required bool isDarkMode,
    required String languageCode,
    int defaultGrade = 9,
    String? defaultPackage,
    bool openStatusAfterSubmit = true,
  }) async {
    final bool isAuth = await CredentialAuthService.isAuthenticated();
    if (!isAuth) {
      if (!context.mounted) {
        return false;
      }
      final isAm = languageCode == 'am';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAm
                ? 'ደረሰኝ ከመላክዎ በፊት እባክዎ መጀመሪያ በመለያዎ ይግቡ (Login)።'
                : 'Please sign in (Login) before uploading a receipt.',
          ),
          backgroundColor: const Color(0xFF0284C7),
          behavior: SnackBarBehavior.floating,
        ),
      );
      final loginOk = await AccountUpgradeDialog.show(
        context,
        isDarkMode: isDarkMode,
        languageCode: languageCode,
        initialGrade: defaultGrade,
      );
      if (loginOk != true || !context.mounted) {
        return false;
      }
    }

    if (!context.mounted) {
      return false;
    }
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PaymentReceiptDialog(
          isDarkMode: isDarkMode,
          languageCode: languageCode,
          defaultGrade: defaultGrade,
          defaultPackage: defaultPackage,
          openStatusAfterSubmit: openStatusAfterSubmit,
        ),
      ),
    );
  }

  @override
  State<PaymentReceiptDialog> createState() => _PaymentReceiptDialogState();
}

class _PaymentReceiptDialogState extends State<PaymentReceiptDialog> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();

  // Nothing is chosen automatically: the student picks everything.
  String? _packageType; // full | subject | note | quiz | entrance
  final Set<int> _grades = {};
  final Map<int, Set<String>> _subjects = {};
  final Set<String> _streams = {};
  int? _durationMinutes;
  final _amountController = TextEditingController();

  static const String _allSubjects = 'all';

  Uint8List? _selectedImageBytes;
  String? _selectedFileName;
  bool _isUploading = false;
  String? _errorMessage;

  static const String supportTelegramUsername = '@Ethioconcept_centerteam';
  static const String supportTelegramUrl =
      'https://t.me/Ethioconcept_centerteam';

  static const String _amharicReviewExplanation =
      'ደረሰኝዎ በቀጥታ ወደ Telegram የድጋፍ ቡድናችን ይላካል። ቡድናችን ደረሰኝዎን አጣርቶ ከ3 እስከ 12 ሰዓታት ባለው ጊዜ ውስጥ ያጸድቀዋል (Approve ያደርጋል)። ከጸደቀ በኋላ በ "ክፍያ እና ፓኬጅ" ገጽ ላይ "🚀 Start Your Package" የሚለውን ቁልፍ ሲጫኑ ሰዓቱ መቁጠር ይጀምራል። ከ12 ሰዓት በላይ ከቆየ በቴሌግራም @Ethioconcept_centerteam ያውሩን።';

  static const String _englishReviewExplanation =
      'Your receipt is sent straight to our Telegram support team. Once verified (usually 3–12 hours), tap "🚀 Start Your Package" whenever you are ready to begin your timer. Contact @Ethioconcept_centerteam if it takes longer than 12 hours.';

  @override
  void initState() {
    super.initState();
    _loadSavedUserData();
  }

  Future<void> _loadSavedUserData() async {
    final isAuth = await CredentialAuthService.isAuthenticated();
    if (!isAuth) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final cached = await CredentialAuthService.getCachedCredentials();
    final phone = (cached['phoneNumber']?.isNotEmpty ?? false)
        ? cached['phoneNumber']!
        : (prefs.getString('student_phone') ??
            prefs.getString('registered_phone') ??
            prefs.getString('user_phoneNumber') ??
            '');
    final name = (cached['fullName']?.isNotEmpty ?? false)
        ? cached['fullName']!
        : (prefs.getString('student_full_name') ??
            prefs.getString('student_name') ??
            prefs.getString('user_fullName') ??
            prefs.getString('user_name') ??
            '');
    if (mounted) {
      setState(() {
        if (phone.isNotEmpty) {
          _phoneController.text = phone;
        }
        if (name.isNotEmpty) {
          _nameController.text = name;
        }
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file =
          await PaymentReceiptService.pickReceiptImage(source: source);
      if (file != null) {
        final bytes = await file.readAsBytes();
        if (mounted) {
          setState(() {
            _selectedImageBytes = bytes;
            _selectedFileName = file.name;
            _errorMessage = null;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        final isAm = widget.languageCode == 'am';
        setState(() {
          _errorMessage = isAm
              ? 'ስክሪንሾት መምረጥ አልተቻለም፡ $e'
              : 'Could not pick screenshot: $e';
        });
      }
    }
  }

  Future<void> _openTelegramSupport() async {
    final Uri uri = Uri.parse(supportTelegramUrl);
    bool launched = false;
    try {
      if (await canLaunchUrl(uri)) {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      launched = false;
    }

    if (!launched) {
      await Clipboard.setData(
        const ClipboardData(text: supportTelegramUsername),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Telegram username copied: $supportTelegramUsername'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _submitReceipt() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final isAm = widget.languageCode == 'am';
    if (_selectedImageBytes == null) {
      setState(() {
        _errorMessage = isAm
            ? 'እባክዎ የደረሰኝ ስክሪንሾት ፎቶ ይጫኑ (Upload screenshot)'
            : 'Please select a receipt screenshot image';
      });
      return;
    }

    final packages = _selectedPackageIds();
    final amount = _parseAmount(_amountController.text);
    final missing = _packageType == null
        ? (isAm ? 'የፓኬጅ አይነት ይምረጡ።' : 'Choose a package type.')
        : packages.isEmpty
            ? (isAm
                ? 'ክፍል / ትምህርት ይምረጡ (ለእያንዳንዱ ክፍል)።'
                : 'Choose the grades / subjects (for every grade).')
            : _durationMinutes == null
                ? (isAm ? 'ጊዜ ይምረጡ (ሳምንት፣ ወር ወይም ዓመት)።' : 'Choose a duration.')
                : amount == null
                    ? (isAm ? 'የከፈሉትን ብር ያስገቡ።' : 'Enter the amount you paid.')
                    : null;
    if (missing != null) {
      setState(() => _errorMessage = missing);
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    String phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      final cached = await CredentialAuthService.getCachedCredentials();
      phone = (cached['phoneNumber'] ?? '').trim();
    }
    final name = _nameController.text.trim();

    final result = await PaymentReceiptService.submitPaymentReceipt(
      userPhone: phone,
      studentName: name.isNotEmpty ? name : 'Student ($phone)',
      grade: _packageType == 'entrance'
          ? 12
          : (_grades.toList()..sort()).first,
      packageType: packages.join(','),
      durationMinutes: _durationMinutes!,
      paymentMethod: 'telegram_receipt',
      transactionRef: 'REC_${DateTime.now().millisecondsSinceEpoch}',
      amountPaid: amount!,
      imageBytes: _selectedImageBytes,
      fileExtension: _selectedFileName?.split('.').last ?? 'jpg',
    );

    if (!mounted) {
      return;
    }
    setState(() => _isUploading = false);

    if (result.success && result.submission != null) {
      await _showSuccessDialog(result.submission!);
      if (!mounted) return;
      // Status lives in one place only: the Payments page.
      if (widget.openStatusAfterSubmit) {
        Navigator.of(context).pushReplacement<void, bool>(
          MaterialPageRoute(
            builder: (_) => PaymentReceiptControlScreen(
              isDarkMode: widget.isDarkMode,
              languageCode: widget.languageCode,
              defaultGrade: widget.defaultGrade,
            ),
          ),
          result: true,
        );
      } else {
        Navigator.of(context).pop(true);
      }
    } else {
      setState(() {
        _errorMessage = result.message;
      });
    }
  }

  Future<void> _showSuccessDialog(PaymentSubmissionModel submission) {
    final isAm = widget.languageCode == 'am';
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor:
            widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(22),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF10B981),
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isAm
                  ? 'ደረሰኝዎ በተሳካ ሁኔታ ወደ Telegram ተልኳል!'
                  : 'Receipt Sent to Support Successfully!',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color:
                    widget.isDarkMode ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    color: Color(0xFFF59E0B),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isAm
                        ? 'በመጠባበቅ ላይ (ከ3–12 ሰዓት)'
                        : 'Pending Review (3–12 hrs)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isAm ? _amharicReviewExplanation : _englishReviewExplanation,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: widget.isDarkMode
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _openTelegramSupport,
              icon: const Icon(
                Icons.send_rounded,
                size: 16,
                color: Color(0xFF0284C7),
              ),
              label: Text(
                isAm
                    ? 'በቴሌግራም ያውሩን: $supportTelegramUsername'
                    : 'Chat on Telegram: $supportTelegramUsername',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0284C7),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isAm ? 'እሺ (ገባኝ)' : 'OK, Got It',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double? _parseAmount(String raw) {
    final value = double.tryParse(raw.trim().replaceAll(',', ''));
    return (value != null && value.isFinite && value > 0) ? value : null;
  }

  /// Package IDs of the current choice; empty while the choice is incomplete.
  List<String> _selectedPackageIds() {
    final type = _packageType;
    if (type == null) return const [];
    if (type == 'entrance') {
      if (_streams.isEmpty) return const [];
      return _streams.length == 2
          ? const ['pkg_exam_12']
          : ['pkg_exam_12_${_streams.first}'];
    }
    final grades = _grades.toList()..sort();
    final List<String> ids = [];
    for (final g in grades) {
      if (type == 'full') {
        ids.add('pkg_grade_$g');
        continue;
      }
      final chosen = _subjects[g] ?? const <String>{};
      // Every chosen grade needs its own subject choice.
      if (chosen.isEmpty) return const [];
      final suffix = type == 'subject' ? '' : '_$type';
      for (final subject in chosen) {
        ids.add(subject == _allSubjects
            ? 'pkg_grade_$g$suffix'
            : '${SubscriptionService.getSubjectPackageId(g, subject)}$suffix');
      }
    }
    return ids;
  }

  /// A tappable field that opens a bottom sheet of options.
  Widget _selectBox<T>({
    required String label,
    required IconData icon,
    required Map<T, String> options,
    required Set<T> selected,
    required ValueChanged<T> onPick,
    bool multi = false,
  }) {
    final isDark = widget.isDarkMode;
    final isAm = widget.languageCode == 'am';
    final text = isDark ? Colors.white : const Color(0xFF0F172A);
    final muted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const blue = Color(0xFF2563EB);
    final value = options.entries
        .where((e) => selected.contains(e.key))
        .map((e) => e.value)
        .join(', ');

    Future<void> openSheet() => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, refresh) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: text)),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final e in options.entries)
                          ListTile(
                            title: Text(e.value, style: TextStyle(color: text)),
                            trailing: Icon(
                              selected.contains(e.key)
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              color: selected.contains(e.key) ? blue : muted,
                            ),
                            onTap: () {
                              setState(() {
                                onPick(e.key);
                                _errorMessage = null;
                              });
                              if (multi) {
                                refresh(() {});
                              } else {
                                Navigator.pop(ctx);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                  if (multi)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: blue,
                            minimumSize: const Size.fromHeight(50)),
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(isAm ? 'ጨርሻለሁ' : 'Done'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _isUploading ? null : openSheet,
        child: InputDecorator(
          isEmpty: value.isEmpty,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: muted),
            prefixIcon: Icon(icon, color: blue),
            suffixIcon: Icon(Icons.expand_more_rounded, color: muted),
            filled: true,
            fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: value.isNotEmpty
                    ? blue
                    : (isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0)),
              ),
            ),
          ),
          child: value.isEmpty
              ? null
              : Text(value,
                  style: TextStyle(color: text, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildPackagePicker(bool isDark, bool isAm, Color textColor) {
    final type = _packageType;
    final needsSubjects =
        type == 'subject' || type == 'note' || type == 'quiz';
    final grades = _grades.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _selectBox<String>(
          label: isAm ? 'የፓኬጅ አይነት' : 'Package type',
          icon: Icons.workspace_premium_rounded,
          options: {
            'full': isAm ? 'ሙሉ ክፍል' : 'Full Grade',
            'subject': isAm ? 'በትምህርት' : 'By Subject',
            'note': 'Short Notes',
            'quiz': 'Quiz',
            'entrance': isAm ? '12ኛ ኢንትራንስ' : 'G12 Entrance',
          },
          selected: {if (type != null) type},
          onPick: (key) {
            if (_packageType == key) return;
            _packageType = key;
            _grades.clear();
            _subjects.clear();
            _streams.clear();
          },
        ),
        if (type == 'entrance')
          _selectBox<String>(
            label: 'Stream',
            icon: Icons.alt_route_rounded,
            multi: true,
            options: const {'natural': 'Natural', 'social': 'Social'},
            selected: _streams,
            onPick: (st) {
              if (!_streams.remove(st)) _streams.add(st);
            },
          )
        else if (type != null)
          _selectBox<int>(
            label: isAm ? 'ክፍል' : 'Grade',
            icon: Icons.school_rounded,
            multi: true,
            options: {
              for (final g in const [9, 10, 11, 12])
                g: isAm ? '$gኛ ክፍል' : 'Grade $g',
            },
            selected: _grades,
            onPick: (g) {
              if (!_grades.remove(g)) {
                _grades.add(g);
              } else {
                _subjects.remove(g);
              }
            },
          ),
        if (needsSubjects)
          for (final g in grades)
            _selectBox<String>(
              label: isAm ? '$gኛ ክፍል ትምህርት' : 'Grade $g subjects',
              icon: Icons.menu_book_rounded,
              multi: true,
              options: {
                if (type != 'subject')
                  _allSubjects: isAm ? 'ሁሉም ትምህርት' : 'All subjects',
                for (final subject in VideoService.getSubjectsForGrade(g))
                  subject: subject,
              },
              selected: _subjects.putIfAbsent(g, () => <String>{}),
              onPick: (subject) {
                final set = _subjects.putIfAbsent(g, () => <String>{});
                if (subject == _allSubjects) {
                  final had = set.contains(_allSubjects);
                  set.clear();
                  if (!had) set.add(_allSubjects);
                } else {
                  set.remove(_allSubjects);
                  if (!set.remove(subject)) set.add(subject);
                }
              },
            ),
        _selectBox<int>(
          label: isAm ? 'ለምን ያህል ጊዜ' : 'Duration',
          icon: Icons.schedule_rounded,
          options: {
            10080: isAm ? 'ለሳምንት' : '1 Week',
            43200: isAm ? 'ለወር' : '1 Month',
            525600: isAm ? 'ለዓመት' : '1 Year',
          },
          selected: {if (_durationMinutes != null) _durationMinutes!},
          onPick: (d) => _durationMinutes = d,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.isDarkMode;
    final bool isAm = widget.languageCode == 'am';
    final Color bgColor =
        Ecc.paper(isDark);
    final Color textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color subColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Ecc.ink,
        flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(gradient: Ecc.header)),
        title: Text(
          isAm ? 'ደረሰኝ ይላኩ' : 'Send your receipt',
          style: GoogleFonts.plusJakartaSans(
              fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _buildUploadForm(
                isDark, isAm, textColor, subColor, borderColor),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadForm(
    bool isDark,
    bool isAm,
    Color textColor,
    Color subColor,
    Color borderColor,
  ) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            EccStep(1, isAm ? 'ፓኬጅዎን ይምረጡ' : 'Choose your package', dark: isDark),
            TextFormField(
              controller: _nameController,
              style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
              decoration: InputDecoration(
                labelText: isAm ? 'የተማሪ ሙሉ ስም *' : 'Student full name *',
                prefixIcon: const Icon(Icons.person_rounded, color: Ecc.blue),
                filled: true,
                fillColor: Ecc.card(isDark),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? (isAm ? 'የተማሪ ስም ያስፈልጋል' : 'Student name is required')
                  : null,
            ),
            const SizedBox(height: 12),
            _buildPackagePicker(isDark, isAm, textColor),
            EccStep(2, isAm ? 'የደረሰኙን ፎቶ ያያይዙ *' : 'Attach your receipt photo *', dark: isDark),
            InkWell(
              onTap: _showImageSourcePicker,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Ecc.card(isDark),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedImageBytes != null
                        ? const Color(0xFF10B981)
                        : const Color(0xFF2563EB).withValues(alpha: 0.45),
                    width: 1.4,
                  ),
                ),
                child: _selectedImageBytes != null
                    ? Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              _selectedImageBytes!,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedFileName ??
                                      'receipt_screenshot.jpg',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: textColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isAm
                                      ? 'ፎቶው ተመርጧል (ለመቀየር ይንኩ)'
                                      : 'Image selected (tap to change)',
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF10B981),
                            size: 22,
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          const Icon(
                            Icons.add_photo_alternate_rounded,
                            color: Color(0xFF2563EB),
                            size: 32,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isAm
                                ? 'የደረሰኝ ፎቶ እዚህ ይጫኑ'
                                : 'Tap to Upload Receipt Screenshot',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: textColor,
                            ),
                          ),
                          Text(
                            isAm
                                ? 'ከጋለሪ (Gallery) ወይም ካሜራ'
                                : 'From Gallery or Camera',
                            style: TextStyle(fontSize: 10.5, color: subColor),
                          ),
                        ],
                      ),
              ),
            ),
            EccStep(3, isAm ? 'የከፈሉትን ብር ያስገቡ' : 'Enter the amount you paid', dark: isDark),
            
            TextFormField(
              controller: _amountController,
              onChanged: (_) => setState(() => _errorMessage = null),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
              decoration: InputDecoration(
                labelText:
                    isAm ? 'የከፈሉት ብር መጠን *' : 'Amount paid (Birr) *',
                prefixIcon: const Icon(
                  Icons.payments_rounded,
                  color: Ecc.blue,
                ),
                suffixText: isAm ? 'ብር' : 'ETB',
                filled: true,
                fillColor: Ecc.card(isDark),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              validator: (v) => _parseAmount(v ?? '') == null
                  ? (isAm ? 'የከፈሉትን ብር ያስገቡ' : 'Enter the amount you paid')
                  : null,
            ),
            // The error is repeated here, next to the button the user tapped.
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            if (_selectedPackageIds().isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color:
                          const Color(0xFF10B981).withValues(alpha: 0.4)),
                ),
                child: Text(
                  [
                    isAm ? '🧾 የመረጡት' : '🧾 Your order',
                    for (final id in _selectedPackageIds())
                      '• ${StartPackageSection.packageTitle(id, isAm)}',
                    if (_durationMinutes != null)
                      '⏳ ${SubscriptionService.formatDurationMinutes(_durationMinutes!, languageCode: widget.languageCode)}',
                    if (_parseAmount(_amountController.text) != null)
                      '💵 ${_amountController.text.trim()} ${isAm ? 'ብር' : 'ETB'}',
                  ].join('\n'),
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.7,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Material(
              color: Ecc.card(isDark),
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                shape: const Border(),
                leading: const Icon(Icons.schedule_rounded, color: Ecc.blue),
                title: Text(isAm ? 'ማረጋገጫ ከ3–12 ሰዓት ይወስዳል' : 'Review takes 3–12 hours',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textColor)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [
                  Text(isAm ? _amharicReviewExplanation : _englishReviewExplanation,
                      style: TextStyle(fontSize: 12.5, height: 1.5, color: textColor)),
                  TextButton.icon(
                    onPressed: _openTelegramSupport,
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: const Text(supportTelegramUsername),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _submitReceipt,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Ecc.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: _isUploading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isAm ? 'በመላክ ላይ...' : 'Sending...',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        isAm ? 'ደረሰኙን ላክ' : 'Submit Receipt',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  
  
  void _showImageSourcePicker() {
    final isAm = widget.languageCode == 'am';
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: Color(0xFF2563EB),
              ),
              title: Text(
                isAm ? 'ከጋለሪ ምረጥ (Gallery)' : 'Choose from Gallery',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: Color(0xFF10B981),
              ),
              title: Text(
                isAm ? 'በካሜራ አንሳ (Camera)' : 'Take Photo with Camera',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}





  
  
  