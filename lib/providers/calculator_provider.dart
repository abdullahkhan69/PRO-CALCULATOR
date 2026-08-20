import 'package:flutter/material.dart';
import '../models/calculation_history.dart';
import '../services/calculator_engine.dart';
import '../services/database_helper.dart';

/// The single source of truth for calculator UI state. Bridges the
/// frontend (buttons/display) with the backend (engine + database).
class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  bool _isScientific = false;
  bool _lastWasEquals = false;
  List<CalculationHistory> _history = [];

  String get expression => _expression;
  String get result => _result;
  bool get isScientific => _isScientific;
  List<CalculationHistory> get history => _history;

  CalculatorProvider() {
    loadHistory();
  }

  void toggleMode() {
    _isScientific = !_isScientific;
    notifyListeners();
  }

  void input(String value) {
    final isDigitOrDot = RegExp(r'^[0-9.]$').hasMatch(value);

    if (_lastWasEquals) {
      if (isDigitOrDot) {
        _expression = value;
        _result = '0';
      } else {
        _expression = _result + value;
      }
      _lastWasEquals = false;
    } else {
      _expression += value;
    }
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _result = '0';
    _lastWasEquals = false;
    notifyListeners();
  }

  void backspace() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
      notifyListeners();
    }
  }

  Future<void> calculate() async {
    if (_expression.isEmpty) return;

    final res = CalculatorEngine.evaluate(_expression);
    _result = res;
    _lastWasEquals = true;
    notifyListeners();

    if (res != 'Error') {
      final entry = CalculationHistory(
        expression: _expression,
        result: res,
        timestamp: DateTime.now(),
      );
      await DatabaseHelper.instance.insertHistory(entry);
      await loadHistory();
    }
  }

  Future<void> loadHistory() async {
    _history = await DatabaseHelper.instance.getHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await DatabaseHelper.instance.clearHistory();
    await loadHistory();
  }

  void useHistoryEntry(CalculationHistory entry) {
    _expression = entry.expression;
    _result = entry.result;
    _lastWasEquals = true;
    notifyListeners();
  }
}
