/// A lightweight, customizable animated background and visual effects library
/// for Flutter.
library;

// Core
export 'src/core/layered_motion_canvas.dart';
export 'src/core/motion_canvas_config.dart';
export 'src/core/motion_canvas_controller.dart';
export 'src/core/motion_canvas_painter.dart';
export 'src/core/motion_canvas_theme.dart';
export 'src/core/motion_canvas_widget.dart';

// Dedicated Effect Widgets
export 'src/effects/aurora/aurora_background.dart';
export 'src/effects/aurora/aurora_painter.dart';
export 'src/effects/floating_blobs/floating_blobs_background.dart';
export 'src/effects/floating_blobs/floating_blobs_painter.dart';
export 'src/effects/liquid_waves/liquid_wave_background.dart';
export 'src/effects/liquid_waves/liquid_waves_painter.dart';
export 'src/effects/mesh_gradient/mesh_gradient_background.dart';
export 'src/effects/mesh_gradient/mesh_gradient_painter.dart';
export 'src/effects/noise/noise_background.dart';
export 'src/effects/noise/noise_painter.dart';
export 'src/effects/particle_field/particle_field_background.dart';
export 'src/effects/particle_field/particle_field_painter.dart';
export 'src/effects/ripple/ripple_background.dart';
export 'src/effects/ripple/ripple_painter.dart';
export 'src/effects/starfield/starfield_background.dart';
export 'src/effects/starfield/starfield_painter.dart';

// Interactions
export 'src/interactions/gyroscope_interaction.dart';
export 'src/interactions/motion_interaction.dart';
export 'src/interactions/mouse_interaction.dart';
export 'src/interactions/touch_interaction.dart';

// Models & Utilities
export 'src/models/canvas_color.dart';
export 'src/models/canvas_particle.dart';
export 'src/models/canvas_point.dart';
export 'src/utilities/animation_utils.dart';
export 'src/utilities/color_utils.dart';
