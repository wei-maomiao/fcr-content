import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:prism_ui/liquid_glass.dart';

void main() => runApp(const FcrApp());

const _bg = Color(0xFF05080F);
const _ink = Color(0xFFEAF2FF);
const _dim = Color(0xFF93A4BC);
const _line = Color(0x22FFFFFF);

class Planet {
  const Planet(this.name, this.role, this.color, this.size);
  final String name, role;
  final Color color;
  final double size;
}

const _planets = [
  Planet('太阳', '星核', Color(0xFFF6A23C), 26),
  Planet('水星', '陀螺仪', Color(0xFF9AA3AD), 10),
  Planet('金星', '触控', Color(0xFFE0A35B), 12),
  Planet('地球', '线程', Color(0xFF3D7BD6), 13),
  Planet('火星', '限频', Color(0xFFC1553B), 11),
  Planet('木星', '能力', Color(0xFFC8A57A), 20),
  Planet('土星', '设备', Color(0xFFD9C08A), 18),
  Planet('天王星', '关于', Color(0xFF79C7D6), 15),
  Planet('海王星', '更新', Color(0xFF3B63D8), 15),
];

class FcrApp extends StatelessWidget {
  const FcrApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: _bg,
      colorScheme: const ColorScheme.dark(primary: _ink, surface: _bg)),
    home: const ShellPage(),
  );
}

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  VideoPlayerController? _video;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _video = VideoPlayerController.asset('assets/sky_space.mp4')
      ..setLooping(true)..setVolume(0)
      ..initialize().then((_) { if (mounted) { _video!.play(); setState(() {}); } });
  }

  @override
  void dispose() { _video?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(fit: StackFit.expand, children: [
        if (_video?.value.isInitialized ?? false)
          FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge,
            child: SizedBox(width: _video!.value.size.width, height: _video!.value.size.height,
              child: VideoPlayer(_video!))),
        const DecoratedBox(decoration: BoxDecoration(color: Color(0x1A030A12))),
        SafeArea(child: LiquidGlassScope(enabled: true, quality: LiquidGlassQuality.standard,
          child: Column(children: [
            Expanded(child: IndexedStack(index: _tab, children: const [
              SolarPage(), SamplePage(), ThreadPage(), MorePage(),
            ])),
            _navBar(),
          ]))),
      ]),
    );
  }

  Widget _navBar() {
    const items = [('星系', Icons.blur_on), ('采样', Icons.waves), ('线程', Icons.hub_outlined), ('更多', Icons.menu)];
    return Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Container(height: 60,
        decoration: BoxDecoration(color: const Color(0x66070C14), borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _line)),
        child: Row(children: List.generate(items.length, (i) {
          final on = i == _tab;
          return Expanded(child: GestureDetector(behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _tab = i),
            child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(items[i].$2, size: 20, color: on ? _ink : _dim),
              const SizedBox(height: 2),
              Text(items[i].$1, style: TextStyle(color: on ? _ink : _dim, fontSize: 10.5)),
            ]))));
        })),
      ));
  }
}

class SolarPage extends StatefulWidget {
  const SolarPage({super.key});
  @override
  State<SolarPage> createState() => _SolarPageState();
}

class _SolarPageState extends State<SolarPage> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 120))..repeat();

  @override
  void dispose() { _spin.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('我们的星系', style: TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text('Neptune · 点行星进入配置', style: TextStyle(color: _dim, fontSize: 12)),
        ])),
      Expanded(child: LayoutBuilder(builder: (ctx, c) {
        final w = c.maxWidth, h = c.maxHeight;
        final cx = w / 2, cy = h * 0.52;
        final rmax = math.min(w, h) * 0.42;
        return AnimatedBuilder(animation: _spin, builder: (_, __) {
          final t = _spin.value * math.pi * 2;
          return Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _OrbitPainter(cx, cy, rmax))),
            // sun
            _dot(_planets[0], cx, cy, onTap: () => _open(_planets[0])),
            for (var i = 1; i < _planets.length; i++)
              _dot(_planets[i],
                cx + math.cos(t / (1.4 + i * 0.35) + i * 0.8) * (rmax * (i / 9)),
                cy + math.sin(t / (1.4 + i * 0.35) + i * 0.8) * (rmax * (i / 9)),
                onTap: () => _open(_planets[i])),
          ]);
        });
      })),
    ]);
  }

  Widget _dot(Planet p, double x, double y, {required VoidCallback onTap}) {
    final d = p.size * 2 + 20;
    return Positioned(left: x - d / 2, top: y - d / 2, child: GestureDetector(onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: d, height: d, decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: [p.color, Color.lerp(p.color, Colors.black, 0.45)!],
            center: const Alignment(-0.35, -0.35), radius: 0.9),
          boxShadow: [BoxShadow(color: p.color.withValues(alpha: 0.35), blurRadius: 14)])),
        const SizedBox(height: 4),
        Text(p.name, style: const TextStyle(color: _dim, fontSize: 9)),
      ])));
  }

  void _open(Planet p) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanetPage(planet: p)));
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.cx, this.cy, this.rmax);
  final double cx, cy, rmax;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8
      ..color = const Color(0x33AFC6E8);
    for (var i = 1; i < 9; i++) {
      canvas.drawCircle(Offset(cx, cy), rmax * (i / 9), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _OrbitPainter old) => false;
}

