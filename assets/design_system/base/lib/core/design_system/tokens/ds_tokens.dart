import 'package:flutter/material.dart';

@immutable
class DsTokens extends ThemeExtension<DsTokens> {
  const DsTokens({
    this.spaceXs = 4,
    this.spaceS = 8,
    this.spaceM = 16,
    this.spaceL = 24,
    this.spaceXl = 32,
    this.radius = 12,
    this.radiusLarge = 20,
    this.motionFast = const Duration(milliseconds: 150),
    this.motionStandard = const Duration(milliseconds: 250),
  });
  final double spaceXs, spaceS, spaceM, spaceL, spaceXl, radius, radiusLarge;
  final Duration motionFast, motionStandard;
  static DsTokens of(BuildContext context) =>
      Theme.of(context).extension<DsTokens>() ?? const DsTokens();

  @override
  DsTokens copyWith({
    double? spaceXs,
    double? spaceS,
    double? spaceM,
    double? spaceL,
    double? spaceXl,
    double? radius,
    double? radiusLarge,
    Duration? motionFast,
    Duration? motionStandard,
  }) => DsTokens(
    spaceXs: spaceXs ?? this.spaceXs,
    spaceS: spaceS ?? this.spaceS,
    spaceM: spaceM ?? this.spaceM,
    spaceL: spaceL ?? this.spaceL,
    spaceXl: spaceXl ?? this.spaceXl,
    radius: radius ?? this.radius,
    radiusLarge: radiusLarge ?? this.radiusLarge,
    motionFast: motionFast ?? this.motionFast,
    motionStandard: motionStandard ?? this.motionStandard,
  );

  @override
  DsTokens lerp(covariant DsTokens? other, double t) {
    if (other == null) return this;
    double mix(double a, double b) => a + (b - a) * t;
    Duration duration(Duration a, Duration b) => Duration(
      milliseconds: mix(
        a.inMilliseconds.toDouble(),
        b.inMilliseconds.toDouble(),
      ).round(),
    );
    return DsTokens(
      spaceXs: mix(spaceXs, other.spaceXs),
      spaceS: mix(spaceS, other.spaceS),
      spaceM: mix(spaceM, other.spaceM),
      spaceL: mix(spaceL, other.spaceL),
      spaceXl: mix(spaceXl, other.spaceXl),
      radius: mix(radius, other.radius),
      radiusLarge: mix(radiusLarge, other.radiusLarge),
      motionFast: duration(motionFast, other.motionFast),
      motionStandard: duration(motionStandard, other.motionStandard),
    );
  }
}
