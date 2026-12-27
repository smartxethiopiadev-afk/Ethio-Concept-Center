import 'package:material_ui/material_ui.dart';

/// Shared look for the drawer, payments and receipt screens.
class Ecc {
  static const ink = Color(0xFF0B1F4D);
  static const blue = Color(0xFF2563EB);
  static const gold = Color(0xFFFFB020);
  static Color paper(bool dark) => dark ? const Color(0xFF0A1122) : const Color(0xFFEEF1F8);
  static Color card(bool dark) => dark ? const Color(0xFF16213B) : Colors.white;
  static Color text(bool dark) => dark ? Colors.white : ink;
  static Color muted(bool dark) => dark ? const Color(0xFF9AA8C7) : const Color(0xFF5B6784);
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
            backgroundColor: Ecc.gold,
            child: Text('$number',
                style: const TextStyle(color: Ecc.ink, fontWeight: FontWeight.w900)),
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
