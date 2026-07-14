import 'package:flutter/material.dart';

class AnimatedChatBubble extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;

  const AnimatedChatBubble({super.key, required this.child, this.duration = const Duration(milliseconds: 350), this.curve = Curves.easeOut});

  @override
  State<AnimatedChatBubble> createState() => _AnimatedChatBubbleState();
}

class _AnimatedChatBubbleState extends State<AnimatedChatBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _offset;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _offset = Tween<Offset>(begin: const Offset(0.0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: _ctrl, curve: widget.curve));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offset,
      child: FadeTransition(
        opacity: _fade,
        child: widget.child,
      ),
    );
  }
}
