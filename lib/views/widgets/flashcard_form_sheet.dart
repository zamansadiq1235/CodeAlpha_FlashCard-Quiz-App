// lib/widgets/flashcard_form_sheet.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/Utils/app_theme.dart';
import '../../models/flashcard_model.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

class FlashcardFormSheet extends StatefulWidget {
  final Flashcard? existingCard;

  const FlashcardFormSheet({super.key, this.existingCard});

  bool get isEditing => existingCard != null;

  @override
  State<FlashcardFormSheet> createState() => _FlashcardFormSheetState();
}

class _FlashcardFormSheetState extends State<FlashcardFormSheet> {
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController(
      text: widget.existingCard?.question ?? '',
    );
    _answerController = TextEditingController(
      text: widget.existingCard?.answer ?? '',
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final vm = context.read<FlashcardViewModel>();
    bool success;

    if (widget.isEditing) {
      success = await vm.updateFlashcard(
        id: widget.existingCard!.id,
        question: _questionController.text,
        answer: _answerController.text,
      );
    } else {
      success = await vm.addFlashcard(
        question: _questionController.text,
        answer: _answerController.text,
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing ? 'Flashcard updated!' : 'Flashcard created!',
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: bottomInset + 32,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.secondary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      widget.isEditing ? Icons.edit_rounded : Icons.add_rounded,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.isEditing ? 'Edit Flashcard' : 'New Flashcard',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Question Field
              _buildLabel('Question'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _questionController,
                maxLines: 3,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Enter your question here...',
                  prefixIcon: Icon(
                    Icons.help_outline_rounded,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a question';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Answer Field
              _buildLabel('Answer'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _answerController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Enter the answer here...',
                  prefixIcon: Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppTheme.accentDark,
                    size: 20,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an answer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              widget.isEditing ? 'Save Changes' : 'Create Card',
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppTheme.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}
