import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  bool _loading = false;
  List<dynamic> _posts = [];
  String? _error;
  static const String _blogUrl = 'https://wptavern.com';
  static const String _apiUrl = 'https://wptavern.com/wp-json/wp/v2/posts?per_page=3&_embed';

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final r = await http.get(Uri.parse(_apiUrl), headers: {'User-Agent': 'ToolboxApp/1.0'});
      final data = jsonDecode(r.body);
      setState(() { _posts = data is List ? data : []; _loading = false; });
    } catch (e) {
      setState(() { _error = 'No se pudieron cargar las noticias.'; _loading = false; });
    }
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _stripHtml(String? html) {
    if (html == null) return '';
    return html.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&nbsp;', ' ')
        .replaceAll('&#8220;', '"').replaceAll('&#8221;', '"').trim();
  }

  String? _getFeaturedImage(Map post) {
    try {
      final media = post['_embedded']?['wp:featuredmedia'];
      if (media == null || (media as List).isEmpty) return null;
      return media[0]['source_url'] as String?;
    } catch (_) { return null; }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Últimas Noticias'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _fetch)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF8B4513)))
          : _error != null
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('📡', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: Colors.white54)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _fetch, child: const Text('Reintentar')),
      ]))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => _launch(_blogUrl),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C1A0E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B4513).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.article, color: Color(0xFF8B4513), size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('WP Tavern',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFFE8D5A3))),
                          Text('wptavern.com · Blog WordPress',
                              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.open_in_new, color: Colors.white24, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ..._posts.map((post) => _buildPost(post)),
          ],
        ),
      ),
    );
  }

  Widget _buildPost(Map post) {
    final title = _stripHtml(post['title']?['rendered']);
    final excerpt = _stripHtml(post['excerpt']?['rendered']);
    final link = post['link'] as String? ?? '';
    final date = post['date'] as String? ?? '';
    final imgUrl = _getFeaturedImage(post);
    final shortDate = date.isNotEmpty ? date.substring(0, 10) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1A0E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imgUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: imgUrl, height: 160, width: double.infinity, fit: BoxFit.cover,
                errorWidget: (ctx, _, __) => Container(
                  height: 80, color: const Color(0xFF3D2512),
                  child: const Center(child: Icon(Icons.image_not_supported, color: Colors.white24)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (shortDate.isNotEmpty)
                  Text(shortDate, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 6),
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, height: 1.4, color: Color(0xFFE8D5A3))),
                const SizedBox(height: 8),
                Text(
                  excerpt.length > 140 ? '${excerpt.substring(0, 140)}...' : excerpt,
                  style: const TextStyle(color: Color(0xFF9E8B6A), fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _launch(link),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B4513).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF8B4513).withOpacity(0.4)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.open_in_new, size: 14, color: Color(0xFFD4896A)),
                        SizedBox(width: 6),
                        Text('Visitar noticia',
                            style: TextStyle(color: Color(0xFFD4896A), fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}