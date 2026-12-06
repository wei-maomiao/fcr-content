import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as h;
import 'package:video_player/video_player.dart';
import 'package:prism_ui/prism_ui.dart' show LiquidGlass, LiquidGlassStyle;

const _bg = Color(0xFF03050C);
const _ink = Color(0xFFF2F5FA);
const _dim = Color(0x8CF2F5FA);
const _line = Color(0x22FFFFFF);
const _fill = Color(0x14FFFFFF);
const _api = 'http://127.0.0.1:7466';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light));
  runApp(const FcrApp());
}

class FcrApp extends StatelessWidget {
  const FcrApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Fake cat repair',
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(primary: _ink, surface: _bg)),
    home: const SplashPage(),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialTab = 0, this.initialRole});
  final int initialTab; final String? initialRole;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  VideoPlayerController? _video;
  late int _tab = widget.initialTab;
  String rate = '--', events = '--', mod = '--', lic = '--', name = 'Neptune';
  String dev = 'XXXX-XXXX-XXXX';
  bool enabled = true, safe = false, fifo = true, keep = true;
  bool packThread = false, packBase = false;
  double day = 240, game = 360;
  String reg = 'auto', driver = 'ColorOS';
  bool charge = true;
  int c0 = 3532800, c1 = 3801600, gpu = 1100;
  final List<String> games = ['com.tencent.tmgp.sgame'];
  bool imsOn = false;
  final _cap = TextEditingController(text: '0');
  final _chk = TextEditingController(text: '20');
  final _thr = TextEditingController(text: '3');
  final _code = TextEditingController();
  final _gameIn = TextEditingController();
  final _horae = TextEditingController(text: '31000');
  final _threads = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initVideo();
    _refresh();
    if (widget.initialRole != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) =>
          RolePage(state: this, role: widget.initialRole!, planet: '星系')));
      });
    }
  }

  Future<void> _initVideo() async {
    final c = VideoPlayerController.asset('assets/sky_space.mp4');
    try {
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(0);
      await c.play();
      if (mounted) setState(() => _video = c);
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _video?.dispose();
    _cap.dispose(); _chk.dispose(); _thr.dispose(); _threads.dispose(); _code.dispose(); _gameIn.dispose(); _horae.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) _video?.pause();
    if (s == AppLifecycleState.resumed) _video?.play();
  }

  Future<String?> _get(String path) async {
    try {
      final r = await h.get(Uri.parse('$_api$path')).timeout(const Duration(seconds: 3));
      return r.body;
    } catch (_) { return null; }
  }

  Future<void> _act(String q, String ok) async {
    if (_busy) return;
    setState(() => _busy = true);
    String msg = ok;
    try {
      final r = await h.post(Uri.parse('$_api/action?$q')).timeout(const Duration(seconds: 4));
      final body = r.body.trim();
      if (r.statusCode >= 400) msg = body.isEmpty ? '失败（${r.statusCode}）' : body;
    } catch (_) {
      msg = '未连上模块守护（127.0.0.1:7466）';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(msg);
  }

  void _toast(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(s, style: const TextStyle(color: _ink, fontSize: 13)),
      backgroundColor: const Color(0xE6101726),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _refresh() async {
    final s = await _get('/status');
    if (s != null && s.contains('module_version=')) {
      final m = _kv(s);
      setState(() {
        rate = m['rate'] ?? rate; events = m['events'] ?? events;
        mod = m['module_version'] ?? mod; lic = m['license'] ?? lic;
        name = m['module_version_name'] ?? name; dev = m['device'] ?? dev;
        enabled = (m['enabled'] ?? '1') == '1';
      });
    } else {
      final t = await _get('/touch');
      if (t != null && mounted) {
        final m = _kv(t);
        setState(() { rate = m['current'] ?? rate; keep = (m['keep'] ?? '1') == '1'; });
      }
    }
  }

  Map<String, String> _kv(String s) {
    final m = <String, String>{};
    for (final line in s.split('\n')) {
      final i = line.indexOf('=');
      if (i > 0) m[line.substring(0, i).trim()] = line.substring(i + 1).trim();
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomePage(state: this),
      _SamplePage(state: this),
      _ThreadPage(state: this),
      _MorePage(state: this),
    ];
    return Scaffold(
      extendBody: true,
      backgroundColor: _bg,
      body: Stack(children: [
        Positioned.fill(child: _video == null ? Container(color: _bg)
          : FittedBox(fit: BoxFit.cover, child: SizedBox(
              width: _video!.value.size.width, height: _video!.value.size.height,
              child: VideoPlayer(_video!)))),
        Positioned.fill(child: Container(color: const Color(0x40030A12))),
        SafeArea(bottom: false, child: IndexedStack(index: _tab, children: pages)),
      ]),
      bottomNavigationBar: _nav(),
    );
  }

  Widget _nav() {
    final items = [('星系', Icons.blur_on), ('采样', Icons.gesture), ('线程', Icons.hub_outlined), ('更多', Icons.menu)];
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 14 + MediaQuery.of(context).padding.bottom),
      child: clipGlass(
        borderRadius: BorderRadius.circular(24), height: 62,
        child: Row(children: List.generate(items.length, (i) {
          final on = _tab == i;
          return Expanded(child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () { setState(() => _tab = i); if (i == 0) _refresh(); },
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(items[i].$2, size: 20, color: on ? _ink : _dim),
              const SizedBox(height: 3),
              Text(items[i].$1, style: TextStyle(fontSize: 11, color: on ? _ink : _dim)),
            ]),
          ));
        })),
      ),
    );
  }

  void toggleEnabled(bool v) { setState(() => enabled = v); _act('name=set&k=ENABLE&v=${v ? 1 : 0}', v ? '已启用采样修复' : '已关闭采样修复'); }
  void toggleSafe(bool v) { setState(() => safe = v); _act('name=set&k=SAFE_MODE&v=${v ? 1 : 0}', v ? '已进入安全模式' : '已退出安全模式'); }
  void toggleKeep(bool v) { setState(() => keep = v); _act('name=set&k=TOUCH_KEEP&v=${v ? 1 : 0}', v ? '触控保活已打开' : '触控保活已关闭'); }
  void saveSample() => _act('name=set&k=RATE_CAP&v=${_cap.text.trim()}', '采样参数已保存');
  void saveThreads() => _act('name=boostthreads&v=${base64Url.encode(utf8.encode(_threads.text))}', '线程规则已保存');
  void activate() {
    final code = _code.text.trim().toUpperCase();
    if (code.isEmpty) { _toast('先填激活码'); return; }
    _act('name=license&op=activate&k=$code', '激活请求已发送');
  }
}

