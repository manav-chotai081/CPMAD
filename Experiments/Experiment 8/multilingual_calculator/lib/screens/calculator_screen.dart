import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalculatorTranslations {
  static const Map<String, Map<String, String>> values = {
    'en': {
      'title': 'Multilingual Calculator',
      'first_num': 'Enter First Number',
      'second_num': 'Enter Second Number',
      'result_label': 'Calculation Result:',
      'add': 'Add (+)',
      'subtract': 'Subtract (-)',
      'multiply': 'Multiply (×)',
      'divide': 'Divide (÷)',
      'clear': 'Clear',
      'error_div_zero': 'Cannot divide by zero!',
      'error_invalid': 'Please enter valid numbers',
    },
    'gu': {
      'title': 'બહુભાષી કેલ્ક્યુલેટર',
      'first_num': 'પ્રથમ સંખ્યા દાખલ કરો',
      'second_num': 'બીજી સંખ્યા દાખલ કરો',
      'result_label': 'ગણતરી પરિણામ:',
      'add': 'સરવાળો (+)',
      'subtract': 'બાદબાકી (-)',
      'multiply': 'ગુણાકાર (×)',
      'divide': 'ભાગાકાર (÷)',
      'clear': 'સાફ કરો',
      'error_div_zero': 'શૂન્ય વડે ભાગી શકાતું નથી!',
      'error_invalid': 'કૃપા કરીને માન્ય સંખ્યા દાખલ કરો',
    },
    'hi': {
      'title': 'बहुभाषी कैलकुलेटर',
      'first_num': 'पहली संख्या दर्ज करें',
      'second_num': 'दूसरी संख्या दर्ज करें',
      'result_label': 'गणना परिणाम:',
      'add': 'जोड़ (+)',
      'subtract': 'घटाव (-)',
      'multiply': 'गुणा (×)',
      'divide': 'भाग (÷)',
      'clear': 'साफ़ करें',
      'error_div_zero': 'शून्य से विभाजित नहीं किया जा सकता!',
      'error_invalid': 'कृपया मान्य संख्या दर्ज करें',
    },
  };

  static String get(String key, String lang) {
    return values[lang]?[key] ?? values['en']?[key] ?? key;
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String currentLang = 'en';
  final TextEditingController num1Controller = TextEditingController();
  final TextEditingController num2Controller = TextEditingController();

  double? result;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadLang();
  }

  Future<void> _loadLang() async {
    final prefs = await SharedPreferences.getInstance();
    String? lang = prefs.getString('calc_lang');
    if (lang != null) {
      setState(() => currentLang = lang);
    }
  }

  Future<void> _changeLang(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calc_lang', lang);
    setState(() => currentLang = lang);
  }

  void _calculate(String operation) {
    double? n1 = double.tryParse(num1Controller.text.trim());
    double? n2 = double.tryParse(num2Controller.text.trim());

    if (n1 == null || n2 == null) {
      setState(() {
        errorMessage = CalculatorTranslations.get('error_invalid', currentLang);
        result = null;
      });
      return;
    }

    setState(() {
      errorMessage = '';
      if (operation == 'add') {
        result = n1 + n2;
      } else if (operation == 'sub') {
        result = n1 - n2;
      } else if (operation == 'mul') {
        result = n1 * n2;
      } else if (operation == 'div') {
        if (n2 == 0) {
          errorMessage = CalculatorTranslations.get('error_div_zero', currentLang);
          result = null;
        } else {
          result = n1 / n2;
        }
      }
    });
  }

  void _clear() {
    num1Controller.clear();
    num2Controller.clear();
    setState(() {
      result = null;
      errorMessage = '';
    });
  }

  @override
  void dispose() {
    num1Controller.dispose();
    num2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CalculatorTranslations.get('title', currentLang)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Language Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  key: const Key('calc_lang_en'),
                  label: const Text('English'),
                  selected: currentLang == 'en',
                  onSelected: (val) {
                    if (val) _changeLang('en');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  key: const Key('calc_lang_gu'),
                  label: const Text('ગુજરાતી'),
                  selected: currentLang == 'gu',
                  onSelected: (val) {
                    if (val) _changeLang('gu');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  key: const Key('calc_lang_hi'),
                  label: const Text('हिन्दी'),
                  selected: currentLang == 'hi',
                  onSelected: (val) {
                    if (val) _changeLang('hi');
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            TextField(
              key: const Key('calcNum1Field'),
              controller: num1Controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: CalculatorTranslations.get('first_num', currentLang),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('calcNum2Field'),
              controller: num2Controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: CalculatorTranslations.get('second_num', currentLang),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Operation Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('btnAdd'),
                    onPressed: () => _calculate('add'),
                    child: Text(CalculatorTranslations.get('add', currentLang)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    key: const Key('btnSub'),
                    onPressed: () => _calculate('sub'),
                    child: Text(CalculatorTranslations.get('subtract', currentLang)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('btnMul'),
                    onPressed: () => _calculate('mul'),
                    child: Text(CalculatorTranslations.get('multiply', currentLang)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    key: const Key('btnDiv'),
                    onPressed: () => _calculate('div'),
                    child: Text(CalculatorTranslations.get('divide', currentLang)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              key: const Key('btnClear'),
              onPressed: _clear,
              child: Text(CalculatorTranslations.get('clear', currentLang)),
            ),
            const SizedBox(height: 20),

            if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
              ),

            if (result != null)
              Card(
                key: const Key('calcResultCard'),
                color: Colors.teal.shade50,
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        CalculatorTranslations.get('result_label', currentLang),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        result!.toStringAsFixed(2),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

