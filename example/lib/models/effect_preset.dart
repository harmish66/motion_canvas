import 'package:flutter/widgets.dart';
import 'package:motion_canvas/motion_canvas.dart';

/// Category grouping for effects in Motion Canvas Studio.
enum EffectCategory {
  all('All'),
  gradients('Gradients'),
  organic('Organic'),
  particles('Particles'),
  overlays('Overlays');

  const EffectCategory(this.label);
  final String label;
}

/// Curated metadata and default configuration for each [MotionEffect].
class EffectPreset {
  const EffectPreset({
    required this.effect,
    required this.name,
    required this.category,
    required this.description,
    required this.defaultConfig,
  });

  final MotionEffect effect;
  final String name;
  final EffectCategory category;
  final String description;
  final MotionCanvasConfig defaultConfig;

  static const List<List<Color>> curatedPalettes = <List<Color>>[
    <Color>[
      Color(0xFF0EA5E9),
      Color(0xFF14B8A6),
      Color(0xFF3B82F6),
      Color(0xFF0F172A),
    ],
    <Color>[
      Color(0xFF2DD4BF),
      Color(0xFF34D399),
      Color(0xFF38BDF8),
      Color(0xFF0E7490),
    ],
    <Color>[
      Color(0xFF0284C7),
      Color(0xFF22D3EE),
      Color(0xFF6366F1),
      Color(0xFF090E1A),
    ],
    <Color>[
      Color(0xFFF97316),
      Color(0xFFF43F5E),
      Color(0xFFFBBF24),
      Color(0xFF1A0F14),
    ],
    <Color>[
      Color(0xFF60A5FA),
      Color(0xFFA7F3D0),
      Color(0xFF38BDF8),
      Color(0xFF0B1120),
    ],
  ];

  static const List<EffectPreset> all = <EffectPreset>[
    EffectPreset(
      effect: MotionEffect.meshGradient,
      name: 'Mesh Gradient',
      category: EffectCategory.gradients,
      description:
          'Multi-node orbiting radial gradients with seamless looping.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF0EA5E9),
          Color(0xFF14B8A6),
          Color(0xFF3B82F6),
          Color(0xFF0F172A),
        ],
        backgroundColor: Color(0xFF070B16),
        animationDuration: Duration(seconds: 8),
        intensity: 0.85,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.liquidWaves,
      name: 'Liquid Waves',
      category: EffectCategory.organic,
      description:
          'Layered harmonic wave ribbons with interactive pointer wake.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF0284C7),
          Color(0xFF06B6D4),
          Color(0xFF2DD4BF),
        ],
        backgroundColor: Color(0xFF070B16),
        waveAmplitude: 34.0,
        waveFrequency: 1.5,
        waveLayers: 3,
        intensity: 0.8,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.floatingBlobs,
      name: 'Floating Blobs',
      category: EffectCategory.organic,
      description: 'Organic morphing shapes with soft radial glow and blur.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF38BDF8),
          Color(0xFF2DD4BF),
          Color(0xFF6366F1),
        ],
        backgroundColor: Color(0xFF070B16),
        shapeSize: 130.0,
        blurRadius: 36.0,
        particleCount: 48,
        intensity: 0.8,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.particleField,
      name: 'Particle Field',
      category: EffectCategory.particles,
      description: 'Constellation network with touch attraction and repulsion.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF22D3EE),
          Color(0xFF2DD4BF),
          Color(0xFF60A5FA),
        ],
        backgroundColor: Color(0xFF070B16),
        particleCount: 45,
        connectionDistance: 120.0,
        intensity: 0.85,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.aurora,
      name: 'Aurora Borealis',
      category: EffectCategory.gradients,
      description: 'Flowing northern-lights curtains with soft additive glow.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF2DD4BF),
          Color(0xFF34D399),
          Color(0xFF38BDF8),
          Color(0xFF0E7490),
        ],
        backgroundColor: Color(0xFF061019),
        blurRadius: 42.0,
        waveLayers: 3,
        intensity: 0.85,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.ripple,
      name: 'Touch Ripple',
      category: EffectCategory.overlays,
      description:
          'Concentric expanding ripples triggered on tap or ambiently.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFF22D3EE),
          Color(0xFF2DD4BF),
          Color(0xFF3B82F6),
        ],
        backgroundColor: Color(0xFF070B16),
        rippleRadius: 190.0,
        rippleDuration: Duration(milliseconds: 950),
        intensity: 0.85,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.noise,
      name: 'Noise Texture',
      category: EffectCategory.overlays,
      description:
          'Subtle animated film grain and atmospheric texture overlay.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[Color(0xFF94A3B8), Color(0xFF0F172A)],
        backgroundColor: Color(0xFF0B1120),
        noiseIntensity: 0.45,
        enableGrain: true,
        intensity: 0.8,
      ),
    ),
    EffectPreset(
      effect: MotionEffect.starfield,
      name: 'Starfield Warp',
      category: EffectCategory.particles,
      description:
          '3D perspective starfield with twinkling stars and motion streaks.',
      defaultConfig: MotionCanvasConfig(
        colors: <Color>[
          Color(0xFFE2E8F0),
          Color(0xFF38BDF8),
          Color(0xFF2DD4BF),
        ],
        backgroundColor: Color(0xFF050814),
        particleCount: 80,
        intensity: 0.75,
      ),
    ),
  ];
}