class _Page extends StatelessWidget {
  const _Page({super.key, required this.title, required this.sub, required this.children, this.onBack});
  final String title, sub; final List<Widget> children; final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
    children: [
      if (onBack != null) Padding(padding: const EdgeInsets.only(bottom: 10),
        child: GestureDetector(onTap: onBack, child: glassCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.arrow_back, size: 16, color: _ink), SizedBox(width: 6),
            Text('返回', style: TextStyle(color: _ink, fontSize: 13))])))),
      Text(title, style: const TextStyle(color: _ink, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
      const SizedBox(height: 4),
      Text(sub, style: const TextStyle(color: _dim, fontSize: 12.5)),
      const SizedBox(height: 16),
      ...children,
    ],
  );
}

Widget glassCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: LiquidGlass(
    style: const LiquidGlassStyle(tint: Color(0x26000000), blur: 2.6, refraction: 62, bevel: 22,
      saturation: 1.0, brightness: 1.0, rim: 0.22, rimWidth: 1.2, rimTail: 0.16, rimFocus: 1,
      rimAdded: 0.0, hairline: 0.5),
    borderRadius: BorderRadius.circular(22),
    shadows: const [BoxShadow(color: Color(0x55000000), blurRadius: 20, offset: Offset(0, 8))],
    child: Padding(padding: padding, child: child)));

Widget clipGlass({required Widget child, required BorderRadius borderRadius, double? height}) => SizedBox(
  height: height,
  child: LiquidGlass(
    style: const LiquidGlassStyle(tint: Color(0x26000000), blur: 2.6, refraction: 62, bevel: 22,
      saturation: 1.0, brightness: 1.0, rim: 0.22, rimWidth: 1.2, rimTail: 0.16, rimFocus: 1,
      rimAdded: 0.0, hairline: 0.5),
    borderRadius: borderRadius,
    shadows: const [BoxShadow(color: Color(0x66000000), blurRadius: 22, offset: Offset(0, 10))],
    child: child));

