// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';

// Project imports:
import 'package:app_jspecas/core/utils/formatters.dart';

enum EditableItemTextFieldDecoration {
  underline,
  none,
  filled,
}

class EditableItemTextField extends StatefulWidget {
  final String? initialValue;
  final bool isReadOnly;
  final Function(String value)? onChanged;
  final Function(String value)? onSubmitted;
  final Function(String value)? onTapOutside;
  final TextStyle? style;
  final String? prefixText;
  final bool showEditIcon;
  final String? errorText;
  final String? errorTooltip;
  final bool isMonetary;
  final EditableItemTextFieldDecoration decoration;
  final String? baseValue;
  final bool allowEmpty;
  final String? capValue;
  final int? maxLength;
  final bool enabled;

  const EditableItemTextField({
    super.key,
    this.initialValue,
    this.isReadOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.onTapOutside,
    this.style,
    this.prefixText,
    this.showEditIcon = true,
    this.errorText,
    this.errorTooltip,
    this.isMonetary = true,
    this.decoration = EditableItemTextFieldDecoration.underline,
    this.baseValue,
    this.allowEmpty = true,
    this.capValue,
    this.maxLength,
    this.enabled = true,
  });

  @override
  State<EditableItemTextField> createState() => _EditableItemTextFieldState();
}

