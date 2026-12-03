import 'package:material_ui/material_ui.dart';
import 'package:motion_canvas/motion_canvas.dart';

import '../models/effect_preset.dart';
import '../widgets/glass_card.dart';
import 'code_preview_screen.dart';
import 'customization_screen.dart';

/// Full-screen interactive effect preview with real-time playback, color
/// palette switching, speed, and intensity controls.
class EffectPreviewScreen extends StatefulWidget {
  const EffectPreviewScreen({super.key, required this.preset});

  final EffectPreset preset;

  @override
  State<EffectPreviewScreen> createState() => _EffectPreviewScreenState();
}

class _EffectPreviewScreenState extends State<EffectPreviewScreen> {
  late MotionCanvasController _controller;
  late MotionCanvasConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.preset.defaultConfig;
    _controller = MotionCanvasController(
      initialSpeed: _config.speed,
      initialIntensity: _config.intensity,
      initialColors: _config.colors,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openCustomization() async {
    final updated = await Navigator.of(context).push<MotionCanvasConfig>(
      MaterialPageRoute<MotionCanvasConfig>(
        builder: (_) =>
            CustomizationScreen(preset: widget.preset, initialConfig: _config),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _config = updated;
      });
      _controller
        ..changeColors(updated.colors)
        ..updateIntensity(updated.intensity)
        ..setAnimationSpeed(updated.speed);
    }
  }

  void _openCodePreview() {
    final effectiveConfig = _config.copyWith(
      colors: _controller.colors ?? _config.colors,
      intensity: _controller.intensity,
      speed: _controller.speed,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            CodePreviewScreen(preset: widget.preset, config: effectiveConfig),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B16),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          MotionCanvas(
            effect: widget.preset.effect,
            config: _config,
            controller: _controller,
            interaction: const MotionInteraction(
              enableTouch: true,
              enableMouse: true,
              enableRippleOnTap: true,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _StudioIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.preset.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      _StudioIconButton(
                        icon: Icons.tune_rounded,
                        tooltip: 'Customize',
                        onPressed: _openCustomization,
                      ),
                      const SizedBox(width: 8),
                      _StudioIconButton(
                        icon: Icons.code_rounded,
                        tooltip: 'View Code',
                        onPressed: _openCodePreview,
                      ),
                    ],
                  ),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return GlassCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Text(
                                  'Quick Palettes',
                                  style: TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: _controller.isPlaying
                                      ? 'Pause'
                                      : 'Play',
                                  onPressed: () {
                                    if (_controller.isPlaying) {
                                      _controller.pause();
                                    } else {
                                      _controller.resume();
                                    }
                                  },
                                  icon: Icon(
                                    _controller.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: const Color(0xFF22D3EE),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Reset',
                                  onPressed: _controller.reset,
                                  icon: const Icon(
                                    Icons.replay_rounded,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 32,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: EffectPreset.curatedPalettes.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final palette =
                                      EffectPreset.curatedPalettes[index];
                                  return GestureDetector(
                                    onTap: () =>
                                        _controller.changeColors(palette),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.06,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.14,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: palette.take(3).map((c) {
                                          return Container(
                                            width: 16,
                                            height: 20,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: c,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            _ControlSlider(
                              label: 'Speed',
                              value: _controller.speed,
                              min: 0.0,
                              max: 3.0,
                              valueLabel:
                                  '${_controller.speed.toStringAsFixed(1)}x',
                              onChanged: _controller.setAnimationSpeed,
                            ),
                            _ControlSlider(
                              label: 'Intensity',
                              value: _controller.intensity,
                              min: 0.0,
                              max: 1.0,
                              valueLabel: _controller.intensity.toStringAsFixed(
                                2,
                              ),
                              onChanged: _controller.updateIntensity,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioIconButton extends StatelessWidget {
  const _StudioIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0F172A).withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class _ControlSlider extends StatelessWidget {
  const _ControlSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.valueLabel,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String valueLabel;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 68,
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
            inactiveColor: Colors.white.withValues(alpha: 0.14),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            valueLabel,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