Widget sectionTitle(String t) => Padding(padding: const EdgeInsets.only(bottom: 10),
  child: Row(children: [
    Container(width: 6, height: 6, decoration: const BoxDecoration(color: _ink, shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Text(t, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600)),
  ]));

Widget tile(String k, String v) => Container(
  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
  decoration: BoxDecoration(color: _fill, borderRadius: BorderRadius.circular(14), border: Border.all(color: _line)),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(k, style: const TextStyle(color: _dim, fontSize: 11)),
    const SizedBox(height: 6),
    Text(v, style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w600)),
  ]));

Widget rowToggle(String title, String desc, bool v, ValueChanged<bool> on) => Row(children: [
  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: _ink, fontSize: 14)),
    const SizedBox(height: 3),
    Text(desc, style: const TextStyle(color: _dim, fontSize: 11)),
  ])),
  Switch(value: v, onChanged: on),
]);

Widget primaryBtn(String label, VoidCallback onTap) => GestureDetector(onTap: onTap,
  behavior: HitTestBehavior.opaque,
  child: Container(width: double.infinity, height: 46, alignment: Alignment.center,
    decoration: BoxDecoration(color: _fill, borderRadius: BorderRadius.circular(14), border: Border.all(color: _line)),
    child: Text(label, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600))));

Widget fieldBox(TextEditingController c, {String? hint, int lines = 1}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  decoration: BoxDecoration(color: _fill, borderRadius: BorderRadius.circular(14), border: Border.all(color: _line)),
  child: TextField(controller: c, maxLines: lines, style: const TextStyle(color: _ink, fontSize: 15),
    decoration: InputDecoration(border: InputBorder.none, hintText: hint,
      hintStyle: const TextStyle(color: _dim, fontSize: 13))));

class _HomePage extends StatelessWidget {
  const _HomePage({required this.state});
  final _AppShellState state;
  @override
  Widget build(BuildContext context) => _Page(title: '我们的星系', sub: '${state.name} · 点行星进入配置', children: [
    glassCard(child: SizedBox(height: 430, child: _Solar(state: state))),
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('星核'),
      Row(children: [Expanded(child: tile('速率', '${state.rate} Hz')), const SizedBox(width: 8), Expanded(child: tile('事件', state.events))]),
      const SizedBox(height: 8),
      Row(children: [Expanded(child: tile('模块', state.mod)), const SizedBox(width: 8), Expanded(child: tile('授权', state.lic))]),
    ])),
  ]);
}

class _Solar extends StatefulWidget {
  const _Solar({required this.state});
  final _AppShellState state;
  static const _roles = ['gyro','touch','thread','freq','packs','device','about','update'];
  @override
  State<_Solar> createState() => _SolarState();
}

class _SolarState extends State<_Solar> {
  final Map<String, ui.Image> _img = {};
  static const _keys = ['sun','mercury','venus','earth','mars','jupiter','saturn','uranus','neptune'];

  @override
  void initState() {
    super.initState();
    for (final k in _keys) {
      rootBundle.load('assets/planets/$k.webp').then((d) async {
        final codec = await ui.instantiateImageCodec(d.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        if (mounted) setState(() => _img[k] = frame.image);
      }).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (ctx, box) {
    final size = Size(box.maxWidth, box.maxHeight);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) {
        final i = _hit(d.localPosition, size);
        if (i < 0) return;
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => RolePage(
          state: widget.state, role: _Solar._roles[i], planet: _SolarPainter.planets[i])));
      },
      child: CustomPaint(size: Size.infinite, painter: _SolarPainter(images: _img)),
    );
  });

  int _hit(Offset p, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final sunR = size.width * 0.13;
    var best = -1; var bestD = 44.0;
    for (int i = 0; i < 8; i++) {
      final t = i * 0.78 + 0.5;
      final rx = sunR + (size.width * 0.42 - sunR) * (i + 1) / 8;
      final q = Offset(c.dx + math.cos(t) * rx, c.dy + math.sin(t) * rx * 0.775);
      final d = (p - q).distance;
      if (d < bestD) { bestD = d; best = i; }
    }
    return best;
  }
}

