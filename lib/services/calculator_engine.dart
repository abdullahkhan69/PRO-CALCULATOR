import 'package:math_expressions/math_expressions.dart';

/// Backend calculation engine. Parses a human-typed expression string
/// (built from the UI's button presses) and evaluates it safely,
/// supporting standard arithmetic plus scientific functions
/// (sin, cos, tan, log, ln, sqrt, pi, percentages, parentheses).
class CalculatorEngine {
  static String evaluate(String rawExpression) {
    if (rawExpression.trim().isEmpty) return '';

    try {
      final expr = _sanitize(rawExpression);
      final parser = Parser();
      final exp = parser.parse(expr);
      final result = exp.evaluate(EvaluationType.REAL, ContextModel());

      if (result.isNaN) return 'Error';
      if (result.isInfinite) return 'Error';

      return _formatResult(result);
    } catch (_) {
      return 'Error';
    }
  }

  /// Converts calculator display symbols into syntax the math parser
  /// understands.
  static String _sanitize(String input) {
    var expr = input
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('π', '3.14159265358979')
        .replaceAll('√', 'sqrt')
        .replaceAll('%', '*0.01');

    // Auto-close any dangling open parentheses so users can hit "="
    // without manually closing every bracket.
    final opens = '('.allMatches(expr).length;
    final closes = ')'.allMatches(expr).length;
    if (opens > closes) {
      expr += ')' * (opens - closes);
    }

    return expr;
  }

  static String _formatResult(double result) {
    if (result == result.roundToDouble() && result.abs() < 1e15) {
      return result.toInt().toString();
    }
    var formatted = result.toStringAsFixed(8);
    formatted = formatted.replaceAll(RegExp(r'0+$'), '');
    if (formatted.endsWith('.')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }
    return formatted;
  }
}
