import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NoonShieldApp());
}

class NoonShieldColors {
  static const Color white = Color(0xFFFFFFFF);
  static const Color iceBg = Color(0xFFF1F5FF);
  static const Color black = Color(0xFF09090B);
  static const Color muted = Color(0xFF475569);
  static const Color border = Color(0xFFFFFFFF);
  static const Color blue = Color(0xFF2563EB);
  static const Color blueDeep = Color(0xFF1D4ED8);
  static const Color blueSky = Color(0xFF60A5FA);
  static const Color blueSoft = Color(0xFFEFF6FF);
  static const Color blueBorder = Color(0xFF93C5FD);
}

class NoonShieldApp extends StatelessWidget {
  const NoonShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NoonShield',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: NoonShieldColors.iceBg,
        colorScheme: const ColorScheme.light(
          primary: NoonShieldColors.blue,
          onPrimary: NoonShieldColors.white,
          surface: NoonShieldColors.white,
          onSurface: NoonShieldColors.black,
        ),
      ),
      home: const NoonShieldSplashScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. iOS Frosted Glass Container (Specular Top Highlight + Heavy Blur)
// ---------------------------------------------------------------------------

class _IosGlassSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color baseTint;
  final Color borderColor;
  final double blurSigma;

  const _IosGlassSurface({
    required this.child,
    this.borderRadius = 26,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.baseTint = const Color(0x8CFFFFFF), // 55% white so blur shows through
    this.borderColor = const Color(0xCCFFFFFF),
    this.blurSigma = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: NoonShieldColors.blue.withOpacity(0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: NoonShieldColors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  baseTint.withOpacity((baseTint.opacity + 0.16).clamp(0.0, 1.0)),
                  baseTint,
                ],
              ),
              border: Border.all(color: borderColor, width: 1.4),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Ambient Mesh Background (Gives BackdropFilter Vivid Shapes to Blur)
// ---------------------------------------------------------------------------

class _AmbientGlassBackdrop extends StatelessWidget {
  const _AmbientGlassBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE0ECFF),
            Color(0xFFF8FAFC),
            Color(0xFFDBEAFE),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -40,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    NoonShieldColors.blue.withOpacity(0.32),
                    NoonShieldColors.blueSky.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 230,
            left: -70,
            child: Container(
              width: 290,
              height: 290,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    NoonShieldColors.blueSky.withOpacity(0.36),
                    NoonShieldColors.blueSoft.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            right: -60,
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    NoonShieldColors.blueDeep.withOpacity(0.24),
                    NoonShieldColors.white.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Splash Screen with Frosted Shield & 12:00 Clock Logo
// ---------------------------------------------------------------------------

class NoonShieldSplashScreen extends StatefulWidget {
  const NoonShieldSplashScreen({super.key});

  @override
  State<NoonShieldSplashScreen> createState() => _NoonShieldSplashScreenState();
}

class _NoonShieldSplashScreenState extends State<NoonShieldSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _orbitController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _textOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.32, 0.82, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.32, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
    _goToHome();
  }

  Future<void> _goToHome() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 750),
        pageBuilder: (_, __, ___) => const NoonShieldHome(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _AmbientGlassBackdrop(),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 176,
                    height: 176,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            final scale =
                                0.88 + (_pulseController.value * 0.22);
                            return Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 138,
                                height: 138,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      NoonShieldColors.blue.withOpacity(0.14),
                                ),
                              ),
                            );
                          },
                        ),
                        AnimatedBuilder(
                          animation: _orbitController,
                          builder: (context, _) {
                            return Transform.rotate(
                              angle: _orbitController.value * 2 * math.pi,
                              child: CustomPaint(
                                size: const Size(146, 146),
                                painter: _SplashOrbitPainter(),
                              ),
                            );
                          },
                        ),
                        FadeTransition(
                          opacity: _logoOpacity,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: _IosGlassSurface(
                              borderRadius: 32,
                              padding: const EdgeInsets.all(14),
                              baseTint: NoonShieldColors.white.withOpacity(0.76),
                              borderColor: NoonShieldColors.white,
                              child: SizedBox(
                                width: 78,
                                height: 78,
                                child: Image.asset(
                                  'assets/icon/noonshield_icon.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) =>
                                      const _NoonShieldVectorLogo(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  FadeTransition(
                    opacity: _textOpacity,
                    child: SlideTransition(
                      position: _textSlide,
                      child: const Column(
                        children: [
                          Text(
                            'NoonShield',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                              color: NoonShieldColors.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '12:00 PM Focus  •  Safe Web  •  Work Open',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                              color: NoonShieldColors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [
          NoonShieldColors.blue,
          NoonShieldColors.blueSky,
          Colors.transparent,
        ],
      ).createShader(rect);

    canvas.drawArc(rect.deflate(4), 0, math.pi * 1.45, false, paint);
  }

  @override
  bool shouldRepaint(covariant _SplashOrbitPainter oldDelegate) => false;
}

class _NoonShieldVectorLogo extends StatelessWidget {
  const _NoonShieldVectorLogo();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.shield_rounded,
          size: 74,
          color: NoonShieldColors.blue.withOpacity(0.22),
        ),
        const Icon(
          Icons.shield_outlined,
          size: 74,
          color: NoonShieldColors.blue,
        ),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: NoonShieldColors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.access_time_filled_rounded,
            size: 32,
            color: NoonShieldColors.blue,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Home Screen with True iOS Frosted Glass Cards
// ---------------------------------------------------------------------------

class DetectedAppItem {
  final String name;
  final String packageName;
  final String category;
  String policy; // 'BLOCKED_12PM', 'INBUILT_1HR', 'ALWAYS_OPEN'
  final int usedMinutesToday;

  DetectedAppItem({
    required this.name,
    required this.packageName,
    required this.category,
    required this.policy,
    required this.usedMinutesToday,
  });
}

class NoonShieldHome extends StatefulWidget {
  const NoonShieldHome({super.key});

  @override
  State<NoonShieldHome> createState() => _NoonShieldHomeState();
}

class _NoonShieldHomeState extends State<NoonShieldHome> {
  static const MethodChannel _channel = MethodChannel('com.noonshield/control');

  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  bool _scheduleEnabled = true;
  bool _autoSiteBlockEnabled = true;
  bool _hasUsagePermission = false;
  bool _scanning = false;
  final int _startHour = 12;
  final int _endHour = 21;

  List<DetectedAppItem> _detectedApps = [];

  static const _autoBlockedSiteGroups = [
    ('Porn & Adult Sites', 'Explicit domains, adult keywords & .xxx/.porn/.adult'),
    ('Untrusted & Unverified Sites', 'High-risk TLDs (.xyz, .top, .click, .zip) & unsafe logins'),
    ('Gaming Sites', 'Browser game portals, cheat/skin hubs & online games'),
    ('Gambling, Piracy & Phishing', 'Casinos, betting, torrents & credential scams'),
  ];

  @override
  void initState() {
    super.initState();
    _autoDetectAndSync();
    _clockTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  bool get _isNoonLockActive {
    if (!_scheduleEnabled) return false;
    return _now.hour >= _startHour && _now.hour < _endHour;
  }

  Future<void> _autoDetectAndSync() async {
    setState(() => _scanning = true);
    try {
      final usagePerm =
          await _channel.invokeMethod<bool>('hasUsageStatsPermission');
      _hasUsagePermission = usagePerm ?? false;

      final rawList =
          await _channel.invokeMethod<List<dynamic>>('scanInstalledApps');
      if (rawList != null) {
        _detectedApps = rawList.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return DetectedAppItem(
            name: (map['name'] ?? '').toString(),
            packageName: (map['packageName'] ?? '').toString(),
            category: (map['category'] ?? 'General').toString(),
            policy: (map['policy'] ?? 'ALWAYS_OPEN').toString(),
            usedMinutesToday: (map['usedMinutesToday'] as int?) ?? 0,
          );
        }).toList();
      }
    } on PlatformException catch (e) {
      debugPrint('Scan skipped on non-Android host: ${e.message}');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
    await _syncToNative();
  }

  Future<void> _syncToNative() async {
    final blockedPkgs = _detectedApps
        .where((a) => a.policy == 'BLOCKED_12PM')
        .map((a) => a.packageName)
        .toList();
    final inbuilt1HrPkgs = _detectedApps
        .where((a) => a.policy == 'INBUILT_1HR')
        .map((a) => a.packageName)
        .toList();
    final alwaysOpenPkgs = _detectedApps
        .where((a) => a.policy == 'ALWAYS_OPEN')
        .map((a) => a.packageName)
        .toList();

    try {
      await _channel.invokeMethod('saveRules', {
        'scheduleEnabled': _scheduleEnabled,
        'autoSiteBlockEnabled': _autoSiteBlockEnabled,
        'startHour': _startHour,
        'endHour': _endHour,
        'blockedPackages': blockedPkgs,
        'inbuilt1HrPackages': inbuilt1HrPkgs,
        'alwaysOpenPackages': alwaysOpenPkgs,
      });
    } on PlatformException catch (e) {
      debugPrint('Sync skipped: ${e.message}');
    }
  }

  String _formatClock(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final blocked12PmApps =
        _detectedApps.where((a) => a.policy == 'BLOCKED_12PM').toList();
    final inbuilt1HrApps =
        _detectedApps.where((a) => a.policy == 'INBUILT_1HR').toList();
    final alwaysOpenApps =
        _detectedApps.where((a) => a.policy == 'ALWAYS_OPEN').toList();

    return Scaffold(
      body: Stack(
        children: [
          const _AmbientGlassBackdrop(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 44),
              children: [
                // Frosted Top Pill with Mini Logo
                _IosGlassSurface(
                  borderRadius: 999,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  baseTint: NoonShieldColors.white.withOpacity(0.58),
                  borderColor: NoonShieldColors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.shield_rounded,
                            color: NoonShieldColors.blue,
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'NoonShield',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: NoonShieldColors.black,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _isNoonLockActive
                                  ? NoonShieldColors.blue
                                  : NoonShieldColors.white.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _isNoonLockActive
                                  ? 'ACTIVE • ${_formatClock(_now)}'
                                  : _formatClock(_now),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _isNoonLockActive
                                    ? NoonShieldColors.white
                                    : NoonShieldColors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: _autoDetectAndSync,
                            icon: _scanning
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: NoonShieldColors.blue,
                                    ),
                                  )
                                : const Icon(
                                    Icons.refresh_rounded,
                                    color: NoonShieldColors.black,
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Frosted Blue-Tinted 12:00 PM Schedule Card
                _IosGlassSurface(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(22),
                  baseTint: const Color(0x88DBEAFE),
                  borderColor: NoonShieldColors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '12:00 PM AUTO-LOCK SCHEDULE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: NoonShieldColors.blue,
                            ),
                          ),
                          Switch(
                            value: _scheduleEnabled,
                            activeColor: NoonShieldColors.blue,
                            onChanged: (v) {
                              setState(() => _scheduleEnabled = v);
                              _syncToNative();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '12:00 PM – 9:00 PM',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: NoonShieldColors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Closes Social, Video & Games at 12 PM • Caps Inbuilt Apps at 1 hr/day • Keeps Music, Calling, Texting & Work open.',
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: NoonShieldColors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () async {
                              try {
                                await _channel
                                    .invokeMethod('openAccessibilitySettings');
                              } catch (_) {}
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: NoonShieldColors.blue,
                              foregroundColor: NoonShieldColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.security_rounded, size: 17),
                            label: const Text('Accessibility Access'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                await _channel
                                    .invokeMethod('openUsageStatsSettings');
                              } catch (_) {}
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: NoonShieldColors.blue,
                              backgroundColor:
                                  NoonShieldColors.white.withOpacity(0.55),
                              side: const BorderSide(
                                color: NoonShieldColors.blue,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.timer_outlined, size: 17),
                            label: Text(
                              _hasUsagePermission
                                  ? '1-Hr Timer Active'
                                  : 'Grant 1-Hr Usage Access',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Frosted Glass Site Blocker Card (No VPN)
                _IosGlassSurface(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(22),
                  baseTint: NoonShieldColors.white.withOpacity(0.56),
                  borderColor: NoonShieldColors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Auto-Blocked Sites (No VPN)',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: NoonShieldColors.black,
                              ),
                            ),
                          ),
                          Switch(
                            value: _autoSiteBlockEnabled,
                            activeColor: NoonShieldColors.blue,
                            onChanged: (v) {
                              setState(() => _autoSiteBlockEnabled = v);
                              _syncToNative();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ..._autoBlockedSiteGroups.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.block_rounded,
                                size: 18,
                                color: NoonShieldColors.blue,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$1,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: NoonShieldColors.black,
                                      ),
                                    ),
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: NoonShieldColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Group 1: Blocked at 12 PM
                Text(
                  'Closed at 12 PM — Social, Video & Games (${blocked12PmApps.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: NoonShieldColors.black,
                  ),
                ),
                const SizedBox(height: 10),
                ...blocked12PmApps.map(
                  (app) => _IosGlassSurface(
                    borderRadius: 20,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    baseTint: NoonShieldColors.white.withOpacity(0.55),
                    borderColor: NoonShieldColors.white,
                    child: SwitchListTile(
                      value: app.policy == 'BLOCKED_12PM',
                      activeColor: NoonShieldColors.blue,
                      title: Text(
                        app.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: NoonShieldColors.black,
                        ),
                      ),
                      subtitle: Text(
                        '${app.category} • Closes 12 PM',
                        style: const TextStyle(
                          fontSize: 12,
                          color: NoonShieldColors.muted,
                        ),
                      ),
                      onChanged: (v) {
                        setState(() {
                          app.policy = v ? 'BLOCKED_12PM' : 'ALWAYS_OPEN';
                        });
                        _syncToNative();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Group 2: Inbuilt Apps (Max 1 Hr/Day)
                Text(
                  'Inbuilt Apps — Max 1 Hr/Day (${inbuilt1HrApps.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: NoonShieldColors.black,
                  ),
                ),
                const SizedBox(height: 10),
                ...inbuilt1HrApps.map(
                  (app) => _IosGlassSurface(
                    borderRadius: 20,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    baseTint: NoonShieldColors.white.withOpacity(0.55),
                    borderColor: NoonShieldColors.white,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: NoonShieldColors.black,
                                ),
                              ),
                              Text(
                                'Used today: ${app.usedMinutesToday} / 60 min',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: NoonShieldColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: NoonShieldColors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            app.usedMinutesToday >= 60
                                ? '1h Limit Reached'
                                : '${60 - app.usedMinutesToday}m left',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: NoonShieldColors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Group 3: Always Open
                Text(
                  'Always Open — Music, Calling, Texting & Work (${alwaysOpenApps.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: NoonShieldColors.black,
                  ),
                ),
                const SizedBox(height: 10),
                ...alwaysOpenApps.map(
                  (app) => _IosGlassSurface(
                    borderRadius: 20,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    baseTint: const Color(0x78DBEAFE),
                    borderColor: NoonShieldColors.white,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: NoonShieldColors.black,
                                ),
                              ),
                              Text(
                                app.category,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: NoonShieldColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Always Open',
                          style: TextStyle(
                            color: NoonShieldColors.blue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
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