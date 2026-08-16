import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/constants/app_strings.dart';
import 'package:github_explorer/core/theme/app_theme.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/presentation/widgets/repositories/sort_control.dart';

/// The sort control is the widest row on the repositories screen, so it's
/// first to break on a narrow phone or at a large text scale. These tests
/// check the invariant that matters — no wrap, equal segments — not which
/// label variant appears, since `flutter_test`'s fallback font runs wider
/// than the real platform font ("Recently updated" measures ~208pt here vs
/// ~110pt on device).
Widget _harness({
  RepositorySort value = RepositorySort.stars,
  ValueChanged<RepositorySort>? onChanged,
  bool isEnabled = true,
  double textScale = 1,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Padding(
          // Matches the screen's horizontal gutter.
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SortControl(
            value: value,
            isEnabled: isEnabled,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

/// How many lines [text] actually rendered across, by counting distinct line
/// tops in its laid-out boxes.
int _lineCount(WidgetTester tester, String text) {
  final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  return paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      )
      .map((TextBox box) => box.top)
      .toSet()
      .length;
}

void main() {
  for (final (String name, Size size) in <(String, Size)>[
    ('small phone', Size(320, 568)),
    ('standard phone', Size(402, 874)),
    ('large phone', Size(430, 932)),
    ('tablet', Size(834, 1194)),
  ]) {
    testWidgets('fits on a $name without overflow or wrapping', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Whichever variant of the label was chosen, it must occupy one line.
      final Finder label = find.text(AppStrings.sortByUpdated).evaluate().isEmpty
          ? find.text(AppStrings.sortByUpdatedShort)
          : find.text(AppStrings.sortByUpdated);
      expect(label, findsOneWidget);
      expect(
        _lineCount(tester, (tester.widget<Text>(label)).data!),
        1,
        reason: 'the sort label must not wrap to a second line',
      );
    });
  }

  testWidgets('shortens the label when the text scale is large', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(textScale: 1.4));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.sortByUpdatedShort), findsOneWidget);
  });

  testWidgets('gives both segments the same width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final Finder segments = find.byType(TextButton);
    expect(segments, findsNWidgets(2));

    expect(
      tester.getSize(segments.at(0)).width,
      closeTo(tester.getSize(segments.at(1)).width, 0.5),
    );
  });

  testWidgets('reports the selected ordering', (WidgetTester tester) async {
    RepositorySort? selected;

    await tester.pumpWidget(
      _harness(onChanged: (RepositorySort sort) => selected = sort),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.text(AppStrings.sortByUpdated).evaluate().isEmpty
          ? find.text(AppStrings.sortByUpdatedShort)
          : find.text(AppStrings.sortByUpdated),
    );
    await tester.pumpAndSettle();

    expect(selected, RepositorySort.recentlyUpdated);
  });

  testWidgets('ignores taps while disabled', (WidgetTester tester) async {
    RepositorySort? selected;

    await tester.pumpWidget(
      _harness(
        isEnabled: false,
        onChanged: (RepositorySort sort) => selected = sort,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.sortByStars), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(selected, isNull);
  });

  testWidgets('announces its purpose to screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp(AppStrings.sortBy)), findsWidgets);
    handle.dispose();
  });
}
