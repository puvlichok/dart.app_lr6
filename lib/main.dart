import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const LoadCalculatorApp());
}

class LoadCalculatorApp extends StatelessWidget {
  const LoadCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Навантаження за УД (лаб №6)',
      theme: ThemeData(primarySwatch: Colors.deepPurple, useMaterial3: true),
      home: const LoadCalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LoadCalculatorScreen extends StatefulWidget {
  const LoadCalculatorScreen({super.key});

  @override
  State<LoadCalculatorScreen> createState() => _LoadCalculatorScreenState();
}

class _LoadCalculatorScreenState extends State<LoadCalculatorScreen> {
  final List<Map<String, dynamic>> equipment = [];

  String result = '';

  void _addEquipment() {
    setState(() {
      equipment.add({
        'name': 'ЕП ${equipment.length + 1}',
        'pn': 10.0,
        'n': 5,
        'kv': 0.65,
        'cosPhi': 0.85,
      });
    });
  }

  void _removeEquipment(int index) {
    setState(() => equipment.removeAt(index));
    _calculate();
  }

  void _calculate() {
    double pSm = 0.0;
    double qSm = 0.0;
    double sumPn = 0.0;
    double sumPnSquare = 0.0;

    for (var eq in equipment) {
      double pn = eq['pn'];
      int n = eq['n'];
      double kv = eq['kv'];
      double cosPhi = eq['cosPhi'];

      double p = n * pn * kv;
      double q = p * (sqrt(1 - cosPhi * cosPhi) / cosPhi);

      pSm += p;
      qSm += q;
      sumPn += n * pn;
      sumPnSquare += n * pn * pn;
    }

    double kvGroup = sumPn > 0 ? pSm / sumPn : 0;
    double ne = sumPn > 0 ? (sumPn * sumPn) / sumPnSquare : 0;

    double km = _getKm(kvGroup, ne);

    double pp = km * pSm;
    double qp = ne <= 10 ? 1.1 * qSm : qSm;
    double sp = sqrt(pp * pp + qp * qp);
    double ip = pp / (0.38 * sqrt(3));

    setState(() {
      result = 'Pсм = ${pSm.toStringAsFixed(2)} кВт\n'
          'Qсм = ${qSm.toStringAsFixed(2)} кВАр\n'
          'Kв = ${kvGroup.toStringAsFixed(3)}\n'
          'nе = ${ne.toStringAsFixed(1)}\n'
          'Kм = ${km.toStringAsFixed(3)}\n'
          'Pp = ${pp.toStringAsFixed(2)} кВт\n'
          'Qp = ${qp.toStringAsFixed(2)} кВАр\n'
          'Sp = ${sp.toStringAsFixed(2)} кВА\n'
          'Ip = ${ip.toStringAsFixed(2)} А';
    });
  }

  double _getKm(double kv, double ne) {
    if (ne <= 4) return 1.0 + 0.5 * (1 - kv);
    if (ne <= 10) return 1.0 + 0.3 * (1 - kv);
    return 1.0 + 0.15 * (1 - kv);
  }

  @override
  void initState() {
    super.initState();
    equipment.addAll([
      {'name': 'Верстати', 'pn': 22.0, 'n': 12, 'kv': 0.65, 'cosPhi': 0.85},
      {'name': 'Насоси', 'pn': 15.0, 'n': 8, 'kv': 0.75, 'cosPhi': 0.88},
      {'name': 'Вентилятори', 'pn': 7.5, 'n': 20, 'kv': 0.70, 'cosPhi': 0.82},
      {'name': 'Крани', 'pn': 30.0, 'n': 4, 'kv': 0.45, 'cosPhi': 0.75},
    ]);
    _calculate();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Навантаження за методом УД'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Обладнання'),
              Tab(text: 'Результати'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildEquipmentTab(),
            _buildResultTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _addEquipment,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildEquipmentTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: equipment.length,
      itemBuilder: (context, index) {
        final eq = equipment[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: TextEditingController(text: eq['name']),
                        decoration: const InputDecoration(labelText: 'Назва'),
                        onChanged: (v) => eq['name'] = v,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeEquipment(index),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _numberField('Pn, кВт', eq['pn'], (v) => eq['pn'] = v)),
                    Expanded(child: _numberField('К-сть', eq['n'].toDouble(), (v) => eq['n'] = v.toInt())),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _numberField('kv', eq['kv'], (v) => eq['kv'] = v)),
                    Expanded(child: _numberField('cos φ', eq['cosPhi'], (v) => eq['cosPhi'] = v)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _numberField(String label, double value, Function(double) onChange) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: TextEditingController(text: value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (v) => onChange(double.tryParse(v) ?? 0),
      ),
    );
  }

  Widget _buildResultTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ElevatedButton(onPressed: _calculate, child: const Text('Оновити розрахунок')),
          const SizedBox(height: 20),
          if (result.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(result, style: const TextStyle(fontSize: 17)),
              ),
            ),
        ],
      ),
    );
  }
}