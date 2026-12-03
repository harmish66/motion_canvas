import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motion_canvas/motion_canvas.dart';

import '../models/effect_preset.dart';
import '../widgets/glass_card.dart';

/// Displays runnable Flutter integration code for the active effect and config.
class CodePreviewScreen extends StatelessWidget {
  const CodePreviewScreen({
    super.key,
    required this.preset,
    required this.config,
  });

  final EffectPreset preset;
  final MotionCanvasConfig config;

  String _formatColor(Color color) {
    final argb = color
        .toARGB32()
        .toRadixString(16)
        .toUpperCase()
        .padLeft(8, '0');
    return 'Color(0x$argb)';
  }

  String _generateCode() {
    final buffer = StringBuffer();
    buffer.writeln("import 'package:flutter/widgets.dart';");
    buffer.writeln("import 'package:motion_canvas/motion_canvas.dart';");
    buffer.writeln();
    buffer.writeln('MotionCanvas(');
    buffer.writeln('  effect: MotionEffect.${preset.effect.name},');
    buffer.writeln('  config: MotionCanvasConfig(');
    buffer.writeln('    colors: <Color>[');
    for (final c in config.colors) {
      buffer.writeln('      ${_formatColor(c)},');
    }
    buffer.writeln('    ],');
    if (config.backgroundColor != null) {
      buffer.writeln(
        '    backgroundColor: ${_formatColor(config.backgroundColor!)},',
      );
    }
    buffer.writeln(
      '    animationDuration: Duration(seconds: ${config.animationDuration.inSeconds}),',
    );
    buffer.writeln('    speed: ${config.speed.toStringAsFixed(2)},');
    buffer.writeln('    intensity: ${config.intensity.toStringAsFixed(2)},');
    buffer.writeln('    opacity: ${config.opacity.toStringAsFixed(2)},');
    buffer.writeln('    direction: MotionDirection.${config.direction.name},');
    if (preset.effect == MotionEffect.liquidWaves ||
        preset.effect == MotionEffect.aurora) {
      buffer.writeln(
        '    waveAmplitude: ${config.waveAmplitude.toStringAsFixed(1)},',
      );
      buffer.writeln('    waveLayers: ${config.waveLayers},');
    }
    if (preset.effect == MotionEffect.particleField) {
      buffer.writeln('    particleCount: ${config.particleCount},');
      buffer.writeln(
        '    connectionDistance: ${config.connectionDistance.toStringAsFixed(1)},',
      );
    }
    if (preset.effect == MotionEffect.floatingBlobs ||
        preset.effect == MotionEffect.aurora) {
      buffer.writeln(
        '    blurRadius: ${config.blurRadius.toStringAsFixed(1)},',
      );
    }
    if (preset.effect == MotionEffect.ripple) {
      buffer.writeln(
        '    rippleRadius: ${config.rippleRadius.toStringAsFixed(1)},',
      );
    }
    if (preset.effect == MotionEffect.noise) {
      buffer.writeln(
        '    noiseIntensity: ${config.noiseIntensity.toStringAsFixed(2)},',
      );
    }
    buffer.writeln(
      '    performanceMode: MotionPerformanceMode.${config.performanceMode.name},',
    );
    buffer.writeln('  ),');
    buffer.writeln('  child: const Center(child: YourWidget()),');
    buffer.writeln(')');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final code = _generateCode();

    return Scaffold(
      backgroundColor: const Color(0xFF070B16),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        foregroundColor: Colors.white,
        title: const Text('Code Preview'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF0EA5E9),
                foregroundColor: const Color(0xFF070B16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Code copied to clipboard')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text(
                'Copy Code',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.tune_rounded,
                      color: Color(0xFF22D3EE),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Active Configuration: ${preset.name}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: <Widget>[
                    _InfoBadge('Speed', '${config.speed.toStringAsFixed(2)}x'),
                    _InfoBadge(
                      'Intensity',
                      config.intensity.toStringAsFixed(2),
                    ),
                    _InfoBadge('Opacity', config.opacity.toStringAsFixed(2)),
                    _InfoBadge('Direction', config.direction.name),
                    _InfoBadge('Perf', config.performanceMode.name),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: SelectableText(
              code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
                color: Color(0xFFE2E8F0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
      ),
    );
  }
}
