import 'package:flutter/material.dart';
import 'load_calculator.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Навантаження',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),
      home: const LoadCalculatorScreen(),
    );
  }
}

class LoadCalculatorScreen extends StatefulWidget {
  const LoadCalculatorScreen({super.key});

  @override
  State<LoadCalculatorScreen> createState() => _LoadCalculatorScreenState();
}

class _LoadCalculatorScreenState extends State<LoadCalculatorScreen> {
  late List<List<TextEditingController>> controllers;
  LoadResults? results;

  final names = [
    'Шліфувальний',
    'Свердлильний',
    'Фугувальний',
    'Циркулярна пила',
    'Прес',
    'Полірувальний',
    'Фрезерний',
    'Вентилятор',
    'Зварювальний',
    'Сушильна шафа',
  ];

  @override
  void initState() {
    super.initState();
    controllers =
        List.generate(10, (_) => List.generate(7, (_) => TextEditingController()));
  }

  void calculate() {
    List<EPData> list = [];

    for (int i = 0; i < 10; i++) {
      list.add(EPData(
        efficiency: double.tryParse(controllers[i][0].text) ?? 0,
        cosPhi: double.tryParse(controllers[i][1].text) ?? 0,
        voltage: double.tryParse(controllers[i][2].text) ?? 0,
        quantity: double.tryParse(controllers[i][3].text) ?? 0,
        power: double.tryParse(controllers[i][4].text) ?? 0,
        utilizationFactor: double.tryParse(controllers[i][5].text) ?? 0,
        tgPhi: double.tryParse(controllers[i][6].text) ?? 0,
      ));
    }

    setState(() {
      results = LoadCalculator.calculate(list);
    });
  }

  void clear() {
    for (var ep in controllers) {
      for (var c in ep) c.clear();
    }
    setState(() => results = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Електричні навантаження'),
        centerTitle: true,
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: calculate,
                icon: const Icon(Icons.bolt),
                label: const Text('Розрахувати'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: clear,
                icon: const Icon(Icons.refresh),
                label: const Text('Очистити'),
              ),
            ),
          ],
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'Електроприймачі',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          // ЕП список (згортання)
          ...List.generate(10, (i) => _epTile(i)),

          const SizedBox(height: 20),

          if (results != null) ...[
            const Text(
              'Результати',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            _resultCard('Розрахункові струми на І рівні електропостачання', [
              'Шліфувальний верстат: ${results!.ip1} A',
              'Свердлильний верстат: ${results!.ip2} A',
              'Фугувальний верстат: ${results!.ip3} A',
              'Циркулярна пила: ${results!.ip4} A',
              'Прес: ${results!.ip5} A',
              'Полірувальний верстат: ${results!.ip6} A',
              'Фрезерний верстат: ${results!.ip7} A',
              'Вентилятор: ${results!.ip8} A',
              'Зварювальний трансформатор: ${results!.ip9} A',
              'Сушильна шафа: ${results!.ip10} A',
            ]),

            _resultCard('Всього ШР1 (та аналогічно ШР2, ШР3)', [
              'Груповий коефіцієнт використання: ${results!.kv}',
              'Ефективна кількість електроприймачів: ${results!.ne}',
              'Розрахункове активне навантаження: ${results!.pp}',
              'Розрахункове реактивне навантаження: ${results!.qp}',
              'Повна потужність: ${results!.sp}',
              'Розрахунковий груповий струм: ${results!.ipShr}',
            ]),

            _resultCard('Крупні електроприймачі (ТП)', [
              'Груповий коефіцієнт використання: ${results!.kv2}',
              'Ефективна кількість електроприймачів: ${results!.ne2}',
              'Розрахункове активне навантаження: ${results!.pp2}',
              'Розрахункове реактивне навантаження: ${results!.qp2}',
              'Повна потужність: ${results!.sp2}',
              'Розрахунковий груповий струм: ${results!.ipShr2}',
            ]),

            _resultCard('Загальне навантаження цеху', [
              'Груповий коефіцієнт використання: ${results!.kvAll}',
              'Ефективна кількість електроприймачів: ${results!.neAll}',
              'Розрахункове активне навантаження: ${results!.ppAll}',
              'Розрахункове реактивне навантаження: ${results!.qpAll}',
              'Повна потужність: ${results!.spAll}',
              'Розрахунковий груповий струм: ${results!.ipShrAll}',
            ]),
          ]
        ],
      ),
    );
  }

  // ---------- UI ----------

  Widget _epTile(int i) {
    return Card(
      child: ExpansionTile(
        title: Text(names[i]),
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _field('η', controllers[i][0]),
                _field('cosφ', controllers[i][1]),
                _field('U', controllers[i][2]),
                _field('n', controllers[i][3]),
                _field('P', controllers[i][4]),
                _field('Кв', controllers[i][5]),
                _field('tgφ', controllers[i][6]),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c) {
    return SizedBox(
      width: 110,
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          isDense: true,
        ),
      ),
    );
  }

  Widget _resultCard(String title, List<String> items) {
    return Card(
      child: ExpansionTile(
        title: Text(title),
        children: items
            .map((e) => ListTile(
          title: Text(e),
        ))
            .toList(),
      ),
    );
  }

  @override
  void dispose() {
    for (var ep in controllers) {
      for (var c in ep) c.dispose();
    }
    super.dispose();
  }
}