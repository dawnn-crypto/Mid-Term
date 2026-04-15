import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dashboard.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String baseUrl;
  const OtpScreen({super.key, required this.email, required this.baseUrl});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with TickerProviderStateMixin {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool   _isLoading   = false;
  String _message     = '';
  bool   _isError     = false;
  int    _secondsLeft = 300;

  late AnimationController _entryCtrl;
  late AnimationController _leafCtrl;
  late AnimationController _tickCtrl;
  late AnimationController _growCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;
  late Animation<double>   _leafAnim;
  late Animation<double>   _growAnim;

  // ── Terra Verde Palette ───────────────────────────────────
  static const _bg       = Color(0xFFF2F5EF);
  static const _bgDeep   = Color(0xFFE2EAE0);
  static const _sage     = Color(0xFF5C7A58);
  static const _sageD    = Color(0xFF3A5436);
  static const _sageL    = Color(0xFF8FAF8A);
  static const _sagePale = Color(0xFFD0E2CD);
  static const _cream    = Color(0xFFFAF8F3);
  static const _clay     = Color(0xFF8B6E52);
  static const _clayL    = Color(0xFFF5EDE4);
  static const _ink      = Color(0xFF1A2E1A);
  static const _muted    = Color(0xFF7A9178);
  static const _border   = Color(0xFFC5D9C2);
  static const _fill     = Color(0xFFF7FAF6);

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _leafCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 5))
      ..repeat(reverse: true);
    _tickCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          _tickCtrl.reset();
          if (_secondsLeft > 0) {
            setState(() => _secondsLeft--);
            _tickCtrl.forward();
          }
        }
      });
    _growCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);

    _fadeAnim  = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _leafAnim  = Tween<double>(begin: -0.08, end: 0.08)
        .animate(CurvedAnimation(parent: _leafCtrl, curve: Curves.easeInOut));
    _growAnim  = Tween<double>(begin: 0.96, end: 1.04)
        .animate(CurvedAnimation(parent: _growCtrl, curve: Curves.easeInOut));

    _entryCtrl.forward();
    _tickCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusNodes.first.requestFocus());
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _leafCtrl.dispose();
    _tickCtrl.dispose();
    _growCtrl.dispose();
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  String get _otpCode => _controllers.map((c) => c.text).join();
  int    get _filled  => _controllers.where((c) => c.text.isNotEmpty).length;

  String get _timerLabel {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _timerProgress => _secondsLeft / 300;

  Future<void> _verify() async {
    final otp = _otpCode;
    if (otp.length != 6) {
      setState(() { _message = 'Please enter all 6 digits.'; _isError = true; });
      return;
    }
    setState(() { _isLoading = true; _message = ''; _isError = false; });
    try {
      final res = await http.post(
        Uri.parse('${widget.baseUrl}/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': widget.email, 'otp_code': otp}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['status'] == 'success') {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => Dashboard(email: widget.email),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 700),
          ),
          (r) => false,
        );
      } else {
        setState(() { _message = data['detail'] ?? 'Invalid OTP. Please try again.'; _isError = true; });
        for (final c in _controllers) c.clear();
        _focusNodes.first.requestFocus();
      }
    } catch (_) {
      setState(() { _message = 'Cannot connect to server.'; _isError = true; });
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
                      child: SlideTransition(
                        position: _slideAnim,
                        child: Column(
                          children: [
                            _buildEnvelopeIcon(),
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

  // ── Envelope icon with leaf ring ──────────────────────────
  Widget _buildEnvelopeIcon() {
    return AnimatedBuilder(
      animation: _growAnim,
      builder: (_, child) =>
          Transform.scale(scale: _growAnim.value, child: child),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _leafAnim,
                builder: (_, __) => Transform.rotate(
                  angle: _leafAnim.value,
                  child: _buildLeafRing(88, 6),
                ),
              ),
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
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.mail_rounded, color: Colors.white, size: 30),
                    Positioned(
                      top: 12, right: 12,
                      child: Container(
                        width: 14, height: 14,
                        decoration: const BoxDecoration(color: _clay, shape: BoxShape.circle),
                        child: const Center(
                          child: Text('1', style: TextStyle(
                              fontSize: 8, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('V E R D E',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800,
                  color: _sageD, letterSpacing: 5)),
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
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Accent strip
            _headerStrip(),
            const SizedBox(height: 22),

            const Text('Check your inbox 🌱',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800,
                    color: _ink, letterSpacing: -0.5)),
            const SizedBox(height: 5),
            Text('A 6-digit code was sent to',
                style: TextStyle(fontSize: 13, color: _muted.withValues(alpha: 0.9))),
            const SizedBox(height: 8),

            // Email chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _sagePale.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco_rounded, size: 13, color: _sage),
                  const SizedBox(width: 6),
                  Text(widget.email,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700, color: _sageD)),
                ],
              ),
            ),
            const SizedBox(height: 26),

            // Progress stems (like growing plants)
            _buildStemProgress(),
            const SizedBox(height: 22),

            // 6 OTP boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, _buildOtpBox),
            ),
            const SizedBox(height: 12),

            // Circular timer
            Center(child: _buildTimerBadge()),
            const SizedBox(height: 26),

            // Verify button
            _sageButton(
                label: 'Verify Code  ✓',
                onTap: _isLoading ? null : _verify,
                isLoading: _isLoading),
            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.chevron_left_rounded, size: 16, color: _muted),
                    Text('Back to sign in',
                        style: TextStyle(fontSize: 12, color: _muted,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),

            if (_message.isNotEmpty) ...[
              const SizedBox(height: 14),
              _statusBanner(_message, _isError),
            ],
          ],
        ),
      ),
    );
  }

  // Stem/plant progress — grows as you type digits
  Widget _buildStemProgress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ...List.generate(6, (i) {
              final done = i < _filled;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 4,
                  decoration: BoxDecoration(
                    color: done ? _sage : _sagePale,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$_filled of 6 digits entered',
                style: TextStyle(fontSize: 11, color: _muted.withValues(alpha: 0.8))),
            Text(_filled == 6 ? '✓ ready' : '',
                style: const TextStyle(fontSize: 11, color: _sage, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }

  Widget _buildOtpBox(int i) {
    final filled = _controllers[i].text.isNotEmpty;
    return SizedBox(
      width: 44, height: 56,
      child: TextField(
        controller: _controllers[i],
        focusNode: _focusNodes[i],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w800,
          color: filled ? _sageD : _ink,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: filled ? _sagePale.withValues(alpha: 0.5) : _fill,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: filled ? _sage : _border, width: 1.5)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: filled ? _sage : _border, width: 1.5)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _sage, width: 2.5)),
        ),
        onChanged: (val) {
          if (val.isNotEmpty && i < 5) _focusNodes[i + 1].requestFocus();
          else if (val.isEmpty && i > 0) _focusNodes[i - 1].requestFocus();
          setState(() {});
        },
      ),
    );
  }

  Widget _buildTimerBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 36, height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: _timerProgress,
                strokeWidth: 3,
                backgroundColor: _sagePale,
                valueColor: AlwaysStoppedAnimation<Color>(
                    _secondsLeft < 60 ? _clay : _sage),
              ),
              Icon(Icons.eco, size: 14,
                  color: _secondsLeft < 60 ? _clay : _sage),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(_timerLabel,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800,
                color: _secondsLeft < 60 ? _clay : _ink)),
        const SizedBox(width: 5),
        Text('remaining',
            style: TextStyle(
                fontSize: 11, color: _muted.withValues(alpha: 0.7))),
      ],
    );
  }

  // ── Shared helpers ────────────────────────────────────────

  Widget _headerStrip() => Row(
    children: [
      _strip(28, _sage),
      const SizedBox(width: 8),
      _strip(12, _clay),
      const SizedBox(width: 8),
      _strip(6, _sagePale),
    ],
  );

  Widget _strip(double w, Color c) => Container(
    height: 3, width: w,
    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
  );

  Widget _sageButton({
    required String label,
    required VoidCallback? onTap,
    required bool isLoading,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 54, width: double.infinity,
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

  Widget _statusBanner(String msg, bool isError) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: isError ? _clayL : const Color(0xFFEFF7EE),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
          color: isError ? const Color(0xFFD4B8A5) : _border, width: 1.5),
    ),
    child: Row(
      children: [
        Icon(
          isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
          size: 16, color: isError ? _clay : _sage,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(msg,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500,
                color: isError ? _clay : _sageD))),
      ],
    ),
  );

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
  ];
}