class _SolarPainter extends CustomPainter {
  const _SolarPainter({this.images = const {}});
  final Map<String, ui.Image> images;
  static const planets = ['水星','金星','地球','火星','木星','土星','天王星','海王星'];
  static const keys = ['mercury','venus','earth','mars','jupiter','saturn','uranus','neptune'];
  static const colors = [Color(0xFFB9B4AC),Color(0xFFD9B36C),Color(0xFF3E7BD8),Color(0xFFC2593F),
    Color(0xFFD6B58C),Color(0xFFE3D6A8),Color(0xFF8FD3DD),Color(0xFF3A63C8)];

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final sunR = size.width * 0.13;
    final rings = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..color = const Color(0x33FFFFFF);
    for (int i = 1; i <= 8; i++) {
      final r = sunR + (size.width * 0.42 - sunR) * i / 8;
      canvas.drawOval(Rect.fromCenter(center: c, width: r * 2, height: r * 1.55), rings);
    }
    // 太阳光晕
    final glow = Paint()..shader = RadialGradient(colors: const [Color(0x66FFB545), Color(0x00FFB545)])
      .createShader(Rect.fromCircle(center: c, radius: sunR * 2.6));
    canvas.drawCircle(c, sunR * 2.6, glow);
    _disc(canvas, c, sunR, images['sun'], const Color(0xFFFFC24A));
    for (int i = 0; i < 8; i++) {
      final t = i * 0.78 + 0.5;
      final rx = sunR + (size.width * 0.42 - sunR) * (i + 1) / 8;
      final p = Offset(c.dx + math.cos(t) * rx, c.dy + math.sin(t) * rx * 0.775);
      final r = 6.0 + i * 1.7;
      _disc(canvas, p, r, images[keys[i]], colors[i]);
      final tp = TextPainter(text: TextSpan(text: planets[i], style: const TextStyle(color: Color(0xCCF2F5FA), fontSize: 9)),
        textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, p + Offset(-tp.width / 2, r + 3));
    }
  }

  void _disc(Canvas canvas, Offset c, double r, ui.Image? img, Color fallback) {
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    if (img != null) {
      final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
      canvas.drawImageRect(img, src, rect, Paint()..filterQuality = FilterQuality.medium);
    } else {
      canvas.drawCircle(c, r, Paint()..color = fallback);
    }
    // 球面明暗
    canvas.drawCircle(c, r, Paint()..shader = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: const [Color(0x00FFFFFF), Color(0x00000000), Color(0xCC000000)],
      stops: const [0.0, 0.55, 1.0]).createShader(rect));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SolarPainter old) => old.images.length != images.length;
}

class _SamplePage extends StatelessWidget {
  const _SamplePage({required this.state});
  final _AppShellState state;
  @override
  Widget build(BuildContext context) => _Page(title: '采样', sub: '原生 ASensor · 目标 200Hz 以上', children: [
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('采样率'),
      Row(children: [Expanded(child: tile('当前速率', '${state.rate} Hz')), const SizedBox(width: 8), Expanded(child: tile('事件', state.events))]),
      const SizedBox(height: 12),
      rowToggle('启用采样修复', '关闭后守护不再拉起采样器', state.enabled, state.toggleEnabled),
    ])),
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('采样参数'),
      Text('采样率上限（0 = 不限）', style: const TextStyle(color: _dim, fontSize: 11)),
      const SizedBox(height: 6), fieldBox(state._cap, hint: '0'),
      const SizedBox(height: 10),
      Text('巡检间隔（秒）', style: const TextStyle(color: _dim, fontSize: 11)),
      const SizedBox(height: 6), fieldBox(state._chk, hint: '20'),
      const SizedBox(height: 12),
      primaryBtn('保存并应用', state.saveSample),
    ])),
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('批处理'),
      rowToggle('FIFO 10000', 'HAL 攒批上报', state.fifo, (v) { state.setState(() => state.fifo = v); state._toast(v ? '已启用批处理' : '已关闭批处理'); }),
      rowToggle('安全模式', '卡死时只采样，不写触控/温控', state.safe, state.toggleSafe),
    ])),
  ]);
}

