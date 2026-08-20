import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/calc_button.dart';
import '../widgets/flip_result.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CalculatorProvider(),
      child: const _HomeScreenBody(),
    );
  }
}

class _HomeScreenBody extends StatelessWidget {
  const _HomeScreenBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('ProCalc',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(provider.isScientific
                ? Icons.functions
                : Icons.calculate_outlined),
            tooltip: 'Toggle scientific mode',
            onPressed: () => context.read<CalculatorProvider>().toggleMode(),
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const HistoryScreen(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
          child: Column(
            children: [
              _buildDisplay(context, provider),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: provider.isScientific
                      ? _buildScientificPad(context)
                      : _buildStandardPad(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisplay(BuildContext context, CalculatorProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              provider.expression.isEmpty ? ' ' : provider.expression,
              style: TextStyle(fontSize: 22, color: Colors.white.withOpacity(0.55)),
            ),
          ),
          const SizedBox(height: 12),
          FlipResult(
            text: provider.result,
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w300,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardPad(BuildContext context) {
    final p = context.read<CalculatorProvider>();
    final buttons = [
      ['C', '(', ')', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['%', '0', '.', '='],
    ];

    return Column(
      children: buttons.map((row) {
        return Expanded(
          child: Row(
            children: row.map((label) {
              return Expanded(
                child: CalcButton(
                  label: label,
                  backgroundColor: _colorFor(label),
                  onTap: () => _handleTap(p, label),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildScientificPad(BuildContext context) {
    final p = context.read<CalculatorProvider>();
    final buttons = [
      ['sin(', 'cos(', 'tan(', 'C'],
      ['log(', 'ln(', '√(', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['π', '0', '.', '='],
    ];

    return Column(
      children: buttons.map((row) {
        return Expanded(
          child: Row(
            children: row.map((label) {
              return Expanded(
                child: CalcButton(
                  label: label,
                  fontSize: label.length > 2 ? 18 : 24,
                  backgroundColor: _colorFor(label),
                  onTap: () => _handleTap(p, label),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Color _colorFor(String label) {
    if (label == '=') return AppTheme.equalsColor;
    if (['÷', '×', '−', '+', '%'].contains(label)) return AppTheme.operatorColor;
    if (label == 'C') return AppTheme.functionColor;
    if (RegExp(r'^[0-9.]$').hasMatch(label)) return AppTheme.numberColor;
    return AppTheme.functionColor;
  }

  void _handleTap(CalculatorProvider p, String label) {
    switch (label) {
      case 'C':
        p.clear();
        break;
      case '=':
        p.calculate();
        break;
      default:
        p.input(label);
    }
  }
}
