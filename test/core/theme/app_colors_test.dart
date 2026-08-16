import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/theme/app_colors.dart';

/// The language dot is small and carries meaning, so it has to stay visible
/// on both surfaces — GitHub's own palette does not guarantee that.
void main() {
  double lightnessOf(Color color) => HSLColor.fromColor(color).lightness;

  test('lifts a near-black language colour on a dark surface', () {
    // GitHub renders C as #555555, which is invisible on #0D1117.
    final Color dark = AppColors.forLanguage('C', brightness: Brightness.dark);

    expect(lightnessOf(dark), greaterThanOrEqualTo(0.45));
  });

  test('darkens a very pale language colour on a light surface', () {
    // JavaScript's #F1E05A washes out against white.
    final Color light = AppColors.forLanguage(
      'JavaScript',
      brightness: Brightness.light,
    );

    expect(lightnessOf(light), lessThanOrEqualTo(0.65));
  });

  test('keeps the hue recognisable while adjusting lightness', () {
    final double original = HSLColor.fromColor(
      AppColors.languageColors['Dart']!,
    ).hue;
    final double adjusted = HSLColor.fromColor(
      AppColors.forLanguage('Dart', brightness: Brightness.dark),
    ).hue;

    expect(adjusted, closeTo(original, 1));
  });

  test('gives an unknown language a stable colour', () {
    expect(
      AppColors.forLanguage('Brainfuck'),
      AppColors.forLanguage('Brainfuck'),
    );
    expect(
      AppColors.forLanguage('Brainfuck'),
      isNot(AppColors.forLanguage('Zig')),
    );
  });

  test('handles a null language', () {
    expect(AppColors.forLanguage(null), isA<Color>());
  });
}
