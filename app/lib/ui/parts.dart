import 'package:flutter/material.dart';
import 'package:laffa_core/laffa_core.dart';

import 'theme.dart';
import 'said.dart';

/// Pounds and piastres in two columns with a red line between them, the way a
/// paper receipt is printed.
class MoneyText extends StatelessWidget {
  const MoneyText(this.piastres, {super.key, this.size = 17, this.color = Tint.text, this.weight = FontWeight.w600});

  final int piastres;
  final double size;
  final Color color;
  final FontWeight weight;

  static const _evenDigits = [FontFeature.tabularFigures()];

  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(size);
    return Semantics(
      label: '${formatPounds(piastres)} ${context.w.pounds}',
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${piastres < 0 ? '−' : ''}${poundsPart(piastres)}',
                  style: TextStyle(fontSize: size, height: 1.2, fontWeight: weight, color: color, fontFeatures: _evenDigits),
                ),
                Container(
                  width: 1,
                  height: scaled,
                  color: Tint.serial,
                  margin: EdgeInsets.symmetric(horizontal: scaled * .2),
                ),
                Text(
                  piastresPart(piastres),
                  style: TextStyle(fontSize: size * .78, height: 1.2, fontWeight: weight, color: color, fontFeatures: _evenDigits),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// True when the letters are so big that things beside each other should go under each other.
bool bigLetters(BuildContext context) => MediaQuery.textScalerOf(context).scale(10) > 14;

/// Amounts under each other, with their red lines in one line, in Arabic too.
class MoneyColumn extends StatelessWidget {
  const MoneyColumn({super.key, required this.child, this.width = 104});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: bigLetters(context) ? 0 : MediaQuery.textScalerOf(context).scale(width)),
    child: Align(alignment: Alignment.centerRight, widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// The red printed number.
class Serial extends StatelessWidget {
  const Serial(this.number, {super.key, this.size = 18});

  final String number;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    number,
    textDirection: TextDirection.ltr,
    maxLines: 1,
    style: TextStyle(fontFamily: serialFont, fontWeight: FontWeight.w700, fontSize: size, height: 1.2, color: Tint.serial),
  );
}

/// Titles and buttons are big already. Past this size their words would break in the middle.
Widget _notTooBig(Widget child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child);

enum Tone { carbon, white, pink }

/// A button for a thumb: tall, flat and full of its colour.
class BigButton extends StatelessWidget {
  const BigButton(this.label, {super.key, required this.onTap, this.icon, this.tone = Tone.carbon, this.small = false});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Tone tone;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    final (back, front) = switch (tone) {
      Tone.carbon => (Tint.carbon, Colors.white),
      Tone.white => (Tint.sheet, Tint.carbon),
      Tone.pink => (Tint.pink, Tint.plum),
    };
    return Semantics(
      container: true,
      button: true,
      enabled: !off,
      child: Material(
        color: off ? Tint.line : back,
        shape: RoundedRectangleBorder(
          borderRadius: corner,
          side: tone == Tone.white && !off ? const BorderSide(color: Tint.carbon, width: 1.5) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: small ? 48 : 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, color: off ? Tint.text : front, size: 22), const SizedBox(width: 8)],
                  Flexible(
                    child: _notTooBig(
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: small ? 16 : 19,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: off ? Tint.text : front,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A screen: a carbon-blue cover on top, paper under it, and what the thumb needs at the bottom.
class LaffaPage extends StatelessWidget {
  const LaffaPage({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.bottom,
    this.canGoBack = true,
  });

  final String title;
  final Widget? subtitle;
  final Widget? trailing;
  final Widget child;
  final Widget? bottom;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Cover(title: title, subtitle: subtitle, trailing: trailing, canGoBack: canGoBack),
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: true, removeBottom: bottom != null, child: child),
        ),
        if (bottom != null)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Tint.sheet,
              border: Border(top: BorderSide(color: Tint.carbon, width: 2)),
            ),
            child: SafeArea(top: false, minimum: const EdgeInsets.all(12), child: bottom!),
          ),
      ],
    ),
  );
}

class Cover extends StatelessWidget {
  const Cover({super.key, required this.title, this.subtitle, this.trailing, this.canGoBack = false});

  final String title;
  final Widget? subtitle;
  final Widget? trailing;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) => Material(
    color: Tint.carbon,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(canGoBack ? 4 : 16, 6, 8, 8),
        child: Row(
          children: [
            if (canGoBack)
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: context.w.back,
                color: Colors.white,
                iconSize: 28,
                icon: const Icon(Icons.arrow_back_sharp),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: _notTooBig(
                      Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: signFont, fontSize: 25, height: 1.25, color: Colors.white),
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    DefaultTextStyle.merge(
                      style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.3),
                      child: subtitle!,
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ),
  );
}

/// Paper with a ruled frame.
class Paper extends StatelessWidget {
  const Paper({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.color = Tint.sheet});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(color: color, border: Border.all(color: Tint.line)),
    padding: padding,
    child: child,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
    child: Row(
      children: [
        Expanded(child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium))),
        ?trailing,
      ],
    ),
  );
}

/// A name on one side and an amount on the other, over a ruled line.
class SumRow extends StatelessWidget {
  const SumRow(this.name, this.value, {super.key, this.strong = false, this.color = Tint.text});

  final String name;
  final int value;
  final bool strong;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      name,
      style: TextStyle(fontSize: strong ? 18 : 16, fontWeight: strong ? FontWeight.w600 : FontWeight.w400, color: color),
    );
    final amount = MoneyText(value, size: strong ? 22 : 17, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      // With big letters a long name and a long amount do not fit beside each other
      child: bigLetters(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [title, Align(alignment: AlignmentDirectional.centerEnd, child: amount)],
            )
          : Row(
              children: [Expanded(child: title), const SizedBox(width: 12), MoneyColumn(child: amount)],
            ),
    );
  }
}

/// Yellow: read this before you go on.
class Warning extends StatelessWidget {
  const Warning(this.text, {super.key, this.detail});

  final String text;
  final String? detail;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      color: Tint.yellow,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_sharp, color: Tint.brown, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: const TextStyle(color: Tint.brown, fontWeight: FontWeight.w600)),
                if (detail != null) Text(detail!, style: const TextStyle(color: Tint.brown)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// What a list says when it has nothing to show.
class Nothing extends StatelessWidget {
  const Nothing(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
    child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, color: Tint.soft)),
  );
}

/// Two or three choices side by side, one of them taken.
class Choice<T> extends StatelessWidget {
  const Choice({super.key, required this.options, required this.chosen, required this.onChoose});

  final List<(T, String)> options;
  final T chosen;
  final ValueChanged<T> onChoose;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (value, label) in options)
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              selected: value == chosen,
              inMutuallyExclusiveGroup: true,
              child: Material(
                color: value == chosen ? Tint.carbon : Tint.sheet,
                shape: const RoundedRectangleBorder(side: BorderSide(color: Tint.carbon, width: 1.5)),
                child: InkWell(
                  onTap: () => onChoose(value),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 50),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: _notTooBig(
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                          color: value == chosen ? Colors.white : Tint.carbon,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
