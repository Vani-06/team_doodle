import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class BloomButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final bool outlined;
  final String? emoji;

  const BloomButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.color,
    this.textColor,
    this.outlined = false,
    this.emoji,
  });

  @override
  State<BloomButton> createState() => _BloomButtonState();
}

class _BloomButtonState extends State<BloomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.color ?? AppColors.sageGreen;
    final fg = widget.textColor ?? Colors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        if (!widget.isLoading) widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: widget.outlined ? Colors.transparent : bgColor,
            borderRadius: BorderRadius.circular(20),
            border: widget.outlined
                ? Border.all(color: bgColor, width: 2)
                : null,
            boxShadow: widget.outlined || _pressed
                ? []
                : [
                    BoxShadow(
                      color: bgColor.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: fg,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.emoji != null) ...[
                        Text(widget.emoji!,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: widget.outlined ? bgColor : fg,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
