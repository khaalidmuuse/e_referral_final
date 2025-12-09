import 'package:flutter/material.dart';
import 'dart:math' as math;

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget? icon;
  final bool isOutlined;
  final bool enableGradient;
  final List<Color>? gradientColors;
  final bool enableRipple;
  final double? elevation;
  final Duration? animationDuration;
  final Curve? animationCurve;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.icon,
    this.isOutlined = false,
    this.enableGradient = false,
    this.gradientColors,
    this.enableRipple = true,
    this.elevation,
    this.animationDuration,
    this.animationCurve,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rippleController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;
  
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: widget.animationDuration ?? const Duration(milliseconds: 150),
      vsync: this,
    );
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: widget.animationCurve ?? Curves.easeInOut,
    ));

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.enableRipple) {
      _rippleController.forward().then((_) {
        _rippleController.reset();
      });
    }
    _scaleController.forward();
    setState(() {
      _isPressed = true;
    });
  }

  void _onTapUp(TapUpDetails details) {
    _scaleController.reverse();
    setState(() {
      _isPressed = false;
    });
  }

  void _onTapCancel() {
    _scaleController.reverse();
    setState(() {
      _isPressed = false;
    });
  }

  Color _getEffectiveBackgroundColor(BuildContext context) {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    return Theme.of(context).primaryColor;
  }

  Color _getEffectiveTextColor(BuildContext context) {
    if (widget.textColor != null) return widget.textColor!;
    return Colors.white;
  }

  List<Color> _getGradientColors(BuildContext context) {
    if (widget.gradientColors != null) return widget.gradientColors!;
    final baseColor = _getEffectiveBackgroundColor(context);
    return [
      baseColor,
      Color.lerp(baseColor, Colors.white, 0.1) ?? baseColor,
    ];
  }

  Widget _buildRippleEffect() {
    if (!widget.enableRipple) return const SizedBox.shrink();
    
    return AnimatedBuilder(
      animation: _rippleAnimation,
      builder: (context, child) {
        return CustomPaint(
          painter: RipplePainter(
            progress: _rippleAnimation.value,
            color: _getEffectiveTextColor(context).withOpacity(0.3),
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }

  Widget _buildButtonContent(BuildContext context) {
    final textColor = _getEffectiveTextColor(context);
    
    if (widget.isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
        ),
      );
    }

    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.icon!,
          const SizedBox(width: 8),
          Text(
            widget.text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    return Text(
      widget.text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textColor,
        letterSpacing: 0.5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor = _getEffectiveBackgroundColor(context);
    final effectiveTextColor = _getEffectiveTextColor(context);
    final gradientColors = _getGradientColors(context);

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: SizedBox(
            width: widget.width,
            height: widget.height ?? 56,
            child: Stack(
              children: [
                // Ripple Effect
                _buildRippleEffect(),
                
                // Main Button
                widget.isOutlined
                    ? _buildOutlinedButton(
                        context,
                        effectiveBackgroundColor,
                        effectiveTextColor,
                      )
                    : _buildFilledButton(
                        context,
                        effectiveBackgroundColor,
                        effectiveTextColor,
                        gradientColors,
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOutlinedButton(
    BuildContext context,
    Color backgroundColor,
    Color textColor,
  ) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: OutlinedButton(
        onPressed: widget.isLoading ? null : widget.onPressed,
        style: OutlinedButton.styleFrom(
          padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
          ),
          side: BorderSide(
            color: backgroundColor,
            width: 2,
          ),
          elevation: widget.elevation ?? 0,
        ),
        child: _buildButtonContent(context),
      ),
    );
  }

  Widget _buildFilledButton(
    BuildContext context,
    Color backgroundColor,
    Color textColor,
    List<Color> gradientColors,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        gradient: widget.enableGradient
            ? LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: widget.enableGradient ? null : backgroundColor,
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.3),
            blurRadius: widget.elevation ?? 8,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.isLoading ? null : widget.onPressed,
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
          child: Container(
            padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 32),
            child: Center(
              child: _buildButtonContent(context),
            ),
          ),
        ),
      ),
    );
  }
}

class RipplePainter extends CustomPainter {
  final double progress;
  final Color color;

  RipplePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0.0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.max(size.width, size.height) / 2;
    final radius = maxRadius * progress;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is RipplePainter && oldDelegate.progress != progress;
  }
}
