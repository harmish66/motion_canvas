import 'package:material_ui/material_ui.dart';
import 'package:motion_canvas/motion_canvas.dart';

import '../models/effect_preset.dart';
import '../widgets/glass_card.dart';

/// Detailed customization screen for palette editing, effect parameters,
/// performance tiers, and resetting to preset defaults.
class CustomizationScreen extends StatefulWidget {
  const CustomizationScreen({
    super.key,
    required this.preset,
    required this.initialConfig,
  });

  final EffectPreset preset;
  final MotionCanvasConfig initialConfig;

  @override
  State<CustomizationScreen> createState() => _CustomizationScreenState();
}

class _CustomizationScreenState extends State<CustomizationScreen> {
  late MotionCanvasConfig _config;

  static const List<Color> _swatchPool = <Color>[
    Color(0xFF0EA5E9),
    Color(0xFF22D3EE),
    Color(0xFF2DD4BF),
    Color(0xFF34D399),
    Color(0xFF3B82F6),
    Color(0xFF6366F1),
    Color(0xFFF97316),
    Color(0xFFF43F5E),
    Color(0xFFFBBF24),
    Color(0xFF0F172A),
  ];

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
  }

  void _toggleColor(Color color) {
    final current = List<Color>.from(_config.colors);
    if (current.contains(color)) {
      if (current.length > 2) {
        current.remove(color);
      }
    } else {
      current.add(color);
    }
    setState(() {
      _config = _config.copyWith(colors: current);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B16),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        foregroundColor: Colors.white,
        title: Text('Customize ${widget.preset.name}'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              setState(() {
                _config = widget.preset.defaultConfig;
              });
            },
            child: const Text(
              'Reset Defaults',
              style: TextStyle(color: Color(0xFF22D3EE)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF2DD4BF),
                foregroundColor: const Color(0xFF070B16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(_config),
              child: const Text(
                'Apply',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 200,
            width: double.infinity,
            child: MotionCanvas(effect: widget.preset.effect, config: _config),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Palette Editor',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tap swatches to add or remove colors (minimum 2).',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _swatchPool.map((color) {
                          final selected = _config.colors.contains(color);
                          return GestureDetector(
                            onTap: () => _toggleColor(color),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.2),
                                  width: selected ? 2.5 : 1,
                                ),
                              ),
                              child: selected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Parameters',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SliderRow(
                        label: 'Opacity',
                        value: _config.opacity,
                        min: 0.1,
                        max: 1.0,
                        onChanged: (v) => setState(
                          () => _config = _config.copyWith(opacity: v),
                        ),
                      ),
                      _SliderRow(
                        label: 'Blur Radius',
                        value: _config.blurRadius,
                        min: 0.0,
                        max: 90.0,
                        onChanged: (v) => setState(
                          () => _config = _config.copyWith(blurRadius: v),
                        ),
                      ),
                      _SliderRow(
                        label: 'Particle Count',
                        value: _config.particleCount.toDouble(),
                        min: 10,
                        max: 100,
                        onChanged: (v) => setState(
                          () => _config = _config.copyWith(
                            particleCount: v.round(),
                          ),
                        ),
                      ),
                      _SliderRow(
                        label: 'Wave Amplitude',
                        value: _config.waveAmplitude,
                        min: 8,
                        max: 80,
                        onChanged: (v) => setState(
                          () => _config = _config.copyWith(waveAmplitude: v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Direction & Performance',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: MotionDirection.values.map((dir) {
                          final active = _config.direction == dir;
                          return ChoiceChip(
                            label: Text(dir.name),
                            selected: active,
                            selectedColor: const Color(0xFF0EA5E9),
                            backgroundColor: const Color(0xFF1E293B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            labelStyle: TextStyle(
                              color: active
                                  ? const Color(0xFF070B16)
                                  : Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            onSelected: (_) => setState(
                              () => _config = _config.copyWith(direction: dir),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: MotionPerformanceMode.values.map((mode) {
                          final active = _config.performanceMode == mode;
                          return ChoiceChip(
                            label: Text('Perf: ${mode.name}'),
                            selected: active,
                            selectedColor: const Color(0xFF2DD4BF),
                            backgroundColor: const Color(0xFF1E293B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            labelStyle: TextStyle(
                              color: active
                                  ? const Color(0xFF070B16)
                                  : Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            onSelected: (_) => setState(
                              () => _config = _config.copyWith(
                                performanceMode: mode,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: const Color(0xFF22D3EE),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            value.toStringAsFixed(1),
            textAlign: TextAlign.right,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          ),
        ),
      ],
    );
  }
}
