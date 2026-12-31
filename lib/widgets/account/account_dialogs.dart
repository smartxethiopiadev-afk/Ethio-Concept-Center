import 'package:material_ui/material_ui.dart';
import '../../screens/auth/register_student_screen.dart';
import '../../screens/auth/login_student_screen.dart';

class RegisterStudentDialog extends StatelessWidget {
  final bool isDarkMode;
  final String languageCode;
  final int? initialGrade;
  final VoidCallback? onSuccess;

  const RegisterStudentDialog({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
    this.initialGrade,
    this.onSuccess,
  });

  static Future<bool?> show(
    BuildContext context, {
    bool isDarkMode = false,
    String languageCode = 'am',
    int? initialGrade,
    VoidCallback? onSuccess,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (ctx) => RegisterStudentScreen(
          isDarkMode: isDarkMode,
          languageCode: languageCode,
          initialGrade: initialGrade,
          onSuccess: onSuccess,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RegisterStudentScreen(
      isDarkMode: isDarkMode,
      languageCode: languageCode,
      initialGrade: initialGrade,
      onSuccess: onSuccess,
    );
  }
}

class AccountUpgradeDialog extends StatelessWidget {
  final bool isDarkMode;
  final String languageCode;
  final int? initialGrade;
  final String? initialPhone;
  final int initialTabIndex; // Kept for interface backward compatibility
  final VoidCallback? onSuccess;

  const AccountUpgradeDialog({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
    this.initialGrade,
    this.initialPhone,
    this.initialTabIndex = 0,
    this.onSuccess,
  });

  static Future<bool?> show(
    BuildContext context, {
    bool isDarkMode = false,
    String languageCode = 'am',
    int? initialGrade,
    String? initialPhone,
    int initialTabIndex = 0,
    VoidCallback? onSuccess,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (ctx) => LoginStudentScreen(
          isDarkMode: isDarkMode,
          languageCode: languageCode,
          initialGrade: initialGrade,
          initialPhone: initialPhone,
          onSuccess: onSuccess,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoginStudentScreen(
      isDarkMode: isDarkMode,
      languageCode: languageCode,
      initialGrade: initialGrade,
      initialPhone: initialPhone,
      onSuccess: onSuccess,
    );
  }
}