class PlanetPage extends StatelessWidget {
  const PlanetPage({super.key, required this.planet});
  final Planet planet;

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Row(children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: _ink),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${planet.name} · ${planet.role}',
                style: const TextStyle(color: _ink, fontSize: 20, fontWeight: FontWeight.w700)),
            Text('按${planet.name}主题的配置页', style: const TextStyle(color: _dim, fontSize: 11)),
          ]),
        ]),
        const SizedBox(height: 14),
        ..._content(planet.role),
      ],
    );
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: LiquidGlassScope(
          enabled: true,
          quality: LiquidGlassQuality.standard,
          child: body,
        ),
      ),
    );
  }

  List<Widget> _content(String role) {
    switch (role) {
      case '星核':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('运行状态'),
            Row(children: [Expanded(child: tile('速率', '392 Hz')), const SizedBox(width: 10), Expanded(child: tile('事件', '12039'))]),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: tile('模块', '50001')), const SizedBox(width: 10), Expanded(child: tile('授权', 'pro'))]),
          ])),
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('采样修复'), lineRow('启用采样修复', '关闭后守护不再拉起', true), const SizedBox(height: 12), primary('保存并应用'),
          ])),
        ];
      case '陀螺仪':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('实时'), tile('采样率', '-- Hz'), const SizedBox(height: 10), tile('传感器', '原生 ASensor'),
          ])),
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('采样参数'), tile('上限', '0（不限）'), const SizedBox(height: 10), tile('巡检间隔', '20 秒'),
          ])),
        ];
      case '触控':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('触控'), tile('驱动', 'ColorOS'), const SizedBox(height: 10), tile('当前采样率', '120 Hz'),
            const SizedBox(height: 10), lineRow('启用触控写入', '仅 ColorOS 写入', false),
          ])),
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('档位'), tile('日用', '120 Hz'), const SizedBox(height: 10), tile('游戏', '360 Hz'),
          ])),
        ];
      case '线程':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('线程规则'),
            Container(height: 220, padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0x22000000), borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x22FFFFFF))),
              child: const SingleChildScrollView(child: Text(
                "# 默认线程规则\n\n[com.kugou.android.lite]\n* = 0-2\n\n[com.tencent.qqmusic]\n* = 0-2\n\n[com.miui.player]\n* = 0-2",
                style: TextStyle(color: _dim, fontSize: 11, height: 1.6, fontFamily: 'monospace')))),
            const SizedBox(height: 12), primary('保存并重载'),
          ])),
        ];
      case '限频':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('日常上限'), tile('CPU 0-5', '3532.8 MHz'), const SizedBox(height: 10), tile('CPU 6-7', '3801.6 MHz'),
            const SizedBox(height: 10), lineRow('充电时解除限频', '插电放开到硬件最高', true),
          ])),
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('游戏名单'), tile('王者荣耀', 'com.tencent.tmgp.sgame'), const SizedBox(height: 12), primary('保存'),
          ])),
        ];
      case '能力':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('能力包'), lineRow('线程规则包 · 骁龙8Gen2', '按机型绑定，需专业版', false),
            const SizedBox(height: 10), lineRow('通用基础参数', '采样上限等通用键', false),
            const SizedBox(height: 12), primary('打开云端配置'),
          ])),
        ];
      case '设备':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('本机'), tile('设备码', 'XXXX-XXXX-XXXX'), const SizedBox(height: 10), tile('授权状态', '未激活'),
            const SizedBox(height: 10), tile('模块版本', '5.6.0'),
          ])),
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('激活'), tile('激活码', 'XXXX-XXXX-XXXX-XXXX'), const SizedBox(height: 12), primary('激活专业版'),
          ])),
        ];
      case '关于':
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('关于'), tile('模块', 'Fake cat repair'), const SizedBox(height: 10), tile('代号', 'Neptune'),
            const SizedBox(height: 10), tile('版本', 'v5.6.0'),
          ])),
        ];
      default: // 更新
        return [
          glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('更新'), tile('当前版本', '5.6.0'), const SizedBox(height: 10), tile('最新版本', '检查中…'),
            const SizedBox(height: 12), primary('检查更新'),
          ])),
        ];
    }
  }
}

