import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'dart:math' as math;

class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged; // ✅ Fixed null-safe type
  final void Function()? onTap;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final EdgeInsetsGeometry? contentPadding;
  final Color? fillColor;
  final bool filled;
  final bool enableFloatingLabel;
  final bool enableAnimation;
  final Duration? animationDuration;
  final Curve? animationCurve;
  final Color? focusColor;
  final Color? hoverColor;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool enableSuggestions;
  final bool autocorrect;
  final String? helperText;
  final String? errorText;
  final int? maxLength;
  final bool showCounter;
  final Widget? prefix;
  final Widget? suffix;
  final String? counterText;
  final TextStyle? hintStyle;
  final TextStyle? helperStyle;
  final TextStyle? errorStyle;
  final TextStyle? counterStyle;
  final TextStyle? style;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String?>? onFieldSubmitted; // ✅ Fixed
  final ValueChanged<String?>? onSaved; // ✅ Fixed
  final String? initialValue;
  final bool enabled;
  final double? cursorWidth;
  final Radius? cursorRadius;
  final Color? cursorColor;
  final Brightness? keyboardAppearance;
  final ScrollController? scrollController;
  final ScrollPhysics? scrollPhysics;
  final DragStartBehavior dragStartBehavior;
  final bool enableInteractiveSelection;
  final ToolbarOptions? toolbarOptions;
  final TextInputAction? textInputAction;
  final EdgeInsets scrollPadding;
  final bool expands;
  final TextDirection textDirection;
  final TextSelectionControls? selectionControls;
  final bool showCursor;
  final String? obscuringCharacter;

  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.contentPadding,
    this.fillColor,
    this.filled = false,
    this.enableFloatingLabel = true,
    this.enableAnimation = true,
    this.animationDuration,
    this.animationCurve,
    this.focusColor,
    this.hoverColor,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.helperText,
    this.errorText,
    this.maxLength,
    this.showCounter = false,
    this.prefix,
    this.suffix,
    this.counterText,
    this.hintStyle,
    this.helperStyle,
    this.errorStyle,
    this.counterStyle,
    this.style,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.autofocus = false,
    this.focusNode,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.onSaved,
    this.initialValue,
    this.enabled = true,
    this.cursorWidth = 2.0,
    this.cursorRadius,
    this.cursorColor,
    this.keyboardAppearance,
    this.scrollController,
    this.scrollPhysics,
    this.dragStartBehavior = DragStartBehavior.start,
    this.enableInteractiveSelection = true,
    this.toolbarOptions,
    this.textInputAction,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.expands = false,
    this.textDirection = TextDirection.ltr,
    this.selectionControls,
    this.showCursor = true,
    this.obscuringCharacter = '•',
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField>
    with TickerProviderStateMixin {
  late AnimationController _focusController;
  late AnimationController _shakeController;
  late Animation<double> _focusAnimation;
  late Animation<double> _shakeAnimation;

  bool _isFocused = false;
  bool _hasError = false;
  FocusNode? _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode!.addListener(_onFocusChange);

    _focusController = AnimationController(
      duration: widget.animationDuration ?? const Duration(milliseconds: 200),
      vsync: this,
    );

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _focusAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _focusController,
      curve: widget.animationCurve ?? Curves.easeInOut,
    ));

    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  @override
  void dispose() {
    _focusController.dispose();
    _shakeController.dispose();
    if (widget.focusNode == null) {
      _focusNode?.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode!.hasFocus;
    });

    if (widget.enableAnimation) {
      if (_isFocused) {
        _focusController.forward();
      } else {
        _focusController.reverse();
      }
    }
  }

  void _triggerShakeAnimation() {
    if (widget.enableAnimation) {
      _shakeController.forward().then((_) {
        _shakeController.reset();
      });
    }
  }

  Color _getFocusColor(BuildContext context) {
    return widget.focusColor ?? Theme.of(context).primaryColor;
  }

  Color _getFillColor(BuildContext context) {
    return widget.fillColor ??
        (_isFocused ? Colors.white : Colors.grey[50]!);
  }

  BorderRadius _getBorderRadius() {
    return BorderRadius.circular(16);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            math.sin(_shakeAnimation.value * 2 * math.pi) * 5,
            0,
          ),
          child: Stack(
            children: [
              // Text Field Container
              Container(
                decoration: BoxDecoration(
                  color: _getFillColor(context),
                  borderRadius: _getBorderRadius(),
                  border: Border.all(
                    color: _hasError
                        ? Colors.red
                        : (_isFocused
                        ? _getFocusColor(context)
                        : Colors.grey[300]!),
                    width: 2,
                  ),
                  boxShadow: _isFocused
                      ? [
                    BoxShadow(
                      color:
                      _getFocusColor(context).withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                      : null,
                ),
                child: TextFormField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: widget.keyboardType,
                  obscureText: widget.obscureText,
                  validator: (value) {
                    final result = widget.validator?.call(value);
                    if (result != null) {
                      setState(() {
                        _hasError = true;
                      });
                      _triggerShakeAnimation();
                    } else {
                      setState(() {
                        _hasError = false;
                      });
                    }
                    return result;
                  },
                  onChanged: widget.onChanged, // ✅ Fixed type
                  onTap: widget.onTap,
                  readOnly: widget.readOnly,
                  onSaved: (val) => widget.onSaved?.call(val), // ✅ Fixed
                  onFieldSubmitted: (val) => widget.onFieldSubmitted?.call(val), // ✅ Fixed
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    prefixIcon: widget.prefixIcon,
                    suffixIcon: widget.suffixIcon,
                    contentPadding: widget.contentPadding ??
                        const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (widget.enableFloatingLabel && widget.labelText != null)
                Positioned(
                  left: 20,
                  top: _isFocused ||
                      widget.controller?.text.isNotEmpty == true
                      ? 4
                      : 20,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: _isFocused ||
                          widget.controller?.text.isNotEmpty == true
                          ? 12
                          : 16,
                      color: _isFocused
                          ? _getFocusColor(context)
                          : Colors.grey[600],
                    ),
                    child: Text(widget.labelText!),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