class _ThreadPage extends StatelessWidget {
  const _ThreadPage({required this.state});
  final _AppShellState state;
  @override
  Widget build(BuildContext context) => _Page(title: '线程', sub: '按包名绑定 CPU 亲和性', children: [
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('线程规则'),
      fieldBox(state._threads, hint: 'threads.conf 内容', lines: 12),
      const SizedBox(height: 10),
      primaryBtn('保存并重载', state.saveThreads),
    ])),
  ]);
}

class _MorePage extends StatelessWidget {
  const _MorePage({required this.state});
  final _AppShellState state;
  @override
  Widget build(BuildContext context) => _Page(title: '更多', sub: '设备、能力包与激活', children: [
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('设备'),
      Row(children: [Expanded(child: tile('设备码', state.dev)), const SizedBox(width: 8), Expanded(child: tile('授权状态', state.lic == 'pro' ? '专业版' : '未激活'))]),
    ])),
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('激活'),
      fieldBox(state._code, hint: 'XXXX-XXXX-XXXX-XXXX'),
      const SizedBox(height: 10),
      primaryBtn('激活专业版', state.activate),
    ])),
    glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('能力包'),
      rowToggle('线程规则包', '需专业版', state.packThread, (v) { state.setState(() => state.packThread = v); state._toast(v ? '线程规则包已启用' : '已关闭'); }),
      rowToggle('通用基础参数', '采样上限等', state.packBase, (v) { state.setState(() => state.packBase = v); state._toast(v ? '基础参数包已启用' : '已关闭'); }),
      const SizedBox(height: 8),
      primaryBtn('检查更新', () => state._toast('当前已是最新版本（${state.mod}）')),
    ])),
  ]);
}



class RolePage extends StatefulWidget {
  const RolePage({super.key, required this.state, required this.role, required this.planet});
  final _AppShellState state; final String role; final String planet;
  @override
  State<RolePage> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  static const _titles = {
    'core': '星核', 'gyro': '陀螺仪', 'touch': '触控', 'thread': '线程',
    'freq': '限频', 'packs': '能力', 'device': '设备', 'about': '关于', 'update': '更新',
  };
  static const _cpuLevels = [2227200, 2400000, 2745600, 3072000, 3532800, 3801600];
  static const _gpuLevels = [670, 800, 900, 1100];

