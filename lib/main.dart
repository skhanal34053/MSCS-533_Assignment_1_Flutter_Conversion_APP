// This is the main entry point of the Flutter application.
// It initializes the app and sets up the home page.
import 'package:flutter/material.dart';

void main() {
  runApp(const ConversionApp());
}

// The root widget of the application.
class ConversionApp extends StatelessWidget {
  const ConversionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Measures Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const ConversionHomePage(),
    );
  }
}

// The home page widget where the conversion logic resides.
class ConversionHomePage extends StatefulWidget {
  const ConversionHomePage({super.key});

  @override
  State<ConversionHomePage> createState() => _ConversionHomePageState();
}

class _ConversionHomePageState extends State<ConversionHomePage> {
  final TextEditingController _valueController = TextEditingController();
  String _fromUnit = 'meters';
  String _toUnit = 'feet';
  String _result = '';

  // Conversion rates between units.
  final Map<String, double> conversionRates = {
    'meters_to_feet': 3.28084,
    'feet_to_meters': 0.3048,
    'kilograms_to_pounds': 2.20462,
    'pounds_to_kilograms': 0.453592,
  };

  // List of all available units.
  static const List<String> allUnits = ['meters', 'feet', 'kilograms', 'pounds'];

  // Returns valid conversion options based on the selected "From" unit.
  List<String> _getValidConversions(String fromUnit) {
    if (fromUnit == 'meters' || fromUnit == 'feet') {
      return ['meters', 'feet'];
    } else {
      return ['kilograms', 'pounds'];
    }
  }

  // Handles the conversion logic and updates the result.
  void _convert() {
    double? value = double.tryParse(_valueController.text);
    if (value == null) {
      setState(() => _result = 'Invalid input');
      return;
    }

    if (_fromUnit == _toUnit) {
      setState(() => _result = '$value $_fromUnit is $value $_toUnit');
      return;
    }

    String key = '${_fromUnit}_to_${_toUnit}';
    double? rate = conversionRates[key];

    setState(() {
      _result = rate != null
          ? '$value $_fromUnit are ${(value * rate).toStringAsFixed(3)} $_toUnit'
          : 'Conversion not supported';
    });
  }

  // Builds dropdown menu items dynamically based on valid options.
  List<DropdownMenuItem<String>> _buildDropdownItems(String selectedUnit, bool isFromUnit) {
    List<String> validConversions = isFromUnit ? allUnits : _getValidConversions(_fromUnit);

    return allUnits.map((unit) {
      bool isEnabled = validConversions.contains(unit);
      return DropdownMenuItem<String>(
        value: unit,
        enabled: isEnabled,
        child: Text(
          unit,
          style: TextStyle(color: isEnabled ? Colors.black : Colors.grey),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Measures Converter'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Value', style: TextStyle(fontSize: 18)),
            TextField(
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'Enter value'),
            ),
            const SizedBox(height: 16),
            const Text('From', style: TextStyle(fontSize: 18)),
            DropdownButton<String>(
              value: _fromUnit,
              items: _buildDropdownItems(_fromUnit, true),
              onChanged: (value) {
                setState(() {
                  _fromUnit = value!;
                  // Automatically update the "To" unit to a different valid option
                  List<String> validConversions = _getValidConversions(_fromUnit);
                  _toUnit = validConversions.firstWhere((unit) => unit != _fromUnit);
                });
              },
            ),
            const SizedBox(height: 16),
            const Text('To', style: TextStyle(fontSize: 18)),
            DropdownButton<String>(
              value: _toUnit,
              items: _buildDropdownItems(_toUnit, false),
              onChanged: (value) {
                if (value != null && _buildDropdownItems(_toUnit, false).any((item) => item.value == value && item.enabled)) {
                  setState(() {
                    _toUnit = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _convert,
              child: const Text('Convert'),
            ),
            const SizedBox(height: 16),
            Text(
              _result,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
