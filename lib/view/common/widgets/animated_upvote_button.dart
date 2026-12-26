import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-12: Animated "I face this too" button with haptic feedback animation.
class AnimatedUpvoteButton extends StatefulWidget {
  final int count;
  final bool isUpvoted;
  final VoidCallback onToggle;

  const AnimatedUpvoteButton({
    super.key,
    required this.count,
    required this.isUpvoted,
    required this.onToggle,
  });

  @override
  State<AnimatedUpvoteButton> createState() => _AnimatedUpvoteButtonState();
}

class _AnimatedUpvoteButtonState extends State<AnimatedUpvoteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleClick() {
    _controller.forward().then((_) => _controller.reverse());
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: OutlinedButton.icon(
        onPressed: _handleClick,
        style: OutlinedButton.styleFrom(
          foregroundColor: widget.isUpvoted ? AppColors.primary : Colors.grey.shade700,
          side: BorderSide(
            color: widget.isUpvoted ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        icon: Icon(
          widget.isUpvoted ? Icons.thumb_up_rounded : Icons.thumb_up_alt_outlined,
          size: 18,
        ),
        label: Text("I face this too (${widget.count})"),
      ),
    );
  }
}