class SamplePage extends StatelessWidget {
  const SamplePage({super.key});
  @override
  Widget build(BuildContext context) => _page('采样', '原生 ASensor · 目标 200Hz 以上', [
    glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('采样率'), tile('当前速率', '-- Hz'), const SizedBox(height: 10), tile('采样上限', '0（不限）'),
    ])),
    glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('批处理'), lineRow('FIFO 10000', 'HAL 攒批上报', true), const SizedBox(height: 12), primary('保存并应用'),
    ])),
  ]);
}

class ThreadPage extends StatelessWidget {
  const ThreadPage({super.key});
  @override
  Widget build(BuildContext context) => _page('线程', '按包名绑定核心与亲和性', [
    glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('规则全文'),
      Container(height: 340, padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0x22000000), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x22FFFFFF))),
        child: const SingleChildScrollView(child: Text(
          "# 默认线程规则\n\n[com.kugou.android.lite]\n* = 0-2\n\n[com.tencent.qqmusic]\n* = 0-2\n\n[com.miui.player]\n* = 0-2\n\n[com.microsoft.emmx]\n* = 0-2",
          style: TextStyle(color: _dim, fontSize: 11, height: 1.6, fontFamily: 'monospace')))),
      const SizedBox(height: 12), primary('保存并重载'),
    ])),
  ]);
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});
  @override
  Widget build(BuildContext context) => _page('更多', '设备、能力包与激活', [
    glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('设备'), tile('设备码', 'XXXX-XXXX-XXXX'), const SizedBox(height: 10), tile('授权状态', '未激活'),
    ])),
    glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('能力包'), lineRow('线程规则包', '需专业版', false), const SizedBox(height: 10),
      lineRow('通用基础参数', '采样上限等', false), const SizedBox(height: 12), primary('打开云端配置'),
    ])),
  ]);
}

Widget _page(String title, String sub, List<Widget> children) => ListView(
  padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
  children: [
    Text(title, style: const TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w700)),
    const SizedBox(height: 4),
    Text(sub, style: const TextStyle(color: _dim, fontSize: 12)),
    const SizedBox(height: 16),
    ...children,
  ],
);

Widget glass({required Widget child}) => Padding(padding: const EdgeInsets.only(bottom: 10),
  child: LiquidGlass(
    style: const LiquidGlassStyle(tint: Color(0x26000000), blur: 2.6, refraction: 62, bevel: 22,
      saturation: 1.0, brightness: 1.0, rim: 0.22, rimWidth: 1.2, rimTail: 0.16, rimFocus: 1,
      rimAdded: 0.0, hairline: 0.5),
    borderRadius: BorderRadius.circular(22),
    shadows: const [BoxShadow(color: Color(0x55000000), blurRadius: 20, offset: Offset(0, 8))],
    child: Padding(padding: const EdgeInsets.all(16), child: child)));

Widget tile(String k, String v) => Container(
  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
  decoration: BoxDecoration(color: const Color(0x1AFFFFFF), borderRadius: BorderRadius.circular(14),
    border: Border.all(color: const Color(0x1FFFFFFF))),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(k, style: const TextStyle(color: _dim, fontSize: 11)),
    const SizedBox(height: 6),
    Text(v, style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w600)),
  ]));

Widget lineRow(String title, String desc, bool on) => Row(children: [
  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: _ink, fontSize: 14)),
    const SizedBox(height: 3),
    Text(desc, style: const TextStyle(color: _dim, fontSize: 11)),
  ])),
  Switch(value: on, onChanged: (_) {}),
]);

Widget primary(String label) => Container(width: double.infinity, height: 42, alignment: Alignment.center,
  decoration: BoxDecoration(color: const Color(0x2EFFFFFF), borderRadius: BorderRadius.circular(14),
    border: Border.all(color: const Color(0x44FFFFFF))),
  child: Text(label, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600)));

Widget sectionTitle(String t) => Padding(padding: const EdgeInsets.only(bottom: 10),
  child: Row(children: [
    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFCFE0F5), shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Text(t, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600)),
  ]));