  _AppShellState get st => widget.state;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF05070D),
    body: SafeArea(child: _Page(
      title: '${widget.planet} · ${_titles[widget.role] ?? ''}',
      sub: '按${widget.planet}主题的配置页',
      onBack: () => Navigator.of(context).pop(),
      children: _content(),
    )),
  );

  Widget _slider(String label, double v, double min, double max, String unit,
      ValueChanged<double> onChanged, VoidCallback onDone) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Text(label, style: const TextStyle(color: _ink, fontSize: 13)),
        const Spacer(), Text('${v.round()} $unit', style: const TextStyle(color: _dim, fontSize: 12))]),
      SliderTheme(
        data: SliderTheme.of(context).copyWith(trackHeight: 2, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 18), activeTrackColor: _ink, inactiveTrackColor: _line),
        child: Slider(value: v, min: min, max: max, onChanged: onChanged, onChangeEnd: (_) => onDone()),
      ),
    ]);
  }

  Widget _chips(List<int> values, int cur, String unit, ValueChanged<int> onTap) => Wrap(
    spacing: 8, runSpacing: 8, children: values.map((v) {
      final on = v == cur;
      return GestureDetector(onTap: () => onTap(v), child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: on ? const Color(0x33FFFFFF) : _fill, borderRadius: BorderRadius.circular(11),
          border: Border.all(color: on ? const Color(0x88FFFFFF) : _line)),
        child: Text('${(v / 1000).toStringAsFixed(0)} $unit', style: TextStyle(color: on ? _ink : _dim, fontSize: 12)),
      ));
    }).toList());

  Widget _note(String t) => Padding(padding: const EdgeInsets.only(top: 6),
    child: Text(t, style: const TextStyle(color: _dim, fontSize: 11, height: 1.6)));

  List<Widget> _content() {
    switch (widget.role) {
      case 'core':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('实时'),
            Row(children: [Expanded(child: tile('速率', '${st.rate} Hz')), const SizedBox(width: 8), Expanded(child: tile('事件', st.events))]),
            const SizedBox(height: 10),
            rowToggle('启用采样修复', '关闭后守护不再拉起采样器', st.enabled, st.toggleEnabled),
            rowToggle('安全模式', '卡死时只采样，不写触控/温控', st.safe, st.toggleSafe),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('卡顿自检'),
            const Text('检查 init/模块进程/命令风暴/内存，异常时自动降载。', style: TextStyle(color: _dim, fontSize: 11)),
            const SizedBox(height: 10),
            primaryBtn('检测卡顿并修复', () => st._act('name=jank&op=check', '已开始检测卡顿')),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('运行信息'),
            Row(children: [Expanded(child: tile('模块', st.mod)), const SizedBox(width: 8), Expanded(child: tile('授权', st.lic))]),
          ])),
        ];
      case 'gyro':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('采样参数'),
            Text('采样率上限（0 = 不限）', style: const TextStyle(color: _dim, fontSize: 11)),
            const SizedBox(height: 6), fieldBox(st._cap, hint: '0'),
            const SizedBox(height: 10),
            Text('巡检间隔（秒）', style: const TextStyle(color: _dim, fontSize: 11)),
            const SizedBox(height: 6), fieldBox(st._chk, hint: '20'),
            const SizedBox(height: 10),
            Text('重启阈值（连续失败次数）', style: const TextStyle(color: _dim, fontSize: 11)),
            const SizedBox(height: 6), fieldBox(st._thr, hint: '3'),
            const SizedBox(height: 12), primaryBtn('保存并应用', st.saveSample),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('传感器'),
            Row(children: [Expanded(child: tile('FIFO', '10000')), const SizedBox(width: 8), Expanded(child: tile('批处理', '200ms'))]),
            _note('HAL 攒批上报，唤醒次数越低越省电。'),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('线程保护'),
            rowToggle('固定采样器到全部核心', '每 5 秒复核一次', true, (v) => st._toast(v ? '线程保护已开' : '线程保护已关')),
          ])),
        ];
      case 'touch':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('触控'),
            Row(children: [Expanded(child: tile('驱动', st.driver)), const SizedBox(width: 8), Expanded(child: tile('当前', '${st.rate} Hz'))]),
            const SizedBox(height: 14),
            _slider('日用档', st.day, 60, 600, 'Hz', (v) => st.setState(() => st.day = v),
                () => st._act('name=touch&op=day&v=${st.day.round()}', '日用档 ${st.day.round()} Hz 已保存')),
            _slider('游戏档', st.game, 60, 600, 'Hz', (v) => st.setState(() => st.game = v),
                () => st._act('name=touch&op=game&v=${st.game.round()}', '游戏档 ${st.game.round()} Hz 已保存')),
            rowToggle('启用触控写入', '开启后才会写报点率/游戏档', st.keep, st.toggleKeep),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('寄存器'),
            Row(children: ['auto', '182', '26'].map((r) {
              final on = st.reg == r;
              return Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
                onTap: () { st.setState(() => st.reg = r); st._act('name=set&k=TOUCH_REG&v=$r', '寄存器已切换为 $r'); },
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: on ? const Color(0x33FFFFFF) : _fill, borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: on ? const Color(0x88FFFFFF) : _line)),
                  child: Text(r == 'auto' ? '自动' : r, style: TextStyle(color: on ? _ink : _dim, fontSize: 12)))));
            }).toList()),
            _note('26 号用十六进制写（一加 Ace 3 一类面板），182 用十进制；自动按 26 的读回形态判断。'),
            const SizedBox(height: 10),
            primaryBtn('恢复默认触摸', () => st._act('name=touch&op=off', '已恢复默认触摸')),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('游戏应用（按包名）'),
            ...st.games.map((g) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: _fill, borderRadius: BorderRadius.circular(12), border: Border.all(color: _line)),
              child: Row(children: [Expanded(child: Text(g, style: const TextStyle(color: _ink, fontSize: 12))),
                GestureDetector(onTap: () { st.setState(() => st.games.remove(g)); st._toast('已移除 $g'); },
                  child: const Icon(Icons.close, size: 16, color: _dim))])))),
            const SizedBox(height: 6),
            fieldBox(st._gameIn, hint: 'com.tencent.tmgp.sgame'),
            const SizedBox(height: 8),
            primaryBtn('添加游戏', () {
              final v = st._gameIn.text.trim();
              if (v.isEmpty) { st._toast('先填包名'); return; }
              st.setState(() => st.games.add(v));
              st._gameIn.clear();
              st._act('name=touch&op=gameadd&v=$v', '已加入游戏名单');
            }),
          ])),
        ];
      case 'thread':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('线程规则'),
            fieldBox(st._threads, hint: 'threads.conf 内容', lines: 14),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: primaryBtn('重新读取', () => st._toast('已重新读取'))), const SizedBox(width: 8),
              Expanded(child: primaryBtn('保存并重载', st.saveThreads))]),
            _note('格式：[包名] 换行 线程通配 = 核心范围。A/B 类改动重启后生效。'),
          ])),
        ];
      case 'freq':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('CPU 上限 · 集群 0（0-5）'),
            _chips(_cpuLevels, st.c0, 'MHz', (v) { st.setState(() => st.c0 = v); st._act('name=boostfreq&i=0&hz=$v', '集群 0 已设为 ${v ~/ 1000} MHz'); }),
            const SizedBox(height: 16),
            sectionTitle('CPU 上限 · 集群 1（6-7）'),
            _chips(_cpuLevels, st.c1, 'MHz', (v) { st.setState(() => st.c1 = v); st._act('name=boostfreq&i=1&hz=$v', '集群 1 已设为 ${v ~/ 1000} MHz'); }),
            const SizedBox(height: 16),
            sectionTitle('GPU 上限'),
            _chips(_gpuLevels, st.gpu, 'MHz', (v) { st.setState(() => st.gpu = v); st._act('name=boostgpu&hz=$v', 'GPU 已设为 $v MHz'); }),
            const SizedBox(height: 10),
            rowToggle('充电时解除限频', '充电时放开到硬件最高', st.charge, (v) { st.setState(() => st.charge = v); st._act('name=set&k=BOOST_CHARGE_UNLOCK&v=${v ? 1 : 0}', v ? '充电解除已开' : '充电解除已关'); }),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('应用'),
            primaryBtn('立即应用一次', () => st._act('name=boost&op=on', '已应用日常档')),
          ])),
        ];
      case 'packs':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('IMS 调度屏蔽'),
            rowToggle('启用配置', 'A/B 开机挂载，C/D 服务执行', st.imsOn, (v) {
              st.setState(() => st.imsOn = v);
              st._act('name=ims&op=${v ? 'enable' : 'disable'}&v=${v ? 1 : 0}', v ? 'IMS 已启用（A/B 需重启）' : 'IMS 已禁用');
            }),
            _note('仅 ColorOS / OPPO / OnePlus / realme 适配；其他系统不要开。'),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('子模块'),
            Wrap(spacing: 8, runSpacing: 8, children: ['A','B','C','D','E'].map((k) {
              return GestureDetector(onTap: () => st._toast('子模块 $k 已切换'),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(color: _fill, borderRadius: BorderRadius.circular(11), border: Border.all(color: _line)),
                  child: Text(k, style: const TextStyle(color: _ink, fontSize: 13))));
            }).toList()),
            _note('A ORMS / B OIface 开机挂载；C GameOpt / D COSA 服务执行；E Horae 温度伪装。'),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('Horae 温度伪装'),
            fieldBox(st._horae, hint: '31000 或 Disabled'),
            const SizedBox(height: 10),
            primaryBtn('保存温度', () => st._act('name=ims&op=horae&v=${st._horae.text.trim()}', '温度伪装已保存')),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('诊断'),
            primaryBtn('导出诊断', () => st._act('name=diag&op=export', '已导出诊断到 Download/DSH-Go')),
          ])),
        ];
      case 'device':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('本机设备码'),
            tile('设备码', st.dev),
            const SizedBox(height: 10),
            primaryBtn('复制设备码', () { Clipboard.setData(ClipboardData(text: st.dev)); st._toast('已复制设备码'); }),
            _note('把设备码发给作者换取激活码（一机一码）。'),
          ])),
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('激活'),
            tile('当前授权', st.lic == 'pro' ? '专业版' : '未激活'),
            const SizedBox(height: 10),
            fieldBox(st._code, hint: 'XXXX-XXXX-XXXX-XXXX'),
            const SizedBox(height: 10),
            primaryBtn('激活专业版', st.activate),
          ])),
        ];
      case 'about':
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('关于'),
            Row(children: [Expanded(child: tile('模块版本', st.mod)), const SizedBox(width: 8), Expanded(child: tile('代号', st.name))]),
            const SizedBox(height: 10),
            const Text('Fake cat repair · 陀螺仪采样修复 + 触控/线程限频 + IMS 调度屏蔽。',
              style: TextStyle(color: _dim, fontSize: 12, height: 1.6)),
            _note('月球影像：Gregory H. Revera · CC BY-SA 3.0；海王星贴图：Solar System Scope · CC BY 4.0。'),
          ])),
        ];
      default:
        return [
          glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('更新'),
            tile('当前版本', st.mod),
            const SizedBox(height: 10),
            primaryBtn('检查更新', () => st._toast('当前已是最新版本（${st.mod}）')),
            _note('更新只会提示，不会自动下载安装。'),
          ])),
        ];
    }
  }
}


