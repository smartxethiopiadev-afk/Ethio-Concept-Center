import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/auth/credential_auth_service.dart';
import '../../services/payment/payment_receipt_service.dart';
import '../../services/payment/subscription_service.dart';
import '../../widgets/common/ecc_ui.dart';
import '../../widgets/account/payment_receipt_dialog.dart';
import '../../widgets/account/start_package_section.dart';

/// Receipt Upload & Student Package Upgrade Control Screen.
/// Shows unlocked `students` packages (including Grade 12 Exam Mode), receipt status history,
/// and DB-gated admin verification actions (`students.is_admin = true`).
class PaymentReceiptControlScreen extends StatefulWidget {
  final bool isDarkMode;
  final String languageCode;
  final int defaultGrade;

  const PaymentReceiptControlScreen({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
    this.defaultGrade = 12,
  });

  static Future<void> open(
    BuildContext context, {
    required bool isDarkMode,
    required String languageCode,
    int defaultGrade = 12,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentReceiptControlScreen(
          isDarkMode: isDarkMode,
          languageCode: languageCode,
          defaultGrade: defaultGrade,
        ),
      ),
    );
  }

  @override
  State<PaymentReceiptControlScreen> createState() =>
      _PaymentReceiptControlScreenState();
}

class _PaymentReceiptControlScreenState
    extends State<PaymentReceiptControlScreen> {
  bool _isLoading = true;
  bool _isSyncing = false;
  bool _isAdmin = false;
  String _statusFilter = 'all'; // 'all', 'pending', 'approved', 'rejected'
  List<PaymentSubmissionModel> _submissions = [];

  @override
  void initState() {
    super.initState();
    SubscriptionService.addListener(_onSubscriptionChanged);
    _openPage();
  }

  @override
  void dispose() {
    SubscriptionService.removeListener(_onSubscriptionChanged);
    super.dispose();
  }

  void _onSubscriptionChanged() {
    if (!mounted) return;
    setState(() {});
  }

  /// Shows local data first, then pulls newly approved packages from the server.
  Future<void> _openPage() async {
    await _loadControlState();
    try {
      await SubscriptionService.validateAndSyncWithDatabase();
    } catch (_) {}
    if (mounted) await _loadControlState(silent: true);
  }

  Future<void> _loadControlState({bool silent = false}) async {
    if (mounted && !silent) setState(() => _isLoading = true);

    await SubscriptionService.init();
    final isAdmin = await SubscriptionService.isAdmin();
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phoneNumber');

    List<PaymentSubmissionModel> subs = [];
    if (isAdmin) {
      subs = await PaymentReceiptService.fetchAllSubmissionsForAdmin(
        filterStatus: 'all',
      );
      if (subs.isEmpty) {
        subs = await PaymentReceiptService.getStudentSubmissions(
            filterPhone: phone);
      }
    } else {
      subs = await PaymentReceiptService.getStudentSubmissions(
          filterPhone: phone);
    }

    if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
        _submissions = subs;
        _isLoading = false;
      });
    }
  }

  Future<void> _syncFromDatabase() async {
    if (!mounted || _isSyncing) return;
    setState(() => _isSyncing = true);
    bool failed = false;
    try {
      await SubscriptionService.validateAndSyncWithDatabase();
      await _loadControlState(silent: true);
    } catch (_) {
      failed = true;
    }
    if (mounted) {
      setState(() => _isSyncing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failed
                ? (widget.languageCode == 'am'
                    ? 'ማደስ አልተቻለም። ኢንተርኔትዎን ያረጋግጡ።'
                    : 'Could not refresh. Check your internet connection.')
                : (widget.languageCode == 'am'
                    ? 'ሁኔታው ታድሷል!'
                    : 'Status refreshed!'),
          ),
          backgroundColor:
              failed ? const Color(0xFFEF4444) : const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openReceiptUpload({String? defaultPackage, int? grade}) async {
    if (!await CredentialAuthService.isAuthenticated()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.languageCode == 'am'
              ? 'ደረሰኝ ለመላክ መጀመሪያ ይግቡ (Login)።'
              : 'Please log in before uploading a receipt.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (!mounted) return;
    await PaymentReceiptDialog.show(
      context,
      isDarkMode: widget.isDarkMode,
      languageCode: widget.languageCode,
      defaultGrade: grade ?? widget.defaultGrade,
      defaultPackage: defaultPackage,
      openStatusAfterSubmit: false,
    );
    if (mounted) await _openPage();
  }

  Future<void> _adminUpdateStatus(
    PaymentSubmissionModel sub,
    String newStatus,
  ) async {
    final bool isAm = widget.languageCode == 'am';
    String? note;

    if (newStatus == 'rejected') {
      final ctrl = TextEditingController(
        text: isAm
            ? 'የትራንዛክሽን ቁጥሩ ወይም ደረሰኙ ትክክል አይደለም። እባክዎ እንደገና ይላኩ።'
            : 'Invalid transaction reference or screenshot. Please re-upload.',
      );
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(isAm ? 'ውድቅ ማድረጊያ ምክንያት' : 'Rejection Reason'),
          content: TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(isAm ? 'ሰርዝ' : 'Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isAm ? 'ውድቅ አድርግ' : 'Reject'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      note = ctrl.text.trim();
    } else {
      note = isAm
          ? 'ክፍያዎ ተረጋግጦ የ${sub.grade}ኛ ክፍል ጥቅልዎ በተሳካ ሁኔታ ተከፍቷል!'
          : 'Payment approved and package activated!';
    }

    final ok = await PaymentReceiptService.updateSubmissionStatus(
      submissionId: sub.id,
      newStatus: newStatus,
      adminNotes: note,
      grade: sub.grade,
      packageType: sub.packageType,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (newStatus == 'approved'
                  ? (isAm ? 'ደረሰኙ ጸድቋል፤ ተማሪው ወዲያውኑ አክቲቭ ሆኗል!' : 'Approved & student upgraded!')
                  : (isAm ? 'ደረሰኙ ውድቅ ተደርጓል።' : 'Submission rejected.'))
              : (isAm ? 'ማዘመን አልተሳካም' : 'Update failed'),
        ),
        backgroundColor: ok ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
      ),
    );
    await _loadControlState();
  }

  void _showScreenshotPreview(PaymentSubmissionModel sub) {
    final url = sub.receiptImageUrl ?? '';
    showDialog(
      context: context,
      builder: (ctx) {
        Widget imgWidget;
        if (url.startsWith('data:image')) {
          try {
            final commaIdx = url.indexOf(',');
            final Uint8List bytes = base64Decode(url.substring(commaIdx + 1));
            imgWidget = Image.memory(bytes, fit: BoxFit.contain);
          } catch (_) {
            imgWidget = const Icon(Icons.broken_image_rounded, size: 64);
          }
        } else if (url.startsWith('http')) {
          imgWidget = Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, size: 64),
          );
        } else {
          imgWidget = const Icon(Icons.image_not_supported_rounded, size: 64);
        }

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${sub.studentName} • ${sub.amountPaid.toStringAsFixed(0)} ',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: imgWidget,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatPackageLabel(String pkgId, bool isAm) => pkgId
      .split(',')
      .map((id) => StartPackageSection.packageTitle(
          SubscriptionService.normalizePackageId(id), isAm))
      .join(' + ');

  Color _statusColor(String status) => status == 'approved'
      ? const Color(0xFF0E9F6E)
      : status == 'rejected'
          ? const Color(0xFFE5484D)
          : const Color(0xFFD97E00);

  Widget _counter(String id, String label, bool dark) {
    final selected = _statusFilter == id;
    final count = _submissions.where((x) => x.status.toLowerCase() == id).length;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: selected ? Colors.white : Colors.white12,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            // Tapping the selected box again shows everything.
            onTap: () => setState(() => _statusFilter = selected ? 'all' : id),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(children: [
                Text('$count',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: selected ? _statusColor(id) : Colors.white)),
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Ecc.ink : Colors.white70)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _receiptCard(PaymentSubmissionModel sub, bool dark, bool isAm) {
    final status = sub.status.toLowerCase();
    final color = _statusColor(status);
    final approved = status == 'approved';
    final label = approved
        ? (isAm ? 'ጸድቋል' : 'Approved')
        : status == 'rejected'
            ? (isAm ? 'ውድቅ' : 'Rejected')
            : (isAm ? 'በመጠባበቅ' : 'Pending');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: Ecc.card(dark),
          border: Border.all(color: Ecc.line(dark)),
          borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: color.withValues(alpha: 0.13),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(children: [
            Icon(
                approved
                    ? Icons.check_circle_rounded
                    : status == 'rejected'
                        ? Icons.cancel_rounded
                        : Icons.hourglass_top_rounded,
                size: 18,
                color: color),
            const SizedBox(width: 6),
            Expanded(
                child: Text(label,
                    style: TextStyle(color: color, fontWeight: FontWeight.w900))),
            Text(sub.submittedAt.toString().substring(0, 16),
                style: TextStyle(fontSize: 11.5, color: Ecc.muted(dark))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (sub.amountPaid > 0)
              Text('${sub.amountPaid.toStringAsFixed(0)} ${isAm ? 'ብር' : 'ETB'}',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 24, fontWeight: FontWeight.w900, color: Ecc.text(dark))),
            Text(_formatPackageLabel(sub.packageType, isAm),
                style: TextStyle(fontWeight: FontWeight.w700, color: Ecc.text(dark))),
            const SizedBox(height: 6),
            Text('${sub.studentName}, ${sub.userPhone}\n${sub.transactionRef}',
                style: TextStyle(fontSize: 12, height: 1.5, color: Ecc.muted(dark))),
            if (sub.adminNotes != null && sub.adminNotes!.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Ecc.paper(dark), borderRadius: BorderRadius.circular(12)),
                child: Text(sub.adminNotes!,
                    style: TextStyle(fontSize: 12.5, color: Ecc.text(dark))),
              ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              if (sub.receiptImageUrl != null && sub.receiptImageUrl!.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _showScreenshotPreview(sub),
                  icon: const Icon(Icons.image_rounded, size: 16),
                  label: Text(isAm ? 'ስክሪንሾት እይ' : 'View Receipt'),
                ),
              if (!_isAdmin && !approved)
                TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://t.me/Ethioconcept_centerteam'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: Text(isAm ? 'በቴሌግራም ያውሩን' : 'Chat on Telegram'),
                ),
              if (_isAdmin && !approved)
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0E9F6E)),
                  onPressed: () => _adminUpdateStatus(sub, 'approved'),
                  child: Text(isAm ? 'አጽድቅና ክፈት' : 'Approve & Upgrade'),
                ),
              if (_isAdmin && status != 'rejected')
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFE5484D)),
                  onPressed: () => _adminUpdateStatus(sub, 'rejected'),
                  child: Text(isAm ? 'ውድቅ' : 'Reject'),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAm = widget.languageCode == 'am';
    final bool dark = widget.isDarkMode;
    final visible = _submissions
        .where((x) => _statusFilter == 'all' || x.status.toLowerCase() == _statusFilter)
        .toList();

    return Scaffold(
      backgroundColor: Ecc.paper(dark),
      appBar: AppBar(
        backgroundColor: Ecc.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(gradient: Ecc.header)),
        title: Text(isAm ? 'ክፍያ' : 'Payments',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: isAm ? 'አድስ' : 'Refresh',
            icon: _isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.sync_rounded),
            onPressed: _isSyncing ? null : _syncFromDatabase,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Row(children: [
              _counter('pending', isAm ? 'በመጠባበቅ' : 'Pending', dark),
              _counter('approved', isAm ? 'የጸደቁ' : 'Approved', dark),
              _counter('rejected', isAm ? 'ውድቅ' : 'Rejected', dark),
            ]),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: Ecc.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(56)),
            onPressed: () => _openReceiptUpload(),
            icon: const Icon(Icons.add_a_photo_rounded),
            label: Text(isAm ? 'ደረሰኝ ይላኩ' : 'Upload receipt',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _syncFromDatabase,
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  StartPackageSection(
                    isDarkMode: dark,
                    languageCode: widget.languageCode,
                    readyOnly: true,
                    onChanged: () => _loadControlState(silent: true),
                  ),
                  if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Column(children: [
                        Icon(Icons.receipt_long_outlined, size: 56, color: Ecc.muted(dark)),
                        const SizedBox(height: 10),
                        Text(isAm ? 'ምንም ደረሰኝ የለም' : 'No receipts here yet',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, color: Ecc.text(dark))),
                      ]),
                    )
                  else
                    ...visible.map((x) => _receiptCard(x, dark, isAm)),
                ],
              ),
            ),
    );
  }
}
