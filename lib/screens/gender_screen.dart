import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() { _loading = true; _result = null; _error = null; });
    try {
      final r = await http.get(Uri.parse('https://api.genderize.io/?name=${Uri.encodeComponent(name)}'));
      final data = jsonDecode(r.body);
      setState(() { _result = data; _loading = false; });
    } catch (e) {
      setState(() { _error = 'No se pudo conectar. Verifica tu internet.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMale = _result?['gender'] == 'male';
    final prob = ((_result?['probability'] ?? 0) * 100).round();
    final accentColor = isMale ? const Color(0xFF8BA7C8) : const Color(0xFFD4896A);

    return Scaffold(
      appBar: AppBar(title: const Text('Predictor de Género')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInputCard(),
            const SizedBox(height: 16),
            if (_loading) _buildLoading(),
            if (_error != null) _buildError(_error!),
            if (_result != null) _buildResult(isMale, prob, accentColor),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1A0E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚧ Predictor de Género',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
          const SizedBox(height: 4),
          const Text('Ingresa un nombre y predecimos el género',
              style: TextStyle(color: Color(0xFF9E8B6A), fontSize: 13)),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            style: const TextStyle(color: Color(0xFFE8D5A3)),
            decoration: const InputDecoration(hintText: 'Ej: María, Carlos, Alex...'),
            onSubmitted: (_) => _predict(),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loading ? null : _predict,
            child: const Text('Predecir género'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(color: Color(0xFFB5835A)),
      ),
    );
  }

  Widget _buildError(String msg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.red, fontSize: 14))),
      ]),
    );
  }

  Widget _buildResult(bool isMale, int prob, Color accentColor) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Text(isMale ? '👨' : '👩', style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 8),
          Text(_result!['name'] ?? '',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isMale ? Icons.male : Icons.female, color: accentColor, size: 20),
                const SizedBox(width: 6),
                Text(
                  isMale ? 'Masculino ♂' : 'Femenino ♀',
                  style: TextStyle(color: accentColor, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Confianza', style: TextStyle(color: Color(0xFF9E8B6A), fontSize: 12)),
                  Text('$prob%', style: TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: prob / 100,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation(accentColor),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Text('${_result!['count'] ?? 0} muestras analizadas',
                  style: const TextStyle(color: Color(0xFF9E8B6A), fontSize: 11)),
            ],
          ),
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