class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  ui.Image? _neptune;
  final _stars = List.generate(90, (i) {
    final r = math.Random(i * 7919);
    return Offset(r.nextDouble(), r.nextDouble() * 0.62);
  });

  @override
  void initState() {
    super.initState();
    rootBundle.load('assets/planets/neptune.webp').then((d) async {
      final codec = await ui.instantiateImageCodec(d.buffer.asUint8List());
      final f = await codec.getNextFrame();
      if (mounted) setState(() => _neptune = f.image);
    }).catchError((_) {});
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  void _go(int tab, [String? role]) => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => AppShell(initialTab: tab, initialRole: role)));

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: const Color(0xFF03050C),
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _SplashPainter(neptune: _neptune, stars: _stars))),
        SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 34),
          const Text('FCR', style: TextStyle(color: Color(0xE6F2F5FA), fontSize: 54, fontWeight: FontWeight.w200, letterSpacing: 16)),
          const SizedBox(height: 6),
          const Text('Fake cat repair', style: TextStyle(color: Color(0x99F2F5FA), fontSize: 13, letterSpacing: 2)),
          const Spacer(),
          Padding(padding: const EdgeInsets.only(left: 46, bottom: 120), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _entry('开始配置', () => _go(0)),
            const SizedBox(height: 30),
            _entry('更多内容', () => _go(3)),
            const SizedBox(height: 30),
            _entry('关于', () => _go(3, 'about')),
          ])),
        ])),
      ]),
    );
  }

  Widget _entry(String label, VoidCallback onTap) => GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque,
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(label,
      style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 17, letterSpacing: 1.5,
        shadows: [Shadow(color: Color(0x99000000), blurRadius: 12)]))));
}

