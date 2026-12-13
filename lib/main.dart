import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const PassGenApp());

class PassGenApp extends StatelessWidget {
  const PassGenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Password Generator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double _length = 16;
  bool _upper = true;
  bool _lower = true;
  bool _numbers = true;
  bool _symbols = true;
  String _password = '';

  static const _upperChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _lowerChars = 'abcdefghijklmnopqrstuvwxyz';
  static const _numberChars = '0123456789';
  static const _symbolChars = '!@#\$%^&*()-_=+[]{};:,.<>?';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    final pools = <String>[
      if (_upper) _upperChars,
      if (_lower) _lowerChars,
      if (_numbers) _numberChars,
      if (_symbols) _symbolChars,
    ];
    if (pools.isEmpty) {
      setState(() => _password = '');
      return;
    }
    final rnd = Random.secure();
    final len = _length.round();
    final all = pools.join();
    final chars = <String>[];
    // pastikan tiap jenis terpilih muncul minimal sekali
    for (final p in pools) {
      if (chars.length < len) chars.add(p[rnd.nextInt(p.length)]);
    }
    while (chars.length < len) {
      chars.add(all[rnd.nextInt(all.length)]);
    }
    chars.shuffle(rnd);
    setState(() => _password = chars.join());
  }

  int get _poolSize =>
      (_upper ? 26 : 0) + (_lower ? 26 : 0) + (_numbers ? 10 : 0) + (_symbols ? 26 : 0);

  (String, Color) get _strength {
    if (_poolSize == 0) return ('-', Colors.grey);
    final bits = _length * (log(_poolSize) / ln2);
    if (bits < 40) return ('Lemah', Colors.redAccent);
    if (bits < 60) return ('Sedang', Colors.orangeAccent);
    if (bits < 80) return ('Kuat', Colors.lightGreen);
    return ('Sangat kuat', Colors.greenAccent);
  }

  Future<void> _copy() async {
    if (_password.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _password));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password disalin')),
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: (v) {
        onChanged(v);
        _generate();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = _strength;
    return Scaffold(
      appBar: AppBar(title: const Text('Password Generator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SelectableText(
                    _password.isEmpty ? 'Pilih minimal 1 jenis karakter' : _password,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Kekuatan: $label',
                      style: TextStyle(color: color, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Generate'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copy,
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Panjang: ${_length.round()}',
              style: const TextStyle(fontSize: 16)),
          Slider(
            value: _length,
            min: 4,
            max: 64,
            divisions: 60,
            label: _length.round().toString(),
            onChanged: (v) => setState(() => _length = v),
            onChangeEnd: (_) => _generate(),
          ),
          _switch('Huruf besar (A-Z)', _upper, (v) => _upper = v),
          _switch('Huruf kecil (a-z)', _lower, (v) => _lower = v),
          _switch('Angka (0-9)', _numbers, (v) => _numbers = v),
          _switch('Simbol (!@#...)', _symbols, (v) => _symbols = v),
        ],
      ),
    );
  }
}
