import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

/// Username input plus its submit affordance. Stateless and provider-free so
/// the parent screen owns the controller and stays in charge of submission.
class SearchField extends StatelessWidget {
  const SearchField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.onChanged,
    required this.onClear,
    required this.isLoading,
    this.errorText,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool isLoading;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: focusNode,
      builder: (BuildContext context, _) {
        final bool isFocused = focusNode.hasFocus;

        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (BuildContext context, TextEditingValue value, _) {
            final bool hasText = value.text.isNotEmpty;
            final bool hasError = errorText != null;

            return AnimatedContainer(
              duration: AppDurations.fast,
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: isFocused && !hasError
                    ? <BoxShadow>[
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.16),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.none,
                keyboardType: TextInputType.text,
                onSubmitted: isLoading ? null : onSubmitted,
                onChanged: onChanged,
                // The default only unfocuses on desktop; mobile keeps focus
                // unless we opt in explicitly.
                onTapOutside: (_) => focusNode.unfocus(),
                style: theme.textTheme.bodyLarge,
                cursorColor: scheme.primary,
                decoration: InputDecoration(
                  hintText: AppStrings.searchHint,
                  errorText: errorText,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.lg,
                  ),
                  prefixIcon: AnimatedSwitcher(
                    duration: AppDurations.fast,
                    child: Icon(
                      Icons.search_rounded,
                      key: ValueKey<bool>(isFocused),
                      color: isFocused
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  suffixIcon: _Suffix(
                    hasText: hasText,
                    isLoading: isLoading,
                    onClear: onClear,
                    onSubmit: () => onSubmitted(controller.text),
                  ),
                  border: _border(scheme.outline),
                  enabledBorder: _border(scheme.outline),
                  focusedBorder: _border(scheme.primary, width: 2),
                  errorBorder: _border(scheme.error),
                  focusedErrorBorder: _border(scheme.error, width: 2),
                ),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  LengthLimitingTextInputFormatter(39),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: BorderSide(color: color, width: width),
      );
}

/// Clear and submit, laid out so the row never changes width — the submit
/// button keeps its slot and size, and only its contents cross-fade between
/// the arrow and a spinner.
class _Suffix extends StatelessWidget {
  const _Suffix({
    required this.hasText,
    required this.isLoading,
    required this.onClear,
    required this.onSubmit,
  });

  final bool hasText;
  final bool isLoading;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  static const double _buttonSize = 40;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool canSubmit = hasText && !isLoading;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedOpacity(
          duration: AppDurations.fast,
          opacity: hasText && !isLoading ? 1 : 0,
          child: IgnorePointer(
            ignoring: !hasText || isLoading,
            child: IconButton(
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, size: 20),
              tooltip: AppStrings.clearAction,
              visualDensity: VisualDensity.compact,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: _SubmitButton(
            size: _buttonSize,
            isLoading: isLoading,
            isEnabled: canSubmit,
            onPressed: onSubmit,
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.size,
    required this.isLoading,
    required this.isEnabled,
    required this.onPressed,
  });

  final double size;
  final bool isLoading;
  final bool isEnabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final bool isFilled = isEnabled || isLoading;
    final Color background = isFilled
        ? scheme.primary
        : scheme.surfaceContainerHighest;
    final Color foreground = isFilled
        ? scheme.onPrimary
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: isLoading ? AppStrings.loading : AppStrings.searchAction,
      child: Tooltip(
        message: isLoading ? AppStrings.loading : AppStrings.searchAction,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isEnabled ? onPressed : null,
              child: Center(
                child: AnimatedSwitcher(
                  duration: AppDurations.fast,
                  transitionBuilder: (Widget child, Animation<double> anim) =>
                      ScaleTransition(
                        scale: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                  child: isLoading
                      ? SizedBox.square(
                          key: const ValueKey<String>('loading'),
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: foreground,
                            semanticsLabel: AppStrings.loading,
                          ),
                        )
                      : Icon(
                          Icons.arrow_forward_rounded,
                          key: const ValueKey<String>('idle'),
                          size: 20,
                          color: foreground,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