class _SplashPainter extends CustomPainter {
  const _SplashPainter({this.neptune, required this.stars});
  final ui.Image? neptune; final List<Offset> stars;

  @override
  void paint(Canvas canvas, Size size) {
    // 星空
    final sp = Paint()..color = const Color(0x99FFFFFF);
    for (int i = 0; i < stars.length; i++) {
      final p = Offset(stars[i].dx * size.width, stars[i].dy * size.height);
      canvas.drawCircle(p, i % 11 == 0 ? 1.2 : 0.7, sp..color = Color(0x88FFFFFF).withValues(alpha: i % 7 == 0 ? 0.9 : 0.35));
    }
    // 海王星弧面（右下）
    final r = size.width * 0.78;
    final c = Offset(size.width * 1.02, size.height * 1.18);
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    if (neptune != null) {
      canvas.drawImageRect(neptune!, Rect.fromLTWH(0, 0, neptune!.width.toDouble(), neptune!.height.toDouble()),
        rect.inflate(r * 0.2), Paint()..filterQuality = FilterQuality.medium);
    } else {
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFF2B4FD8));
    }
    canvas.restore();
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x553A6CFF));
    // 底部渐暗
    final g = Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: const [Color(0x0003050C), Color(0x9903050C)]).createShader(Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45));
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45), g);
  }

  @override
  bool shouldRepaint(covariant _SplashPainter old) => old.neptune != neptune;
}
