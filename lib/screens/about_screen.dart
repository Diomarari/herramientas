import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2C1A0E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB5835A), Color(0xFF8B4513)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.5), width: 3),
                    ),
                    // Para tu foto real descomenta esto:
                    // child: ClipOval(child: Image.asset('assets/images/foto.jpg', fit: BoxFit.cover)),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/foto.jpg',
                        fit: BoxFit.cover,
                        width: 100,
                        height: 100,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Diomar Fleming',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
                  const SizedBox(height: 4),
                  const Text('Desarrolladora de Software',
                      style: TextStyle(color: Color(0xFFD4896A), fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  const Text('ITLA · Matrícula 2024-1872',
                      style: TextStyle(color: Color(0xFF9E8B6A), fontSize: 12)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB5835A).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.3)),
                    ),
                    child: const Text('✨ Disponible para trabajo',
                        style: TextStyle(color: Color(0xFFD4896A), fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2C1A0E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.15)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sobre mí', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF9E8B6A))),
                  SizedBox(height: 8),
                  Text(
                    'Desarrolladora apasionada por la idea de crear e innovar. '
                        'Me encanta construir soluciones tecnológicas que marquen la diferencia. '
                        'Estudiante de ITLA comprometida con el aprendizaje continuo y la excelencia.',
                    style: TextStyle(fontSize: 14, color: Color(0xFFE8D5A3), height: 1.6),
                  ),
                ],
              ),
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
                  const Text('Contacto', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF9E8B6A))),
                  const SizedBox(height: 12),
                  _contactRow('📧', 'Gmail', 'diomararianny@gmail.com', 'mailto:diomararianny@gmail.com'),
                  _contactRow('📱', 'WhatsApp', '809-753-8841', 'https://wa.me/18097538841'),
                  _contactRow('🐙', 'GitHub', 'github.com/Diomarari', 'https://github.com/Diomarari'),
                  _contactRow('📸', 'Instagram', '@d.ariannyz', 'https://instagram.com/d.ariannyz'),
                ],
              ),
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
                  const Text('Tecnologías', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF9E8B6A))),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      'Flutter', 'Dart', 'JavaScript', 'Python',
                      'Firebase', 'Git', 'REST APIs', 'C#',
                      'SQL', 'HTML', 'CSS', '.NET',
                    ].map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3D2512),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.25)),
                      ),
                      child: Text(s, style: const TextStyle(fontSize: 12, color: Color(0xFFE8D5A3))),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Desarrollado con ❤️ usando Flutter\nITLA · ${DateTime.now().year}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9E8B6A), fontSize: 12, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contactRow(String emoji, String label, String value, String url) {
    return Builder(builder: (context) => InkWell(
      onTap: () => _launch(url),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF9E8B6A))),
                Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFFE8D5A3))),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
          ],
        ),
      ),
    ));
  }
}