import 'package:flutter/material.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  final Function(int) onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _shimmerController;
  late AnimationController _particleController;
  late AnimationController _rotateController;
  late Animation<double> _floatAnim;
  late Animation<double> _shimmerAnim;

  final List<Map<String, dynamic>> tools = [
    {'icon': Icons.wc, 'label': 'Género', 'emoji': '⚧', 'color': Color(0xFFD4896A), 'desc': 'Predice el género', 'index': 1},
    {'icon': Icons.cake, 'label': 'Edad', 'emoji': '🎂', 'color': Color(0xFFB5835A), 'desc': 'Estima la edad', 'index': 2},
    {'icon': Icons.school, 'label': 'Universidades', 'emoji': '🎓', 'color': Color(0xFF8B6914), 'desc': 'Busca por país', 'index': 3},
    {'icon': Icons.wb_sunny, 'label': 'Clima RD', 'emoji': '🌤', 'color': Color(0xFFC8773D), 'desc': 'Santo Domingo', 'index': 4},
    {'icon': Icons.catching_pokemon, 'label': 'Pokédex', 'emoji': '⚡', 'color': Color(0xFFD4896A), 'desc': 'Busca Pokémon', 'index': 5},
    {'icon': Icons.newspaper, 'label': 'Noticias', 'emoji': '📰', 'color': Color(0xFF8B4513), 'desc': 'Blog WordPress', 'index': 6},
  ];

  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _shimmerController = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
    _rotateController = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();

    _floatAnim = Tween<double>(begin: -10, end: 10).animate(
        CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    _shimmerAnim = Tween<double>(begin: -1, end: 2).animate(
        CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut));

    for (int i = 0; i < 18; i++) {
      _particles.add(_Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 4 + 2,
        speed: _random.nextDouble() * 0.4 + 0.1,
        offset: _random.nextDouble(),
      ));
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _shimmerController.dispose();
    _particleController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F07),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHero()),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text('Herramientas',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFE8D5A3))),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _buildToolCard(tools[i], i),
                childCount: tools.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildFooter()),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return SizedBox(
      height: 340,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3D2512), Color(0xFF1A0F07)],
              ),
            ),
          ),
          Positioned(
            top: 20, right: -40,
            child: AnimatedBuilder(
              animation: _rotateController,
              builder: (ctx, child) => Transform.rotate(
                angle: _rotateController.value * 2 * pi,
                child: child,
              ),
              child: Container(
                width: 180, height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.12), width: 1),
                ),
                child: Center(
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.08), width: 1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _particleController,
            builder: (ctx, _) {
              return LayoutBuilder(builder: (ctx, constraints) {
                return Stack(
                  children: _particles.map((p) {
                    final progress = (_particleController.value + p.offset) % 1.0;
                    final y = (p.y - progress * p.speed) % 1.0;
                    return Positioned(
                      left: p.x * constraints.maxWidth,
                      top: y * constraints.maxHeight,
                      child: Opacity(
                        opacity: (sin(progress * pi)).clamp(0.0, 1.0) * 0.5,
                        child: Container(
                          width: p.size, height: p.size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFD4896A).withOpacity(0.6),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: Listenable.merge([_floatAnim, _rotateController]),
                  builder: (ctx, child) => Transform.translate(
                    offset: Offset(0, _floatAnim.value),
                    child: Transform.rotate(
                      angle: sin(_rotateController.value * 2 * pi) * 0.06,
                      child: child,
                    ),
                  ),
                  child: Container(
                    width: 82, height: 82,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD4896A), Color(0xFF8B4513)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFB5835A).withOpacity(0.5),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.handyman, size: 42, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedBuilder(
                  animation: _shimmerAnim,
                  builder: (ctx, child) => ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: const [Color(0xFFE8D5A3), Color(0xFFFFEDD0), Color(0xFFE8D5A3)],
                      stops: [
                        (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                        _shimmerAnim.value.clamp(0.0, 1.0),
                        (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                      ],
                    ).createShader(bounds),
                    child: child!,
                  ),
                  child: const Text('Mi Caja de\nHerramientas',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800,
                          color: Colors.white, height: 1.1, letterSpacing: -0.5)),
                ),
                const SizedBox(height: 8),
                const Text('Diomar Fleming · ITLA 2024-1872',
                    style: TextStyle(color: Color(0xFF9E8B6A), fontSize: 12)),
                const SizedBox(height: 14),
                AnimatedBuilder(
                  animation: _floatController,
                  builder: (ctx, child) => Transform.translate(
                    offset: Offset(0, _floatAnim.value * 0.3),
                    child: child,
                  ),
                  child: Wrap(
                    spacing: 6, runSpacing: 6,
                    children: [
                      _badge('🛠 8 herramientas'),
                      _badge('⚡ Flutter'),
                      _badge('🌐 APIs reales'),
                      _badge('✨ Diseño propio'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFB5835A).withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.3)),
      ),
      child: Text(text,
          style: const TextStyle(color: Color(0xFFD4896A), fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildToolCard(Map<String, dynamic> tool, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + index * 100),
      curve: Curves.easeOutBack,
      builder: (ctx, val, child) => Transform.scale(scale: val, child: child),
      child: _ToolCardAnimated(
        tool: tool,
        floatController: _floatController,
        index: index,
        onTap: () => widget.onNavigate(tool['index'] as int),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1A0E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB5835A).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFB5835A).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.touch_app, color: Color(0xFFB5835A), size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¿Cómo navegar?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFFE8D5A3))),
                SizedBox(height: 2),
                Text('Toca cualquier tarjeta o usa el menú inferior.',
                    style: TextStyle(color: Color(0xFF9E8B6A), fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolCardAnimated extends StatefulWidget {
  final Map<String, dynamic> tool;
  final AnimationController floatController;
  final int index;
  final VoidCallback onTap;

  const _ToolCardAnimated({
    required this.tool,
    required this.floatController,
    required this.index,
    required this.onTap,
  });

  @override
  State<_ToolCardAnimated> createState() => _ToolCardAnimatedState();
}

class _ToolCardAnimatedState extends State<_ToolCardAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1800 + widget.index * 200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.tool['color'] as Color;
    final phaseOffset = widget.index * 0.15;

    return AnimatedBuilder(
      animation: Listenable.merge([widget.floatController, _pulseController]),
      builder: (ctx, child) {
        final floatVal = sin((widget.floatController.value + phaseOffset) * 2 * pi) * 5;
        return Transform.translate(
          offset: Offset(0, floatVal),
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _pressed ? color.withOpacity(0.2) : const Color(0xFF2C1A0E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withOpacity(_pressed ? 0.7 : 0.3),
              width: _pressed ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(_pressed ? 0.3 : 0.08),
                blurRadius: _pressed ? 16 : 8,
                spreadRadius: _pressed ? 2 : 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (ctx, child) => Transform.scale(
                    scale: _pulseAnim.value,
                    child: child,
                  ),
                  child: Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.25)),
                    ),
                    child: Center(
                      child: Text(widget.tool['emoji'] as String,
                          style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.tool['label'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600,
                      color: Color(0xFFE8D5A3), height: 1.2),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.tool['desc'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: color.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double offset;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.offset,
  });
}