// lib/views/study_screen.dart

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/Utils/app_theme.dart';
import '../../viewmodels/flashcard_viewmodel.dart';
import '../widgets/studyScreenWidgets/flashcard_widget.dart';
import '../widgets/studyScreenWidgets/navigation_controls_widget.dart';
import '../widgets/studyScreenWidgets/progress_indicator_widget.dart';
import '../widgets/studyScreenWidgets/empty_state_widget.dart';
import '../widgets/flashcard_form_sheet.dart';

class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});

  void _showAddCard(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FlashcardFormSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: _buildAppBar(context),
      body: Consumer<FlashcardViewModel>(
        builder: (context, vm, _) {
          if (vm.state == ViewState.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }

          if (!vm.hasCards) {
            return EmptyStateWidget(onAddCard: () => _showAddCard(context));
          }

          return _buildStudyBody(context, vm);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCard(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Card',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('FlashCards'),
          Consumer<FlashcardViewModel>(
            builder: (_, vm, __) => Text(
              vm.hasCards
                  ? '${vm.totalCards} card${vm.totalCards != 1 ? 's' : ''}'
                  : 'No cards yet',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => _showDeckView(context),
          icon: const Icon(Icons.view_list_rounded),
          tooltip: 'Manage Deck',
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildStudyBody(BuildContext context, FlashcardViewModel vm) {
    final card = vm.currentCard!;

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress
              CardProgressIndicator(
                current: vm.currentIndex + 1,
                total: vm.totalCards,
              ),
              const SizedBox(height: 20),

              // Card — owns tap-to-flip and swipe-to-navigate
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: FlashcardWidget(
                  key: ValueKey(card.id),
                  card: card,
                  isAnswerVisible: vm.isAnswerVisible,
                  onToggle: vm.toggleAnswer,
                  onSwipeLeft: vm.goToNext,
                  onSwipeRight: vm.goToPrevious,
                ),
              ),
              const SizedBox(height: 25),

              // Navigation controls
              NavigationControls(
                canGoPrevious: vm.canGoPrevious,
                canGoNext: vm.canGoNext,
                isAnswerVisible: vm.isAnswerVisible,
                onPrevious: vm.goToPrevious,
                onNext: vm.goToNext,
                onToggleAnswer: vm.toggleAnswer,
              ),
              const SizedBox(height: 20),

              // Quick actions
              _buildCardActions(context, vm),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardActions(BuildContext context, FlashcardViewModel vm) {
    final card = vm.currentCard!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ActionChip(
          icon: Icons.edit_outlined,
          label: 'Edit',
          color: AppTheme.primary,
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => FlashcardFormSheet(existingCard: card),
            );
          },
        ),
        const SizedBox(width: 12),
        _ActionChip(
          icon: Icons.delete_outline_rounded,
          label: 'Delete',
          color: AppTheme.errorColor,
          onTap: () => _confirmDelete(context, vm),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, FlashcardViewModel vm) {
    final card = vm.currentCard!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Card?'),
        content: Text('Delete this card?\n\n"${card.question}"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await vm.deleteFlashcard(card.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Card deleted'),
                    backgroundColor: AppTheme.errorColor,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showDeckView(BuildContext context) {
    Navigator.pushNamed(context, '/deck');
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
