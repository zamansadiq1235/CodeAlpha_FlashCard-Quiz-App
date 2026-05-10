// lib/widgets/flashcard_widget.dart

// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/Utils/app_theme.dart';
import '../../../models/flashcard_model.dart';

class FlashcardWidget extends StatefulWidget {
  final Flashcard card;
  final bool isAnswerVisible;
  final VoidCallback onToggle;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;

  const FlashcardWidget({
    super.key,
    required this.card,
    required this.isAnswerVisible,
    required this.onToggle,
    this.onSwipeLeft,
    this.onSwipeRight,
  });

  @override
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends State<FlashcardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;

  // Which face is currently visible (switches at animation midpoint)
  bool _showingAnswer = false;

  // Swipe tracking
  double _dragStartX = 0;
  static const double _swipeThreshold = 50.0;

  @override
  void initState() {
    super.initState();
    _showingAnswer = widget.isAnswerVisible;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _flipAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Switch face at midpoint of flip
    _flipAnimation.addListener(() {
      final shouldShow = _flipAnimation.value >= 0.5;
      if (shouldShow != _showingAnswer) {
        setState(() => _showingAnswer = shouldShow);
      }
    });

    // Snap to correct face without animation on first build
    _controller.value = widget.isAnswerVisible ? 1.0 : 0.0;
  }

  @override
  void didUpdateWidget(FlashcardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // New card → reset without animation
    if (oldWidget.card.id != widget.card.id) {
      _controller.value = widget.isAnswerVisible ? 1.0 : 0.0;
      _showingAnswer = widget.isAnswerVisible;
      return;
    }

    // Answer toggled → animate flip
    if (oldWidget.isAnswerVisible != widget.isAnswerVisible) {
      if (widget.isAnswerVisible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ─── Gesture: pan = tap-or-swipe ───────────────────────────────────────────

  void _onPanStart(DragStartDetails d) {
    _dragStartX = d.globalPosition.dx;
  }

  void _onPanEnd(DragEndDetails d) {
    final dx = d.globalPosition.dx - _dragStartX;
    final vx = d.velocity.pixelsPerSecond.dx;

    if (dx.abs() > _swipeThreshold || vx.abs() > 300) {
      // Real swipe
      if (dx < 0 || vx < -300) {
        widget.onSwipeLeft?.call();
      } else {
        widget.onSwipeRight?.call();
      }
    } else {
      // Tap → flip
      widget.onToggle();
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: _onPanStart,
      onPanEnd: _onPanEnd,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, _) {
          final angle = _flipAnimation.value * math.pi;
          // After midpoint un-mirror the back face
          final displayAngle = angle > math.pi / 2 ? angle - math.pi : angle;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(displayAngle),
            child: _showingAnswer ? _buildAnswerFace() : _buildQuestionFace(),
          );
        },
      ),
    );
  }

  Widget _buildQuestionFace() => _CardFace(
    label: 'QUESTION',
    labelColor: AppTheme.primary,
    content: widget.card.question,
    contentColor: AppTheme.textPrimary,
    gradient: AppTheme.cardGradient,
    icon: Icons.help_outline_rounded,
    iconColor: AppTheme.primaryLight,
    hint: 'Tap card or press Show Answer',
    hintColor: AppTheme.textSecondary,
  );

  Widget _buildAnswerFace() => _CardFace(
    label: 'ANSWER',
    labelColor: Colors.white70,
    content: widget.card.answer,
    contentColor: Colors.white,
    gradient: AppTheme.answerGradient,
    icon: Icons.lightbulb_outline_rounded,
    iconColor: Colors.amber,
    hint: 'Tap card to flip back',
    hintColor: Colors.white54,
  );
}

// ─── Card face ─────────────────────────────────────────────────────────────

class _CardFace extends StatelessWidget {
  final String label;
  final Color labelColor;
  final String content;
  final Color contentColor;
  final LinearGradient gradient;
  final IconData icon;
  final Color iconColor;
  final String hint;
  final Color hintColor;

  const _CardFace({
    required this.label,
    required this.labelColor,
    required this.content,
    required this.contentColor,
    required this.gradient,
    required this.icon,
    required this.iconColor,
    required this.hint,
    required this.hintColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: labelColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Divider(color: labelColor.withOpacity(0.2), thickness: 1),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 160),
            child: Center(
              child: Text(
                content,
                style: TextStyle(
                  fontSize: content.length > 120 ? 16 : 20,
                  fontWeight: FontWeight.w500,
                  color: contentColor,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app_outlined, size: 14, color: hintColor),
                const SizedBox(width: 4),
                Text(
                  hint,
                  style: TextStyle(
                    fontSize: 12,
                    color: hintColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
