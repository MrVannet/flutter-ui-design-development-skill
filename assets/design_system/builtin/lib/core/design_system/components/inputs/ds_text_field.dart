import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A labelled form field.
///
/// With [obscureText] it shows a button that reveals the text, unless [suffix]
/// takes its place. Pass translations for [showLabel] and [hideLabel].
class DsTextField extends StatefulWidget {
  const DsTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.hint,
    this.errorText,
    this.autofillHints,
    this.focusNode,
    this.showLabel = 'Show text',
    this.hideLabel = 'Hide text',
  }) : assert(!obscureText || maxLines == 1);
  final String label, showLabel, hideLabel;
  final String? hint;

  /// An error from outside the form, such as a server response. It does not
  /// block validation; a [validator] error is shown first. Clear it when the
  /// user edits the field.
  final String? errorText;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged, onSubmitted;
  final bool obscureText, enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int maxLines;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;

  @override
  State<DsTextField> createState() => _DsTextFieldState();
}

class _DsTextFieldState extends State<DsTextField> {
  final _revealFocus = FocusNode(debugLabel: 'DsTextField reveal button');
  bool _revealed = false;

  bool get _hasReveal => widget.obscureText && widget.suffix == null;

  @override
  void dispose() {
    _revealFocus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DsTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Without the button, the user could not hide the text again.
    if (!_hasReveal) _revealed = false;
  }

  /// The keyboard's Next key goes to the next field, not to the reveal button,
  /// which would close the keyboard. Tab still reaches the button.
  void _focusNextField() {
    _revealFocus.skipTraversal = true;
    FocusManager.instance.primaryFocus?.nextFocus();
    _revealFocus.skipTraversal = false;
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    validator: widget.validator,
    onChanged: widget.onChanged,
    onFieldSubmitted: widget.onSubmitted,
    onEditingComplete:
        _hasReveal && widget.textInputAction == TextInputAction.next
        ? _focusNextField
        : null,
    obscureText: widget.obscureText && !_revealed,
    autocorrect: !widget.obscureText,
    enableSuggestions: !widget.obscureText,
    enabled: widget.enabled,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    inputFormatters: widget.inputFormatters,
    maxLines: widget.maxLines,
    autofillHints: widget.autofillHints,
    focusNode: widget.focusNode,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      errorText: widget.errorText,
      prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
      suffixIcon:
          widget.suffix ?? (widget.obscureText ? _revealButton() : null),
    ),
  );

  Widget _revealButton() => IconButton(
    focusNode: _revealFocus,
    tooltip: _revealed ? widget.hideLabel : widget.showLabel,
    onPressed: widget.enabled
        ? () => setState(() => _revealed = !_revealed)
        : null,
    icon: Icon(
      _revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined,
    ),
  );
}
