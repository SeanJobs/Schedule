import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/course.dart';
import 'palette.dart';
import 'picker_sheet.dart';

/// 色相環上的顏色，頭尾相接。
final hueColors = [
  for (var hue = 0; hue <= 360; hue += 30)
    HSVColor.fromAHSV(1, hue % 360, 0.85, 0.95).toColor(),
];

/// 用色相、飽和度、亮度調出任何顏色，取消時回傳 null。
Future<CourseColor?> pickCustomColor(
  BuildContext context,
  CourseColor initial,
) async {
  final color = ValueNotifier(HSVColor.fromColor(initial.seed));
  final done = await showPickerSheet(
    context,
    title: Strings.of(context).customColor,
    child: ValueListenableBuilder(
      valueListenable: color,
      builder: (context, value, _) =>
          _ColorSliders(color: value, onChanged: (c) => color.value = c),
    ),
  );
  return done ? _courseColor(color.value) : null;
}

CourseColor _courseColor(HSVColor color) =>
    CourseColor.custom(color.toColor().toARGB32() & 0xFFFFFF);

class _ColorSliders extends StatelessWidget {
  const _ColorSliders({required this.color, required this.onChanged});

  final HSVColor color;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final preview = _courseColor(color);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 課表上實際看到的樣子。
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: ShapeDecoration(
              color: preview.fill.resolveFrom(context),
              shape: const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            child: Text(
              strings.customColor,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
                color: preview.text.resolveFrom(context),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _GradientSlider(
            label: strings.hue,
            value: color.hue / 360,
            colors: hueColors,
            onChanged: (v) => onChanged(color.withHue((v * 360) % 360)),
          ),
          _GradientSlider(
            label: strings.saturation,
            value: color.saturation,
            colors: [
              color.withSaturation(0).toColor(),
              color.withSaturation(1).toColor(),
            ],
            onChanged: (v) => onChanged(color.withSaturation(v)),
          ),
          _GradientSlider(
            label: strings.brightness,
            value: color.value,
            colors: [
              color.withValue(0).toColor(),
              color.withValue(1).toColor(),
            ],
            onChanged: (v) => onChanged(color.withValue(v)),
          ),
        ],
      ),
    );
  }
}

/// 軌道是漸層色的滑桿。
class _GradientSlider extends StatelessWidget {
  const _GradientSlider({
    required this.label,
    required this.value,
    required this.colors,
    required this.onChanged,
  });

  final String label;

  /// 0 到 1。
  final double value;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  static const _thumb = 28.0;

  @override
  Widget build(BuildContext context) {
    String percent(double v) => '${(v.clamp(0, 1) * 100).round()}%';
    void step(double by) => onChanged((value + by).clamp(0, 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0,
              color: Palette.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
        Semantics(
          container: true,
          slider: true,
          label: label,
          value: percent(value),
          increasedValue: percent(value + 0.05),
          decreasedValue: percent(value - 0.05),
          onIncrease: () => step(0.05),
          onDecrease: () => step(-0.05),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final travel = constraints.maxWidth - _thumb;
              void move(Offset position) =>
                  onChanged(((position.dx - _thumb / 2) / travel).clamp(0, 1));
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: (d) => move(d.localPosition),
                onHorizontalDragUpdate: (d) => move(d.localPosition),
                child: SizedBox(
                  height: 44,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: colors),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(6),
                          ),
                        ),
                      ),
                      Positioned(
                        left: travel * value,
                        child: Container(
                          width: _thumb,
                          height: _thumb,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFFFFF),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x40000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
