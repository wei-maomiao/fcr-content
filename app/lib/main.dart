import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:prism_ui/liquid_glass.dart';

void main() => runApp(const FcrApp());

const _bg = Color(0xFF05080F);
const _ink = Color(0xFFEAF2FF);
const _dim = Color(0xFF93A4BC);
const _line = Color(0x22FFFFFF);

class FcrApp extends StatelessWidget {
  const FcrApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.dark(primary: _ink, surface: _bg),
      ),
      home: const ShellPage(),
    );
  }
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
      ..setLooping(true)
      ..setVolume(0)
      ..initialize().then((_) {
        if (mounted) { _video!.play(); setState(() {}); }
      });
  }

  @override
  void dispose() { _video?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_video?.value.isInitialized ?? false)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _video!.value.size.width,
                height: _video!.value.size.height,
                child: VideoPlayer(_video!),
              ),
            ),
          const DecoratedBox(decoration: BoxDecoration(color: Color(0x33030A12))),
          SafeArea(
            child: LiquidGlassScope(
              enabled: true,
              quality: LiquidGlassQuality.ultra,
              child: Column(
                children: [
                  Expanded(
                    child: IndexedStack(
                      index: _tab,
                      children: const [
                        _HomePage(),
                        _SamplePage(),
                        _ThreadPage(),
                        _MorePage(),
                      ],
                    ),
                  ),
                  _navBar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navBar() {
    const items = [('星核', Icons.blur_on), ('采样', Icons.waves), ('线程', Icons.hub_outlined), ('更多', Icons.menu)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: const Color(0x66070C14),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _line),
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final on = i == _tab;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _tab = i),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(items[i].$2, size: 20, color: on ? _ink : _dim),
                      const SizedBox(height: 3),
                      Text(items[i].$1, style: TextStyle(color: on ? _ink : _dim, fontSize: 10.5)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({super.key, required this.title, required this.sub, required this.children});
  final String title; final String sub; final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      children: [
        Text(title, style: const TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(color: _dim, fontSize: 12)),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

Widget glass({required Widget child, EdgeInsets pad = const EdgeInsets.all(16)}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: LiquidGlass(
      style: const LiquidGlassStyle(
        tint: Color(0x26FFFFFF),
        blur: 2.6,
        refraction: 62,
        bevel: 22,
        saturation: 1.05,
        brightness: 1.02,
        rim: 0.26,
        rimWidth: 1.2,
        rimTail: 0.16,
        rimFocus: 1,
        rimAdded: 0.0,
        hairline: 0.55,
      ),
      borderRadius: BorderRadius.circular(22),
      shadows: const [BoxShadow(color: Color(0x55000000), blurRadius: 20, offset: Offset(0, 8))],
      child: Padding(padding: pad, child: child),
    ),
  );
}

Widget tile(String k, String v) => Container(
  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
  decoration: BoxDecoration(
    color: const Color(0x1AFFFFFF),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: const Color(0x1FFFFFFF)),
  ),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(k, style: const TextStyle(color: _dim, fontSize: 11)),
    const SizedBox(height: 6),
    Text(v, style: const TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w600)),
  ]),
);

Widget lineRow(String title, String desc, bool on) => Row(children: [
  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: _ink, fontSize: 14)),
    const SizedBox(height: 3),
    Text(desc, style: const TextStyle(color: _dim, fontSize: 11)),
  ])),
  Switch(value: on, onChanged: (_) {}),
]);

Widget primary(String label) => Container(
  width: double.infinity,
  height: 42,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: const Color(0x2EFFFFFF),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: const Color(0x44FFFFFF)),
  ),
  child: Text(label, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600)),
);

Widget sectionTitle(String t) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Row(children: [
    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFCFE0F5), shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Text(t, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w600)),
  ]),
);

class _HomePage extends StatelessWidget {
  const _HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return _Page(title: 'Fake cat repair', sub: 'Neptune · 液态玻璃', children: [
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('星核'),
        Row(children: [Expanded(child: tile('速率', '392 Hz')), const SizedBox(width: 10), Expanded(child: tile('事件', '12039'))]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: tile('模块', '50001')), const SizedBox(width: 10), Expanded(child: tile('授权', 'pro'))]),
      ])),
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('采样设置'),
        lineRow('启用采样修复', '关闭后守护不再拉起采样服务', true),
        const SizedBox(height: 8),
        lineRow('安全模式', '卡死时只采样，不写触控/温控', false),
        const SizedBox(height: 12),
        primary('保存并应用'),
      ])),
    ]);
  }
}

class _SamplePage extends StatelessWidget {
  const _SamplePage({super.key});
  @override
  Widget build(BuildContext context) {
    return _Page(title: '采样', sub: '原生 ASensor · 目标 200Hz 以上', children: [
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('采样率'),
        tile('当前速率', '-- Hz'),
        const SizedBox(height: 10),
        tile('采样上限', '0（不限）'),
      ])),
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('批处理'),
        lineRow('FIFO 10000', 'HAL 攒批上报，唤醒次数越低越省电', true),
        const SizedBox(height: 12),
        primary('保存并应用'),
      ])),
    ]);
  }
}

class _ThreadPage extends StatelessWidget {
  const _ThreadPage({super.key});
  @override
  Widget build(BuildContext context) {
    return _Page(title: '线程', sub: '按包名绑定核心与亲和性', children: [
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('规则全文（THREADS.CONF）'),
        Container(
          height: 320,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0x22000000),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x22FFFFFF)),
          ),
          child: const SingleChildScrollView(
            child: Text(
              "# 默认线程规则\n\n[com.kugou.android.lite]\n* = 0-2\n\n[com.tencent.qqmusic]\n* = 0-2\n\n[com.miui.player]\n* = 0-2\n\n[com.microsoft.emmx]\n* = 0-2",
              style: TextStyle(color: _dim, fontSize: 11, height: 1.6, fontFamily: 'monospace'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        primary('保存并重载'),
      ])),
    ]);
  }
}

class _MorePage extends StatelessWidget {
  const _MorePage({super.key});
  @override
  Widget build(BuildContext context) {
    return _Page(title: '更多', sub: '设备、能力包与激活', children: [
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('设备'),
        tile('设备码', 'XXXX-XXXX-XXXX'),
        const SizedBox(height: 10),
        tile('授权状态', '未激活'),
      ])),
      glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        sectionTitle('能力包'),
        lineRow('线程规则包', '按机型绑定，需专业版', false),
        lineRow('通用基础参数', '采样上限、巡检间隔', false),
        const SizedBox(height: 12),
        primary('打开云端配置'),
      ])),
    ]);
  }
}
