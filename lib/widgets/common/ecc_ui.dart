import 'package:material_ui/material_ui.dart';

/// Shared look for the drawer, payments and receipt screens.
class Ecc {
  static const ink = Color(0xFF0D2353);
  static const inkEnd = Color(0xFF1E40AF);
  static const blue = Color(0xFF2563EB);
  static const gold = Color(0xFFF59E0B);
  static const header = LinearGradient(
    colors: [ink, inkEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static Color paper(bool dark) => dark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
  static Color card(bool dark) => dark ? const Color(0xFF1E293B) : Colors.white;
  static Color line(bool dark) => dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
  static Color text(bool dark) => dark ? Colors.white : const Color(0xFF0F172A);
  static Color muted(bool dark) => dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
}

/// Numbered heading for one step of the receipt form.
class EccStep extends StatelessWidget {
  final int number;
  final String title;
  final bool dark;
  const EccStep(this.number, this.title, {super.key, required this.dark});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 12),
        child: Row(children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: Ecc.blue,
            child: Text('$number',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800, color: Ecc.text(dark))),
          ),
        ]),
      );
}