class _EditableItemTextFieldState extends State<EditableItemTextField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {});
    });
    _controller.addListener(() {
      if (_controller.text.isEmpty) {
        if (widget.isMonetary) {
          _controller.text = widget.baseValue ?? '0,00';
          _controller.selection = const TextSelection.collapsed(offset: 4);
        } else {
          _controller.text = widget.baseValue ?? '0';
          _controller.selection = const TextSelection.collapsed(offset: 1);
        }
      }
    });
    super.initState();
  }

  @override
  void didUpdateWidget(covariant EditableItemTextField oldWidget) {
    if ((oldWidget.initialValue != widget.initialValue) ||
        (widget.initialValue != _controller.text)) {
      if (widget.isMonetary) {
        _controller.text = widget.initialValue ?? '0,00';
      } else {
        _controller.text = widget.initialValue ?? '0';
      }
    }
    super.didUpdateWidget(oldWidget);
  }

  String _removeGrouping(String value) {
    String newValue = value;
    if (newValue.contains('.') &&
        newValue.indexOf('.') != newValue.lastIndexOf('.')) {
      //remove all but the first dot
      newValue = newValue.replaceFirst(RegExp(r'\.'), '');
    }
    return newValue;
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (event) {
        if (!widget.enabled) {
          return;
        }
        if (event.logicalKey == LogicalKeyboardKey.tab) {
          if (widget.onTapOutside != null) {
            widget.onTapOutside!(
                _removeGrouping(_controller.text.replaceAll(',', '.').trim()));
          }
        }
      },
      child: TextField(
        controller: _controller,
        // focusNode: _focusNode,
        enabled: widget.enabled,
        onChanged: widget.onChanged,
        readOnly: widget.isReadOnly,
        onSubmitted: (value) {
          if (!widget.enabled) {
            return;
          }
          if (widget.onSubmitted != null) {
            widget.onSubmitted!(
                _removeGrouping(_controller.text.replaceAll(',', '.').trim()));
          }
        },
        onTapOutside: (event) {
          if (widget.onTapOutside != null) {
            widget.onTapOutside!(
                _removeGrouping(_controller.text.replaceAll(',', '.').trim()));
          }
          FocusScope.of(context).unfocus();
        },
        style: widget.style ?? Theme.of(context).textTheme.bodyMedium,
        textAlign: widget.decoration == EditableItemTextFieldDecoration.filled
            ? TextAlign.center
            : TextAlign.start,
        textAlignVertical:
            widget.decoration == EditableItemTextFieldDecoration.filled
                ? TextAlignVertical.center
                : null,
        inputFormatters: [
          if (widget.isMonetary) ...[
            CurrencyTextInputFormatter(
              locale: 'pt_BR',
              symbol: '',
              turnOffGrouping: false,
              maxValue: 99999.99,
            ),
            if (!widget.allowEmpty)
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (newValue.text.isEmpty || newValue.text == '0,00') {
                  return oldValue;
                }
                return newValue;
              }),
            if (widget.capValue != null)
              RangeTextInputFormatter(
                capValue: double.parse(widget.capValue!.replaceAll(',', '.')),
              ),
            if (widget.maxLength != null)
              LengthLimitingTextInputFormatter(widget.maxLength),
          ] else ...[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(5),
            if (!widget.allowEmpty)
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (newValue.text.isEmpty || newValue.text == '0') {
                  return oldValue;
                }
                return newValue;
              }),
            if (widget.capValue != null)
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (newValue.text.isEmpty) {
                  return newValue;
                }
                final value =
                    double.tryParse(newValue.text.replaceAll(',', '.'));
                if (value != null && value > double.parse(widget.capValue!)) {
                  return TextEditingValue(
                    text: widget.capValue!,
                    selection: TextSelection.collapsed(
                      offset: widget.capValue!.length,
                    ),
                  );
                }
                return newValue;
              }),
          ]
        ],
        decoration: _getDecoration(),
      ),
    );
  }

  InputDecoration _getDecoration() {
    switch (widget.decoration) {
      case EditableItemTextFieldDecoration.underline:
        return InputDecoration(
          border: _focusNode.hasFocus && !widget.isReadOnly
              ? UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                )
              : InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          prefixText: widget.prefixText,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 16,
            minHeight: 16,
          ),
          errorStyle: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 12,
          ),
          error: widget.errorText != null
              ? Tooltip(
                  message: widget.errorTooltip ?? '',
                  child: Text(
                    widget.errorText ?? '',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 12,
                        ),
                  ),
                )
              : null,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          suffixIconColor: Theme.of(context).colorScheme.primary,
          suffixIcon: !widget.isReadOnly && widget.showEditIcon
              ? MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      _focusNode.requestFocus();
                    },
                    child: const Icon(
                      Icons.edit,
                    ),
                  ),
                )
              : null,
        );
      case EditableItemTextFieldDecoration.none:
        return InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          prefixText: widget.prefixText,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 16,
            minHeight: 16,
          ),
          errorStyle: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 12,
          ),
          error: widget.errorText != null
              ? Tooltip(
                  message: widget.errorTooltip ?? '',
                  child: Text(
                    widget.errorText ?? '',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 12,
                        ),
                  ),
                )
              : null,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          suffixIconColor: Theme.of(context).colorScheme.primary,
          suffixIcon: !widget.isReadOnly && widget.showEditIcon
              ? MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      _focusNode.requestFocus();
                    },
                    child: const Padding(
                      padding: EdgeInsetsDirectional.only(end: 12),
                      child: Icon(
                        Icons.edit,
                      ),
                    ),
                  ),
                )
              : null,
        );
      case EditableItemTextFieldDecoration.filled:
        return InputDecoration(
          border: OutlineInputBorder(
            borderSide: _focusNode.hasFocus
                ? BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  )
                : BorderSide.none,
            borderRadius: BorderRadius.circular(8),
          ),
          isDense: true,
          contentPadding: EdgeInsets.zero,
          prefixText: widget.prefixText,
          fillColor: Theme.of(context).colorScheme.outline,
          filled: true,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 16,
            minHeight: 16,
          ),
          errorStyle: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 12,
          ),
          error: widget.errorText != null
              ? Tooltip(
                  message: widget.errorTooltip ?? '',
                  child: Text(
                    widget.errorText ?? '',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 12,
                        ),
                  ),
                )
              : null,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          suffixIconColor: Theme.of(context).colorScheme.primary,
          suffixIcon: !widget.isReadOnly && widget.showEditIcon
              ? MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      _focusNode.requestFocus();
                    },
                    child: const Padding(
                      padding: EdgeInsetsDirectional.only(end: 12),
                      child: Icon(
                        Icons.edit,
                      ),
                    ),
                  ),
                )
              : null,
        );
    }
  }
}
