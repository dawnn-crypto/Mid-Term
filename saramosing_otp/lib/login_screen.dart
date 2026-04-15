import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool   _isLoading       = false;
  bool   _obscurePassword = true;
  String _message         = '';
  bool   _isError         = false;

  late AnimationController _entryCtrl;
  late AnimationController _leafCtrl;
  late AnimationController _rippleCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;
  late Animation<double>   _leafAnim;
  late Animation<double>   _rippleAnim;

  static const _baseUrl = 'http://127.0.0.1:8000';

  // ── Terra Verde Palette ───────────────────────────────────
  static const _bg        = Color(0xFFF2F5EF);  // pale sage linen
  static const _bgDeep    = Color(0xFFE2EAE0);  // deeper linen
  static const _sage      = Color(0xFF5C7A58);  // medium sage
  static const _sageD     = Color(0xFF3A5436);  // deep forest
  static const _sageL     = Color(0xFF8FAF8A);  // light sage
  static const _sagePale  = Color(0xFFD0E2CD);  // very pale sage
  static const _cream     = Color(0xFFFAF8F3);  // warm cream
  static const _clay      = Color(0xFF8B6E52);  // earth clay accent
  static const _clayL     = Color(0xFFF5EDE4);  // pale clay
  static const _ink       = Color(0xFF1A2E1A);  // forest ink
  static const _muted     = Color(0xFF7A9178);  // muted sage
  static const _border    = Color(0xFFC5D9C2);  // sage border
  static const _fill      = Color(0xFFF7FAF6);  // near-white sage tint

  @override
  void initState() {
    super.initState();
    _entryCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _leafCtrl   = AnimationController(vsync: this, duration: const Duration(seconds: 5))
      ..repeat(reverse: true);
    _rippleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();

    _fadeAnim  = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _leafAnim  = Tween<double>(begin: -0.08, end: 0.08)
        .animate(CurvedAnimation(parent: _leafCtrl, curve: Curves.easeInOut));
    _rippleAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut));

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _leafCtrl.dispose();
    _rippleCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      setState(() { _message = 'Please fill in both fields to continue.'; _isError = true; });
      return;
    }
    setState(() { _isLoading = true; _message = ''; _isError = false; });
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        if (!mounted) return;
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) => OtpScreen(email: email, baseUrl: _baseUrl),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ));
        setState(() { _message = data['message'] ?? ''; _isError = false; });
      } else {
        setState(() { _message = data['detail'] ?? 'Login failed.'; _isError = true; });
      }
    } catch (_) {
      setState(() { _message = 'Cannot connect to server. Is FastAPI running?'; _isError = true; });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // ── Organic background shapes ──
          ..._buildLeafBlobs(size),
          // ── Ripple rings ──
          ..._buildRipples(size),
          // ── Main content ──
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: Column(
                          children: [
                            _buildBrandMark(),
                            const SizedBox(height: 28),
                            _buildCard(),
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

  // ── Brand mark ────────────────────────────────────────────
  Widget _buildBrandMark() {
    return AnimatedBuilder(
      animation: _leafAnim,
      builder: (_, child) => Transform.rotate(angle: _leafAnim.value * 0.15, child: child),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer leaf ring
              AnimatedBuilder(
                animation: _leafAnim,
                builder: (_, __) => Transform.rotate(
                  angle: _leafAnim.value,
                  child: _buildLeafRing(88, 6),
                ),
              ),
              // Core icon
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_sage, _sageD],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _sage.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.eco_rounded, color: Colors.white, size: 32),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'V E R D E',
            style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800,
              color: _sageD, letterSpacing: 5,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'grow with nature',
            style: TextStyle(
              fontSize: 11, color: _muted,
              letterSpacing: 1.5, fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // ── Main card ─────────────────────────────────────────────
  Widget _buildCard() {
    return Container(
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
          BoxShadow(
            color: _sagePale.withValues(alpha: 0.6),
            blurRadius: 24,
            offset: const Offset(-8, -8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header accent
            _buildCardHeader(),
            const SizedBox(height: 26),

            // Welcome text
            const Text('Welcome back 🌿',
                style: TextStyle(
                    fontSize: 23, fontWeight: FontWeight.w800,
                    color: _ink, letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text('Sign in to your account to continue',
                style: TextStyle(fontSize: 13, color: _muted.withValues(alpha: 0.9))),
            const SizedBox(height: 30),

            // Email field
            _fieldLabel('Email Address'),
            const SizedBox(height: 8),
            _sageField(
              controller: _emailCtrl,
              hint: 'you@example.com',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 18),

            // Password field
            _fieldLabel('Password'),
            const SizedBox(height: 8),
            _sageField(
              controller: _passwordCtrl,
              hint: '••••••••',
              icon: Icons.key_rounded,
              obscure: _obscurePassword,
              suffix: GestureDetector(
                onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: _muted, size: 18,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // CTA button
            _sageButton(label: 'Send OTP  →', onTap: _isLoading ? null : _sendOtp, isLoading: _isLoading),
            const SizedBox(height: 22),

            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _leafDot(),
                const SizedBox(width: 8),
                Text('secured & encrypted',
                    style: TextStyle(
                        fontSize: 11, color: _muted.withValues(alpha: 0.65),
                        fontStyle: FontStyle.italic, letterSpacing: 0.5)),
                const SizedBox(width: 8),
                _leafDot(),
              ],
            ),

            if (_message.isNotEmpty) ...[
              const SizedBox(height: 18),
              _statusBanner(_message, _isError),
            ],
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────

  Widget _buildCardHeader() {
    return Row(
      children: [
        Container(
          height: 3, width: 28,
          decoration: BoxDecoration(
            color: _sage,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 3, width: 12,
          decoration: BoxDecoration(
            color: _clay,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 3, width: 6,
          decoration: BoxDecoration(
            color: _sagePale,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 0),
    child: Text(text,
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700,
            color: _ink, letterSpacing: 0.4)),
  );

  Widget _sageField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: _fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border, width: 1.5),
        ),
        child: TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: _ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _muted.withValues(alpha: 0.45), fontSize: 14),
            prefixIcon: Icon(icon, color: _sage.withValues(alpha: 0.7), size: 18),
            suffixIcon: suffix != null
                ? Padding(padding: const EdgeInsets.only(right: 14), child: suffix)
                : null,
            suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      );

  Widget _sageButton({
    required String label,
    required VoidCallback? onTap,
    required bool isLoading,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 54,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: onTap == null
                  ? [_sage.withValues(alpha: 0.5), _sageD.withValues(alpha: 0.5)]
                  : const [_sage, _sageD],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: onTap == null
                ? []
                : [BoxShadow(color: _sageD.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : Text(label,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700,
                        color: Colors.white, letterSpacing: 0.5)),
          ),
        ),
      );

  Widget _leafDot() => Container(
    width: 6, height: 6,
    decoration: BoxDecoration(color: _sage.withValues(alpha: 0.4), shape: BoxShape.circle),
  );

  Widget _statusBanner(String msg, bool isError) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: isError ? _clayL : const Color(0xFFEFF7EE),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: isError ? const Color(0xFFD4B8A5) : _border, width: 1.5),
    ),
    child: Row(
      children: [
        Icon(
          isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
          size: 16,
          color: isError ? _clay : _sage,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(msg,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500,
                  color: isError ? _clay : _sageD)),
        ),
      ],
    ),
  );

  // Leaf shape ring around icon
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
                      ? _sageL.withValues(alpha: 0.55)
                      : _sagePale.withValues(alpha: 0.7),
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

  // Floating organic leaf blobs in background
  List<Widget> _buildLeafBlobs(Size size) => [
    Positioned(
      top: -90, right: -70,
      child: AnimatedBuilder(
        animation: _leafAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(_leafAnim.value * 20, _leafAnim.value * 15),
          child: child,
        ),
        child: _organicBlob(260, _sagePale.withValues(alpha: 0.6)),
      ),
    ),
    Positioned(
      bottom: -70, left: -70,
      child: AnimatedBuilder(
        animation: _leafAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(-_leafAnim.value * 15, -_leafAnim.value * 12),
          child: child,
        ),
        child: _organicBlob(210, _bgDeep.withValues(alpha: 0.8)),
      ),
    ),
    Positioned(
      top: size.height * 0.38, left: -50,
      child: _organicBlob(130, _sagePale.withValues(alpha: 0.4)),
    ),
    Positioned(
      top: size.height * 0.7, right: -30,
      child: _organicBlob(100, _border.withValues(alpha: 0.5)),
    ),
    // Small decorative leaf shapes
    Positioned(
      top: 90, left: 28,
      child: _miniLeaf(_sage.withValues(alpha: 0.18)),
    ),
    Positioned(
      top: 200, right: 22,
      child: _miniLeaf(_clay.withValues(alpha: 0.13)),
    ),
    Positioned(
      bottom: 140, left: 18,
      child: _miniLeaf(_sageL.withValues(alpha: 0.2)),
    ),
  ];

  // Subtle ripple rings
  List<Widget> _buildRipples(Size size) => [
    Positioned(
      top: -60, right: -60,
      child: AnimatedBuilder(
        animation: _rippleAnim,
        builder: (_, __) {
          final scale = 0.6 + _rippleAnim.value * 0.6;
          return Opacity(
            opacity: (1 - _rippleAnim.value) * 0.18,
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 280, height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _sage, width: 1.5),
                ),
              ),
            ),
          );
        },
      ),
    ),
  ];

  Widget _organicBlob(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  Widget _miniLeaf(Color color) => Transform.rotate(
    angle: math.pi / 5,
    child: Container(
      width: 30, height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(4),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(4),
        ),
      ),
    ),
  );
}
