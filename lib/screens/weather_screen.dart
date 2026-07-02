import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _loading = false;
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() { super.initState(); _fetch(); }

  String _getWeatherEmoji(int code) {
    if (code == 0) return '☀️';
    if (code <= 2) return '🌤';
    if (code == 3) return '☁️';
    if (code <= 57) return '🌦';
    if (code <= 67) return '🌧';
    if (code <= 77) return '❄️';
    if (code <= 82) return '🌦';
    if (code <= 99) return '⛈';
    return '🌡';
  }

  String _getWeatherDesc(int code) {
    if (code == 0) return 'Cielo despejado';
    if (code == 1) return 'Mayormente despejado';
    if (code == 2) return 'Parcialmente nublado';
    if (code == 3) return 'Nublado';
    if (code <= 57) return 'Llovizna';
    if (code <= 67) return 'Lluvia';
    if (code <= 77) return 'Nevada';
    if (code <= 82) return 'Chubascos';
    if (code <= 99) return 'Tormenta eléctrica';
    return 'Variable';
  }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
            '?latitude=18.4801&longitude=-69.9022'
            '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,apparent_temperature,precipitation'
            '&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,weather_code'
            '&timezone=America/Santo_Domingo&forecast_days=7',
      );
      final r = await http.get(url);
      setState(() { _data = jsonDecode(r.body); _loading = false; });
    } catch (e) {
      setState(() { _error = 'No se pudo obtener el clima.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clima en República Dominicana'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _fetch)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFB5835A)))
          : _error != null
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('⚠️', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: Colors.white54)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _fetch, child: const Text('Reintentar')),
      ]))
          : _data == null ? const SizedBox() : _buildWeather(),
    );
  }

  Widget _buildWeather() {
    final c = _data!['current'] as Map;
    final daily = _data!['daily'] as Map;
    final temp = (c['temperature_2m'] as num).round();
    final feels = (c['apparent_temperature'] as num).round();
    final humidity = (c['relative_humidity_2m'] as num).round();
    final wind = (c['wind_speed_10m'] as num).round();
    final code = (c['weather_code'] as num).round();
    final maxTemps = daily['temperature_2m_max'] as List;
    final minTemps = daily['temperature_2m_min'] as List;
    final rainProbs = daily['precipitation_probability_max'] as List;
    final codes = daily['weather_code'] as List;
    final days = ['Hoy', 'Mañana', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFFB5835A).withOpacity(0.3), const Color(0xFF2C1A0E)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(_getWeatherEmoji(code), style: const TextStyle(fontSize: 72)),
                Text('$temp°C',
                    style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w800, height: 1.1, color: Color(0xFFE8D5A3))),
                Text(_getWeatherDesc(code),
                    style: const TextStyle(fontSize: 16, color: Color(0xFF9E8B6A))),
                const SizedBox(height: 4),
                const Text('Santo Domingo, República Dominicana',
                    style: TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _statCard('💧', 'Humedad', '$humidity%'),
              _statCard('💨', 'Viento', '$wind km/h'),
              _statCard('🌡', 'Sensación', '$feels°C'),
              _statCard('🌧', 'Prob. lluvia', '${rainProbs[0]}%'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2C1A0E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Próximos 7 días',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF9E8B6A))),
                const SizedBox(height: 12),
                ...List.generate(7, (i) => _dayRow(
                  days[i % days.length],
                  (codes[i] as num).round(),
                  (maxTemps[i] as num).round(),
                  (minTemps[i] as num).round(),
                  (rainProbs[i] as num).round(),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String emoji, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1A0E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$emoji  $label', style: const TextStyle(color: Color(0xFF9E8B6A), fontSize: 11)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
        ],
      ),
    );
  }

  Widget _dayRow(String day, int code, int max, int min, int rain) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 48, child: Text(day, style: const TextStyle(fontSize: 13, color: Color(0xFF9E8B6A)))),
          Text(_getWeatherEmoji(code), style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text('$rain%', style: const TextStyle(fontSize: 11, color: Color(0xFFB5835A))),
          const Spacer(),
          Text('$min°', style: const TextStyle(fontSize: 13, color: Colors.white38)),
          const SizedBox(width: 6),
          Container(
            width: 60, height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: const LinearGradient(colors: [Color(0xFF8B6914), Color(0xFFD4896A)]),
            ),
          ),
          const SizedBox(width: 6),
          Text('$max°', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFE8D5A3))),
        ],
      ),
    );
  }
}