import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  List<dynamic> _results = [];
  String? _error;
  String _searchedCountry = '';

  Future<void> _fetch() async {
    final country = _controller.text.trim();
    if (country.isEmpty) return;
    setState(() { _loading = true; _results = []; _error = null; _searchedCountry = country; });
    try {
      final r = await http.get(Uri.parse('https://adamix.net/proxy.php?country=${Uri.encodeComponent(country)}'));
      final data = jsonDecode(r.body);
      setState(() {
        _results = data is List ? data : [];
        _loading = false;
        if (_results.isEmpty) _error = 'No se encontraron universidades para "$country"';
      });
    } catch (e) {
      setState(() { _error = 'Error al buscar. Verifica el nombre del país en inglés.'; _loading = false; });
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Universidades por País')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF2C1A0E),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  style: const TextStyle(color: Color(0xFFE8D5A3)),
                  decoration: const InputDecoration(
                    hintText: 'Ej: Dominican Republic, Mexico, Spain...',
                    prefixIcon: Icon(Icons.search, color: Color(0xFF9E8B6A), size: 20),
                  ),
                  onSubmitted: (_) => _fetch(),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _loading ? null : _fetch,
                  icon: const Icon(Icons.school, size: 18),
                  label: const Text('Buscar universidades'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B6914)),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF8B6914)))
                : _error != null
                ? Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.school_outlined, size: 48, color: Colors.white24),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 14)),
              ]),
            ))
                : _results.isEmpty
                ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.search, size: 48, color: Colors.white24),
              SizedBox(height: 12),
              Text('Ingresa el nombre de un país en inglés',
                  style: TextStyle(color: Colors.white38, fontSize: 14)),
            ]))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _results.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${_results.length} universidades en $_searchedCountry',
                      style: const TextStyle(color: Color(0xFF9E8B6A), fontSize: 13),
                    ),
                  );
                }
                final u = _results[i - 1];
                final web = (u['web_pages'] as List?)?.firstOrNull ?? '';
                final domain = (u['domains'] as List?)?.firstOrNull ?? 'N/A';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C1A0E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8B6914).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.school, color: Color(0xFF8B6914), size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(u['name'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFFE8D5A3))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.language, size: 14, color: Colors.white38),
                        const SizedBox(width: 4),
                        Text(domain, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                      ]),
                      if (web.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _launchUrl(web),
                          child: Row(children: [
                            const Icon(Icons.open_in_new, size: 14, color: Color(0xFFD4896A)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(web,
                                  style: const TextStyle(color: Color(0xFFD4896A), fontSize: 12),
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ]),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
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