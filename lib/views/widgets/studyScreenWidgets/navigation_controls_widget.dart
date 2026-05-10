// lib/widgets/navigation_controls_widget.dart

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../../core/Utils/app_theme.dart';

class NavigationControls extends StatelessWidget {
  final bool canGoPrevious;
  final bool canGoNext;
  final bool isAnswerVisible;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToggleAnswer;

  const NavigationControls({
    super.key,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.isAnswerVisible,
    required this.onPrevious,
    required this.onNext,
    required this.onToggleAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Show Answer Button
        SizedBox(
          width: double.infinity,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              gradient: isAnswerVisible
                  ? const LinearGradient(
                      colors: [AppTheme.primaryDark, AppTheme.primary])
                  : const LinearGradient(
                      colors: [AppTheme.primaryLight, AppTheme.primary]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onToggleAnswer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isAnswerVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isAnswerVisible ? 'Hide Answer' : 'Show Answer',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Previous / Next Buttons
        Row(
          children: [
            Expanded(
              child: _NavButton(
                label: 'Previous',
                icon: Icons.arrow_back_ios_rounded,
                isEnabled: canGoPrevious,
                isLeading: true,
                onTap: onPrevious,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _NavButton(
                label: 'Next',
                icon: Icons.arrow_forward_ios_rounded,
                isEnabled: canGoNext,
                isLeading: false,
                onTap: onNext,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isEnabled;
  final bool isLeading;
  final VoidCallback onTap;

  const _NavButton({
    required this.label,
    required this.icon,
    required this.isEnabled,
    required this.isLeading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isEnabled ? 1.0 : 0.35,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isEnabled ? AppTheme.primary : AppTheme.divider,
            width: 1.5,
          ),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: isEnabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: isLeading
                    ? [
                        Icon(icon,
                            size: 16,
                            color: isEnabled
                                ? AppTheme.primary
                                : AppTheme.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isEnabled
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ]
                    : [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isEnabled
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(icon,
                            size: 16,
                            color: isEnabled
                                ? AppTheme.primary
                                : AppTheme.textSecondary),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
