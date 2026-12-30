import 'package:flutter/material.dart';
import 'package:laffa_core/laffa_core.dart';

import 'parts.dart';
import 'theme.dart';
import 'said.dart';

/// Asks for an amount in pounds and gives back piastres, or null when the rep changed their mind.
Future<int?> askMoney(
  BuildContext context, {
  required String title,
  int? most,
  String Function(int most)? mostText,
  List<(String, int)> quick = const [],
}) => _ask(context, _Keypad(title: title, money: true, most: most ?? maxMoney, mostText: mostText, quick: quick));

/// Asks for a whole number.
Future<int?> askCount(BuildContext context, {required String title, int? most, String Function(int most)? mostText}) =>
    _ask(context, _Keypad(title: title, money: false, most: most ?? 1000000, mostText: mostText));

Future<int?> _ask(BuildContext context, Widget keypad) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Tint.sheet,
  shape: const RoundedRectangleBorder(),
  builder: (_) => keypad,
);

/// Big keys at the bottom of the screen, where the thumb already is. The phone's
/// own keyboard would cover half the shop's receipt and has small number keys.
class _Keypad extends StatefulWidget {
  const _Keypad({required this.title, required this.money, required this.most, this.mostText, this.quick = const []});

  final String title;
  final bool money;
  final int most;
  final String Function(int most)? mostText;
  final List<(String, int)> quick;

  @override
  State<_Keypad> createState() => _KeypadState();
}

class _KeypadState extends State<_Keypad> {
  var _typed = '';

  int? get _value => widget.money ? parsePounds(_typed) : parseCount(_typed);

  void _press(String key) => setState(() {
    if (key == '<') {
      if (_typed.isNotEmpty) _typed = _typed.substring(0, _typed.length - 1);
      return;
    }
    final next = key == '.' && _typed.isEmpty ? '0.' : '$_typed$key';
    // A key that cannot follow does nothing, such as a second point or a third decimal
    if (next.length <= 11 && (widget.money ? parsePounds(next) : parseCount(next)) != null) _typed = next;
  });

  @override
  Widget build(BuildContext context) {
    final value = _value;
    final tooMuch = value != null && value > widget.most;
    final limit = widget.mostText?.call(widget.most);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              child: Container(
                alignment: Alignment.center,
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Tint.carbon, width: 2))),
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _typed.isEmpty ? '0' : _typed,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 42,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: tooMuch ? Tint.serial : (_typed.isEmpty ? Tint.line : Tint.text),
                    ),
                  ),
                ),
              ),
            ),
            if (limit != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  limit,
                  style: TextStyle(color: tooMuch ? Tint.serial : Tint.soft, fontWeight: tooMuch ? FontWeight.w600 : null),
                ),
              ),
            if (widget.quick.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (label, amount) in widget.quick)
                    IntrinsicWidth(
                      child: BigButton(label, small: true, tone: Tone.white, onTap: () => Navigator.pop(context, amount)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            // Keys keep the order of every phone and calculator, also in Arabic
            Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                children: [
                  for (final row in const [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['.', '0', '<']])
                    Row(
                      children: [
                        for (final key in row)
                          Expanded(child: key == '.' && !widget.money ? const SizedBox() : _Key(key, onPress: _press)),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            BigButton(context.w.ok, onTap: value == null || tooMuch ? null : () => Navigator.pop(context, value)),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.name, {required this.onPress});

  final String name;
  final ValueChanged<String> onPress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(3),
    child: Semantics(
      container: true,
      button: true,
      label: name == '<' ? context.w.clear : name,
      excludeSemantics: true,
      onTap: () => onPress(name),
      child: Material(
        color: Tint.desk,
        borderRadius: corner,
        child: InkWell(
          onTap: () => onPress(name),
          child: SizedBox(
            height: 56,
            child: Center(
              child: name == '<'
                  ? const Icon(Icons.backspace_sharp, color: Tint.text)
                  : Text(
                      name,
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
