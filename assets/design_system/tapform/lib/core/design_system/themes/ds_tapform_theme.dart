import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../tokens/ds_tokens.dart';

/// Connects [DsTokens] to the `Tapform*` components.
///
/// Colors, button shape and typography already follow [ThemeData]. Field
/// corners and motion do not, so they are set here. Pass the same [tokens] to
/// `AppTheme`:
///
/// ```dart
/// AppTheme.light(extensions: [dsTapformTheme()])
/// ```
TapformComponentsTheme dsTapformTheme({DsTokens tokens = const DsTokens()}) =>
    TapformComponentsTheme(
      animationDuration: tokens.motionFast,
      textField: TapformTextFieldThemeData(
        // In 0.0.1 the shake recreates the text input, which closes the
        // keyboard when the user taps a field that has an error.
        motion: const TapformTextFieldMotion(enableErrorShake: false),
        style: TapformTextFieldStyle(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
      ),
    );
