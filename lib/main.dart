import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0D12),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF71E0C0),
          surface: Color(0xFF151922),
        ),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const _rows = <List<String>>[
    ['AC', '+/−', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '⌫', '='],
  ];

  String _input = '0';
  String _expression = '';
  String? _operator;
  double? _storedValue;
  bool _replaceInput = false;
  bool _hasError = false;

  void _press(String key) {
    setState(() {
      if (key == 'AC') {
        _clear();
      } else if (_hasError && key != 'AC') {
        _clear();
        if (_isDigit(key) || key == '.') _enterDigit(key);
      } else if (_isDigit(key) || key == '.') {
        _enterDigit(key);
      } else if (key == '+/−') {
        _toggleSign();
      } else if (key == '%') {
        _percentage();
      } else if (key == '⌫') {
        _deleteLast();
      } else if (key == '=') {
        _calculate();
      } else {
        _chooseOperator(key);
      }
    });
  }

  bool _isDigit(String key) =>
      key.length == 1 && key.codeUnitAt(0) >= 48 && key.codeUnitAt(0) <= 57;

  void _clear() {
    _input = '0';
    _expression = '';
    _operator = null;
    _storedValue = null;
    _replaceInput = false;
    _hasError = false;
  }

  void _enterDigit(String key) {
    if (key == '.' && !_replaceInput && _input.contains('.')) return;

    if (_replaceInput) {
      _input = key == '.' ? '0.' : key;
      _replaceInput = false;
      return;
    }

    if (key == '.') {
      _input += '.';
    } else {
      _input = _input == '0' ? key : '$_input$key';
    }
  }

  void _toggleSign() {
    if (_input == '0') return;
    _input = _input.startsWith('-') ? _input.substring(1) : '-$_input';
  }

  void _percentage() {
    _input = _format(_number / 100);
    _replaceInput = true;
  }

  void _deleteLast() {
    if (_replaceInput) return;
    if (_input.length <= 1 || (_input.length == 2 && _input.startsWith('-'))) {
      _input = '0';
    } else {
      _input = _input.substring(0, _input.length - 1);
    }
  }

  void _chooseOperator(String operator) {
    if (_operator != null && !_replaceInput) {
      _evaluate();
      if (_hasError) return;
    }
    _storedValue = _number;
    _operator = operator;
    _expression = '${_format(_storedValue!)} $operator';
    _replaceInput = true;
  }

  void _calculate() {
    if (_operator == null || _storedValue == null) return;
    final left = _storedValue!;
    final right = _number;
    final operator = _operator!;
    _evaluate();
    if (!_hasError) {
      _expression = '${_format(left)} $operator ${_format(right)} =';
      _operator = null;
      _storedValue = null;
      _replaceInput = true;
    }
  }

  void _evaluate() {
    final left = _storedValue!;
    final right = _number;
    double result;
    switch (_operator) {
      case '+':
        result = left + right;
      case '−':
        result = left - right;
      case '×':
        result = left * right;
      case '÷':
        if (right == 0) {
          _input = 'Error';
          _expression = 'No se puede dividir entre cero';
          _hasError = true;
          return;
        }
        result = left / right;
      default:
        return;
    }
    _input = _format(result);
    _storedValue = result;
  }

  double get _number => double.tryParse(_input) ?? 0;

  String _format(double value) {
    if (!value.isFinite) return 'Error';
    if (value == 0) return '0';
    final rounded = double.parse(value.toStringAsPrecision(10));
    return rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF151922),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.calculate_outlined,
                      color: Color(0xFF71E0C0),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Calculadora',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'ESTÁNDAR',
                        style: TextStyle(
                          color: Color(0xFF858B98),
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Expanded(
                flex: 4,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28, top: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            _expression,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF858B98),
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              _input,
                              key: const Key('calculator-display'),
                              maxLines: 1,
                              style: TextStyle(
                                color: _hasError
                                    ? const Color(0xFFFF7B7B)
                                    : Colors.white,
                                fontSize: 64,
                                fontWeight: FontWeight.w300,
                                letterSpacing: -2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    for (var rowIndex = 0; rowIndex < _rows.length; rowIndex++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: rowIndex == _rows.length - 1 ? 0 : 11,
                          ),
                          child: Row(
                            children: [
                              for (
                                var columnIndex = 0;
                                columnIndex < _rows[rowIndex].length;
                                columnIndex++
                              ) ...[
                                if (columnIndex > 0) const SizedBox(width: 11),
                                Expanded(
                                  flex:
                                      rowIndex == _rows.length - 1 &&
                                          columnIndex == 0
                                      ? 2
                                      : 1,
                                  child: _CalculatorButton(
                                    label: _rows[rowIndex][columnIndex],
                                    onPressed: () =>
                                        _press(_rows[rowIndex][columnIndex]),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isUtility = const {'AC', '+/−', '%', '⌫'}.contains(label);
    final isOperator = const {'÷', '×', '−', '+'}.contains(label);
    final isEquals = label == '=';
    final background = isEquals
        ? const Color(0xFF71E0C0)
        : isOperator
        ? const Color(0xFF203C37)
        : isUtility
        ? const Color(0xFF20242D)
        : const Color(0xFF151922);
    final foreground = isEquals
        ? const Color(0xFF0B201A)
        : isOperator
        ? const Color(0xFF71E0C0)
        : isUtility
        ? const Color(0xFFB7BEC9)
        : Colors.white;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(22),
        child: Center(
          child: label == '⌫'
              ? Icon(Icons.backspace_outlined, color: foreground, size: 22)
              : Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: label.length > 2 ? 17 : 25,
                    fontWeight: isOperator || isEquals
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
        ),
      ),
    );
  }
}
