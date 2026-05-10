// lib/viewmodels/flashcard_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/database/database_helper.dart';
import '../models/flashcard_model.dart';

enum ViewState { idle, loading, error }

class FlashcardViewModel extends ChangeNotifier {
  final DatabaseHelper _dbHelper;
  final Uuid _uuid = const Uuid();

  List<Flashcard> _flashcards = [];
  int _currentIndex = 0;
  bool _isAnswerVisible = false;
  ViewState _state = ViewState.idle;
  String? _errorMessage;

  FlashcardViewModel({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper();

  // ─── Getters ───────────────────────────────────────────────────────────────

  List<Flashcard> get flashcards => _flashcards;
  int get currentIndex => _currentIndex;
  bool get isAnswerVisible => _isAnswerVisible;
  ViewState get state => _state;
  String? get errorMessage => _errorMessage;

  bool get hasCards => _flashcards.isNotEmpty;
  bool get canGoPrevious => _currentIndex > 0;
  bool get canGoNext => _currentIndex < _flashcards.length - 1;

  Flashcard? get currentCard =>
      hasCards ? _flashcards[_currentIndex] : null;

  int get totalCards => _flashcards.length;
  int get progressPercent =>
      hasCards ? ((_currentIndex + 1) / totalCards * 100).round() : 0;

  // ─── Initialization ────────────────────────────────────────────────────────

  Future<void> loadFlashcards() async {
    _setState(ViewState.loading);
    try {
      _flashcards = await _dbHelper.getAllFlashcards();
      _currentIndex = 0;
      _isAnswerVisible = false;
      _setState(ViewState.idle);
    } catch (e) {
      _errorMessage = 'Failed to load flashcards: $e';
      _setState(ViewState.error);
    }
  }

  // ─── Navigation ────────────────────────────────────────────────────────────

  void goToNext() {
    if (canGoNext) {
      _currentIndex++;
      _isAnswerVisible = false;
      notifyListeners();
    }
  }

  void goToPrevious() {
    if (canGoPrevious) {
      _currentIndex--;
      _isAnswerVisible = false;
      notifyListeners();
    }
  }

  void goToIndex(int index) {
    if (index >= 0 && index < _flashcards.length) {
      _currentIndex = index;
      _isAnswerVisible = false;
      notifyListeners();
    }
  }

  void toggleAnswer() {
    _isAnswerVisible = !_isAnswerVisible;
    notifyListeners();
  }

  void hideAnswer() {
    _isAnswerVisible = false;
    notifyListeners();
  }

  //  CRUD Operations 

  Future<bool> addFlashcard({
    required String question,
    required String answer,
  }) async {
    if (question.trim().isEmpty || answer.trim().isEmpty) return false;
    try {
      final card = Flashcard(
        id: _uuid.v4(),
        question: question.trim(),
        answer: answer.trim(),
        createdAt: DateTime.now(),
      );
      await _dbHelper.insertFlashcard(card);
      _flashcards.add(card);
      _currentIndex = _flashcards.length - 1;
      _isAnswerVisible = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add flashcard: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateFlashcard({
    required String id,
    required String question,
    required String answer,
  }) async {
    if (question.trim().isEmpty || answer.trim().isEmpty) return false;
    try {
      final index = _flashcards.indexWhere((c) => c.id == id);
      if (index == -1) return false;

      final updated = _flashcards[index].copyWith(
        question: question.trim(),
        answer: answer.trim(),
      );
      await _dbHelper.updateFlashcard(updated);
      _flashcards[index] = updated;
      _isAnswerVisible = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update flashcard: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteFlashcard(String id) async {
    try {
      await _dbHelper.deleteFlashcard(id);
      final index = _flashcards.indexWhere((c) => c.id == id);
      if (index != -1) {
        _flashcards.removeAt(index);
        if (_currentIndex >= _flashcards.length && _currentIndex > 0) {
          _currentIndex = _flashcards.length - 1;
        }
        _isAnswerVisible = false;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete flashcard: $e';
      notifyListeners();
      return false;
    }
  }

  // ─── Private ───────────────────────────────────────────────────────────────

  void _setState(ViewState state) {
    _state = state;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
