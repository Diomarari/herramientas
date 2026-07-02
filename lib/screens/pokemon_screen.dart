import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audioplayers/audioplayers.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _controller = TextEditingController();
  final _player = AudioPlayer();
  bool _loading = false;
  Map<String, dynamic>? _pokemon;
  String? _error;
  bool _playingSound = false;

  final Map<String, Color> _typeColors = {
    'fire': Color(0xFFE25822), 'water': Color(0xFF378ADD), 'grass': Color(0xFF1D9E75),
    'electric': Color(0xFFEF9F27), 'psychic': Color(0xFFD4537E), 'ice': Color(0xFF5DCAA5),
    'dragon': Color(0xFF534AB7), 'dark': Color(0xFF444441), 'fairy': Color(0xFFF0997B),
    'normal': Color(0xFF888780), 'fighting': Color(0xFFBA7517), 'poison': Color(0xFF9B59B6),
    'ground': Color(0xFFEF9F27), 'flying': Color(0xFF85B7EB), 'bug': Color(0xFF639922),
    'rock': Color(0xFF5F5E5A), 'ghost': Color(0xFF534AB7), 'steel': Color(0xFF85B7EB),
  };

  Future<void> _fetch() async {
    final name = _controller.text.trim().toLowerCase();
    if (name.isEmpty) return;
    setState(() { _loading = true; _pokemon = null; _error = null; });
    try {
      final r = await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/$name'));
      if (r.statusCode != 200) throw Exception('Not found');
      setState(() { _pokemon = jsonDecode(r.body); _loading = false; });
    } catch (e) {
      setState(() { _error = 'Pokémon "$name" no encontrado. Prueba con otro nombre.'; _loading = false; });
    }
  }

  Future<void> _playSound() async {
    final cryUrl = _pokemon?['cries']?['latest'];
    if (cryUrl == null) return;
    if (_playingSound) {
      await _player.stop();
      setState(() => _playingSound = false);
    } else {
      setState(() => _playingSound = true);
      await _player.play(UrlSource(cryUrl));
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playingSound = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A24),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('⚡ Pokédex',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Busca cualquier Pokémon por nombre',
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(hintText: 'Ej: pikachu, charizard, mewtwo...'),
                    onSubmitted: (_) => _fetch(),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _fetch,
                    icon: const Icon(Icons.catching_pokemon, size: 18),
                    label: const Text('Buscar Pokémon'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_loading) const Center(child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )),
            if (_error != null) Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 14)),
            ),
            if (_pokemon != null) _buildPokemon(),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemon() {
    final p = _pokemon!;
    final id = p['id'] as int;
    final name = p['name'] as String;
    final types = (p['types'] as List).map((t) => t['type']['name'] as String).toList();
    final abilities = (p['abilities'] as List);
    final stats = (p['stats'] as List);
    final imgUrl = p['sprites']['other']['official-artwork']['front_default']
        ?? p['sprites']['front_default'];
    final baseExp = p['base_experience'];
    final height = (p['height'] as int) / 10;
    final weight = (p['weight'] as int) / 10;
    final primaryType = types.first;
    final typeColor = _typeColors[primaryType] ?? const Color(0xFF6C63FF);
    final hasCry = p['cries']?['latest'] != null;

    return Column(
      children: [
        // Header card with image
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: typeColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: typeColor.withOpacity(0.4)),
          ),
          child: Column(
            children: [
              Text('#${id.toString().padLeft(3, '0')}',
                  style: const TextStyle(color: Colors.white38, fontSize: 12, letterSpacing: 1)),
              if (imgUrl != null)
                CachedNetworkImage(
                  imageUrl: imgUrl,
                  height: 160,
                  width: 160,
                  placeholder: (ctx, _) => const SizedBox(
                    height: 160, width: 160,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (ctx, _, __) => const Icon(Icons.catching_pokemon, size: 80, color: Colors.white24),
                ),
              Text(name.toUpperCase(),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 1)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: types.map((t) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: (_typeColors[t] ?? typeColor).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: (_typeColors[t] ?? typeColor).withOpacity(0.5)),
                  ),
                  child: Text(t.toUpperCase(),
                      style: TextStyle(color: _typeColors[t] ?? typeColor, fontSize: 11, fontWeight: FontWeight.w600)),
                )).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Stats row
        Row(
          children: [
            Expanded(child: _miniStat('Exp. Base', '$baseExp')),
            const SizedBox(width: 10),
            Expanded(child: _miniStat('Altura', '${height}m')),
            const SizedBox(width: 10),
            Expanded(child: _miniStat('Peso', '${weight}kg')),
          ],
        ),
        const SizedBox(height: 12),
        // Abilities
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A24),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Habilidades', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white60)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: abilities.map((a) {
                  final aName = a['ability']['name'] as String;
                  final isHidden = a['is_hidden'] as bool;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isHidden
                          ? const Color(0xFF9B59B6).withOpacity(0.15)
                          : const Color(0xFF6C63FF).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isHidden
                            ? const Color(0xFF9B59B6).withOpacity(0.4)
                            : const Color(0xFF6C63FF).withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isHidden) const Text('✨ ', style: TextStyle(fontSize: 12)),
                        Text(aName,
                            style: TextStyle(
                              color: isHidden ? const Color(0xFF9B59B6) : const Color(0xFFa89cff),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            )),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Base stats
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A24),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estadísticas base', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white60)),
              const SizedBox(height: 12),
              ...stats.map((s) {
                final statName = s['stat']['name'] as String;
                final val = s['base_stat'] as int;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(statName, style: const TextStyle(fontSize: 11, color: Colors.white54)),
                      ),
                      SizedBox(
                        width: 36,
                        child: Text('$val', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: val / 255,
                            backgroundColor: Colors.white.withOpacity(0.08),
                            valueColor: AlwaysStoppedAnimation(typeColor),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        // Sound button
        if (hasCry) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _playSound,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _playingSound
                    ? typeColor.withOpacity(0.2)
                    : const Color(0xFF1A1A24),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: typeColor.withOpacity(_playingSound ? 0.6 : 0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _playingSound ? Icons.pause_circle : Icons.volume_up,
                    color: typeColor,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _playingSound ? 'Reproduciendo sonido...' : '🔊 Escuchar sonido del Pokémon',
                    style: TextStyle(color: typeColor, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _miniStat(String label, String val) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.white38)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    _controller.dispose();
    super.dispose();
  }
}
