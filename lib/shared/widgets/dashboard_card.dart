import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';

class DashboardCard extends StatefulWidget {
  const DashboardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  @override
  State<DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<DashboardCard> {
  bool _pressed = false;

  void _handleTapDown(_) => setState(() => _pressed = true);
  void _handleTapUp(_) => setState(() => _pressed = false);
  void _handleTapCancel() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final bg = widget.color ?? AppColors.surface;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0.0, _pressed ? 2.0 : 0.0, 0.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: widget.borderRadius,
        boxShadow: _pressed
            ? []
            : [
                BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4)),
              ],
        border: Border.all(color: AppColors.border.withValues(alpha: 0.18)),
      ),
      padding: widget.padding,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: widget.child,
        ),
      ),
    );
  }
}
