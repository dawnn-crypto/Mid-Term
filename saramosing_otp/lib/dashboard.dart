import 'dart:math' as math;
import 'package:flutter/material.dart';

class Dashboard extends StatefulWidget {
  final String email;
  const Dashboard({super.key, required this.email});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with TickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late AnimationController _bloomCtrl;
  late AnimationController _leafCtrl;
  late AnimationController _floatCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<double>   _scaleAnim;
  late Animation<double>   _bloomAnim;
  late Animation<double>   _leafAnim;
  late Animation<double>   _floatAnim;

  // ── Terra Verde Palette ───────────────────────────────────
  static const _bg       = Color(0xFFF2F5EF);
  static const _bgDeep   = Color(0xFFE2EAE0);
  static const _sage     = Color(0xFF5C7A58);
  static const _sageD    = Color(0xFF3A5436);
  static const _sageL    = Color(0xFF8FAF8A);
  static const _sagePale = Color(0xFFD0E2CD);
  static const _sageLt   = Color(0xFFEBF3E9);
  static const _cream    = Color(0xFFFAF8F3);
  static const _clay     = Color(0xFF8B6E52);
  static const _clayL    = Color(0xFFF5EDE4);
  static const _gold     = Color(0xFFB89A6A);
  static const _goldL    = Color(0xFFF8F2E6);
  static const _teal     = Color(0xFF4A7C74);
  static const _tealL    = Color(0xFFE5F0EF);
  static const _ink      = Color(0xFF1A2E1A);
  static const _muted    = Color(0xFF7A9178);
  static const _border   = Color(0xFFC5D9C2);

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _bloomCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
    _leafCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 5))
      ..repeat(reverse: true);
    _floatCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);

    _fadeAnim  = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.90, end: 1.0).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _bloomAnim = CurvedAnimation(parent: _bloomCtrl, curve: Curves.elasticOut);
    _leafAnim  = Tween<double>(begin: -0.08, end: 0.08).animate(
        CurvedAnimation(parent: _leafCtrl, curve: Curves.easeInOut));
    _floatAnim = Tween<double>(begin: -8.0, end: 8.0).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _entryCtrl.forward();
    Future.delayed(const Duration(milliseconds: 300),
        () { if (mounted) _bloomCtrl.forward(); });
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _bloomCtrl.dispose();
    _leafCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  String get _displayName {
    final local = widget.email.split('@').first;
    return local[0].toUpperCase() + local.substring(1);
  }

  String get _initials {
    final parts = widget.email.split('@').first.split('.');
    return parts.length >= 2
        ? (parts[0][0] + parts[1][0]).toUpperCase()
        : widget.email[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          ..._blobs(size),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: ScaleTransition(
                        scale: _scaleAnim,
                        child: Column(
                          children: [
                            _buildFloatingBadge(),
                            const SizedBox(height: 24),
                            _buildWelcomeCard(),
                            const SizedBox(height: 16),
                            _buildStatsRow(),
                            const SizedBox(height: 16),
                            _buildQuickMenu(),
                            const SizedBox(height: 16),
                            _buildSignOut(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Floating leaf icon badge ──────────────────────────────
  Widget _buildFloatingBadge() {
    return AnimatedBuilder(
      animation: _bloomAnim,
      builder: (_, child) => Transform.scale(scale: _bloomAnim.value, child: child),
      child: AnimatedBuilder(
        animation: _floatAnim,
        builder: (_, child) =>
            Transform.translate(offset: Offset(0, _floatAnim.value), child: child),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer aura
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _sagePale.withValues(alpha: 0.5),
                  ),
                ),
                // Rotating leaf ring
                AnimatedBuilder(
                  animation: _leafAnim,
                  builder: (_, __) => Transform.rotate(
                    angle: _leafAnim.value * 2,
                    child: _buildLeafRing(84, 8),
                  ),
                ),
                // Core
                Container(
                  width: 64, height: 64,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_sage, _sageD],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.eco_rounded, color: Colors.white, size: 30),
                ),
                // Clay dot accent
                Positioned(
                  top: 14, right: 14,
                  child: Container(
                    width: 18, height: 18,
                    decoration: const BoxDecoration(color: _clay, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, size: 11, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text('V E R D E',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800,
                    color: _sageD, letterSpacing: 5)),
            const SizedBox(height: 3),
            const Text('grow with nature',
                style: TextStyle(
                    fontSize: 11, color: _muted,
                    letterSpacing: 1.5, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  // ── Welcome card ─────────────────────────────────────────
  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _border.withValues(alpha: 0.7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _sageD.withValues(alpha: 0.08),
            blurRadius: 48,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            // Avatar with ring
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 92, height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: [_sage, _sageL, _sagePale, _clay, _sage],
                    ),
                  ),
                ),
                Container(
                  width: 84, height: 84,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: _cream),
                ),
                Container(
                  width: 72, height: 72,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_sage, _sageD],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(_initials,
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Verified badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _sageLt,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border, width: 1.5),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, size: 13, color: _sage),
                  SizedBox(width: 6),
                  Text('Verified Account',
                      style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700,
                          color: _sageD, letterSpacing: 0.3)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('You\'re in 🌿',
                style: TextStyle(
                    fontSize: 13, color: _muted.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic)),
            const SizedBox(height: 4),
            Text(_displayName,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w800,
                    color: _ink, letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text(widget.email,
                style: const TextStyle(fontSize: 12, color: _muted)),
          ],
        ),
      ),
    );
  }

  // ── Stats row ─────────────────────────────────────────────
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _statCard(
            icon: Icons.shield_rounded,
            label: 'Security',
            value: 'High',
            accent: _sage,
            bg: _sageLt)),
        const SizedBox(width: 12),
        Expanded(child: _statCard(
            icon: Icons.bolt_rounded,
            label: 'Session',
            value: 'Active',
            accent: _gold,
            bg: _goldL)),
        const SizedBox(width: 12),
        Expanded(child: _statCard(
            icon: Icons.mail_rounded,
            label: 'Auth',
            value: 'OTP',
            accent: _teal,
            bg: _tealL)),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    required Color bg,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _border.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _sageD.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: accent, size: 18),
            ),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(fontSize: 10, color: _muted)),
          ],
        ),
      );

  // ── Quick menu card ───────────────────────────────────────
  Widget _buildQuickMenu() {
    return Container(
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border.withValues(alpha: 0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _sageD.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            _menuRow(Icons.person_outline_rounded, 'My Profile', _sage),
            _menuDivider(),
            _menuRow(Icons.notifications_none_rounded, 'Notifications', _clay),
            _menuDivider(),
            _menuRow(Icons.bar_chart_rounded, 'Activity', _teal),
            _menuDivider(),
            _menuRow(Icons.settings_outlined, 'Settings', _gold),
            _menuDivider(),
            _menuRow(Icons.help_outline_rounded, 'Help & Support', _sageL),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(IconData icon, String label, Color accent) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: Row(
      children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accent, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: _ink)),
        ),
        Icon(Icons.chevron_right_rounded, size: 18,
            color: _muted.withValues(alpha: 0.4)),
      ],
    ),
  );

  Widget _menuDivider() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Divider(height: 1, color: _border.withValues(alpha: 0.4)),
  );

  // ── Sign out button ───────────────────────────────────────
  Widget _buildSignOut() {
    return GestureDetector(
      onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false),
      child: Container(
        height: 52, width: double.infinity,
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _sageD.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, size: 17, color: _muted),
            SizedBox(width: 8),
            Text('Sign Out',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: _muted)),
          ],
        ),
      ),
    );
  }

  // ── Shared decoration helpers ─────────────────────────────

  Widget _buildLeafRing(double size, int count) {
    return SizedBox(
      width: size, height: size,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(count, (i) {
          final angle  = (i / count) * 2 * math.pi;
          final radius = size / 2 - 8;
          return Positioned(
            left: size / 2 + radius * math.cos(angle) - 7,
            top:  size / 2 + radius * math.sin(angle) - 7,
            child: Transform.rotate(
              angle: angle + math.pi / 2,
              child: Container(
                width: 14, height: 8,
                decoration: BoxDecoration(
                  color: i.isEven
                      ? _sageL.withValues(alpha: 0.6)
                      : _sagePale.withValues(alpha: 0.75),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(2),
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(2),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  List<Widget> _blobs(Size size) => [
    Positioned(
      top: -90, right: -70,
      child: Container(
          width: 260, height: 260,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _sagePale.withValues(alpha: 0.6))),
    ),
    Positioned(
      bottom: -70, left: -70,
      child: Container(
          width: 210, height: 210,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _bgDeep.withValues(alpha: 0.8))),
    ),
    Positioned(
      top: size.height * 0.45, left: -40,
      child: Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _border.withValues(alpha: 0.4))),
    ),
    // Mini leaf accents
    Positioned(top: 80, left: 20, child: _miniLeaf(_sage.withValues(alpha: 0.15))),
    Positioned(top: 220, right: 16, child: _miniLeaf(_clay.withValues(alpha: 0.12))),
    Positioned(bottom: 120, left: 14, child: _miniLeaf(_sageL.withValues(alpha: 0.18))),
  ];

  Widget _miniLeaf(Color color) => Transform.rotate(
    angle: math.pi / 5,
    child: Container(
      width: 28, height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(3),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(3),
        ),
      ),
    ),
  );
}
