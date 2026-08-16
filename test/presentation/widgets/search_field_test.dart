import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/constants/app_strings.dart';
import 'package:github_explorer/core/theme/app_theme.dart';
import 'package:github_explorer/presentation/widgets/search/search_field.dart';

/// Long enough for the icon/spinner cross-fade to finish. Loading states
/// cannot use `pumpAndSettle`, because the spinner never stops animating.
const Duration _transition = Duration(milliseconds: 400);

/// The search field is the app's primary control, and its loading state is
/// where it previously broke: swapping the whole suffix for a spinner made
/// both buttons vanish and shifted the layout.
void main() {
  late TextEditingController controller;
  late FocusNode focusNode;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
  });

  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Widget harness({
    bool isLoading = false,
    String? errorText,
    ValueChanged<String>? onSubmitted,
    VoidCallback? onClear,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: SearchField(
            controller: controller,
            focusNode: focusNode,
            isLoading: isLoading,
            errorText: errorText,
            onSubmitted: onSubmitted ?? (_) {},
            onChanged: (_) {},
            onClear: onClear ?? () {},
          ),
        ),
      ),
    );
  }

  /// Width of the submit button's circular container.
  Finder submitButton() => find.ancestor(
    of: find.byType(CircularProgressIndicator).evaluate().isNotEmpty
        ? find.byType(CircularProgressIndicator)
        : find.byIcon(Icons.arrow_forward_rounded),
    matching: find.byType(AnimatedContainer),
  );

  testWidgets('shows a spinner in the submit button while loading', (
    WidgetTester tester,
  ) async {
    controller.text = 'octocat';
    await tester.pumpWidget(harness(isLoading: true));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
  });

  testWidgets('keeps the submit button in place and the same size while '
      'loading', (WidgetTester tester) async {
    controller.text = 'octocat';

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    final Rect idle = tester.getRect(submitButton().first);

    await tester.pumpWidget(harness(isLoading: true));
    await tester.pump(_transition);
    final Rect loading = tester.getRect(submitButton().first);

    // The regression this guards: the button used to disappear entirely,
    // taking the field's layout with it.
    expect(loading, idle);
  });

  testWidgets('does not submit while a request is in flight', (
    WidgetTester tester,
  ) async {
    int submissions = 0;
    controller.text = 'octocat';

    await tester.pumpWidget(
      harness(isLoading: true, onSubmitted: (_) => submissions++),
    );
    await tester.pump(_transition);

    await tester.tap(submitButton().first, warnIfMissed: false);
    await tester.pump(_transition);

    expect(submissions, 0);
  });

  testWidgets('submits on tap when there is text', (WidgetTester tester) async {
    String? submitted;
    controller.text = 'octocat';

    await tester.pumpWidget(harness(onSubmitted: (String v) => submitted = v));
    await tester.pumpAndSettle();

    await tester.tap(submitButton().first);
    await tester.pumpAndSettle();

    expect(submitted, 'octocat');
  });

  testWidgets('submits from the keyboard action', (WidgetTester tester) async {
    String? submitted;

    await tester.pumpWidget(harness(onSubmitted: (String v) => submitted = v));
    await tester.enterText(find.byType(TextField), 'octocat');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(submitted, 'octocat');
  });

  testWidgets('does nothing when submitting an empty field', (
    WidgetTester tester,
  ) async {
    int submissions = 0;

    await tester.pumpWidget(harness(onSubmitted: (_) => submissions++));
    await tester.pumpAndSettle();

    await tester.tap(submitButton().first, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(submissions, 0);
  });

  testWidgets('the clear button is not tappable while loading', (
    WidgetTester tester,
  ) async {
    int clears = 0;
    controller.text = 'octocat';

    await tester.pumpWidget(harness(isLoading: true, onClear: () => clears++));
    await tester.pump(_transition);

    await tester.tap(find.byTooltip(AppStrings.clearAction),
        warnIfMissed: false);
    await tester.pump(_transition);

    expect(clears, 0);
  });

  testWidgets('clears the field when tapped', (WidgetTester tester) async {
    int clears = 0;
    controller.text = 'octocat';

    await tester.pumpWidget(harness(onClear: () => clears++));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.clearAction));
    await tester.pumpAndSettle();

    expect(clears, 1);
  });

  testWidgets('surfaces a validation message', (WidgetTester tester) async {
    await tester.pumpWidget(harness(errorText: AppStrings.searchEmptyError));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.searchEmptyError), findsOneWidget);
  });

  testWidgets('strips whitespace pasted into the field', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(harness());
    await tester.enterText(find.byType(TextField), 'octo cat ');
    await tester.pumpAndSettle();

    expect(controller.text, 'octocat');
  });

  testWidgets('caps input at GitHub\'s 39-character limit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(harness());
    await tester.enterText(find.byType(TextField), 'a' * 60);
    await tester.pumpAndSettle();

    expect(controller.text.length, 39);
  });

  testWidgets('announces the button state to screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    controller.text = 'octocat';

    await tester.pumpWidget(harness(isLoading: true));
    await tester.pump(_transition);

    // Matched loosely: the button's label merges with the tooltip and the
    // indicator's own label into one node.
    expect(find.bySemanticsLabel(RegExp(AppStrings.loading)), findsWidgets);
    handle.dispose();
  });
}
