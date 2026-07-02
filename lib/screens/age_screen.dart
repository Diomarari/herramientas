import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() { _loading = true; _result = null; _error = null; });
    try {
      final r = await http.get(Uri.parse('https://api.agify.io/?name=${Uri.encodeComponent(name)}'));
      final data = jsonDecode(r.body);
      setState(() { _result = data; _loading = false; });
    } catch (e) {
      setState(() { _error = 'No se pudo conectar. Verifica tu internet.'; _loading = false; });
    }
  }

  Map<String, dynamic> _getAgeInfo(int age) {
    if (age < 30) {
      return {
        'label': 'Joven', 'emoji': '🧑‍🎤',
        'desc': 'Llena de energía y posibilidades. El mundo está por delante.',
        'color': const Color(0xFFD4896A), 'icon': Icons.directions_run,
      };
    } else if (age < 60) {
      return {
        'label': 'Adulto', 'emoji': '👨‍💼',
        'desc': 'En la plenitud de la vida, con experiencia y madurez.',
        'color': const Color(0xFFB5835A), 'icon': Icons.work,
      };
    } else {
      return {
        'label': 'Anciano', 'emoji': '👴',
        'desc': 'Con sabiduría y experiencia acumulada a lo largo de los años.',
        'color': const Color(0xFF9E8B6A), 'icon': Icons.elderly,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Predictor de Edad')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2C1A0E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🎂 Predictor de Edad',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
                  const SizedBox(height: 4),
                  const Text('Ingresa un nombre y estimamos la edad',
                      style: TextStyle(color: Color(0xFF9E8B6A), fontSize: 13)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    style: const TextStyle(color: Color(0xFFE8D5A3)),
                    decoration: const InputDecoration(hintText: 'Ej: Ana, Pedro, John...'),
                    onSubmitted: (_) => _predict(),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loading ? null : _predict,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4896A)),
                    child: const Text('Predecir edad'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_loading) const Center(child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: Color(0xFFD4896A)),
            )),
            if (_error != null) Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
            if (_result != null) _buildResult(),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    final age = _result!['age'] ?? 0;
    final info = _getAgeInfo(age);
    final color = info['color'] as Color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Text(info['emoji'] as String, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 12),
          Text(_result!['name'] ?? '',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$age', style: TextStyle(fontSize: 72, fontWeight: FontWeight.w800, color: color, height: 1)),
              const SizedBox(width: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('años', style: TextStyle(fontSize: 16, color: Colors.white54)),
                  Text('estimados', style: TextStyle(fontSize: 12, color: Colors.white38)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(info['icon'] as IconData, color: color, size: 20),
                const SizedBox(width: 8),
                Text(info['label'] as String,
                    style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(info['desc'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9E8B6A), fontSize: 14, height: 1.5)),
          const SizedBox(height: 8),
          Text('${_result!['count'] ?? 0} muestras analizadas',
              style: const TextStyle(color: Colors.white30, fontSize: 11)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}