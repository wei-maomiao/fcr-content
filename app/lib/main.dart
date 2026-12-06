import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:prism_ui/liquid_glass.dart';

void main() => runApp(const FcrApp());

const _bg = Color(0xFF070B14);
const _ink = Color(0xFFEAF2FF);
const _dim = Color(0xFF8FA2BD);
const _gold = Color(0xFFF1D08A);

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
        colorScheme: ColorScheme.fromSeed(seedColor: _gold, brightness: Brightness.dark),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  VideoPlayerController? _video;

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
          Container(color: const Color(0x66050A14)),
          SafeArea(
            child: LiquidGlassScope(
              enabled: true,
              quality: LiquidGlassQuality.ultra,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                children: [
                  const Text('Fake cat repair',
                      style: TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Neptune · 液态玻璃预览',
                      style: TextStyle(color: _dim, fontSize: 12)),
                  const SizedBox(height: 18),
                  _glass(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('星核', style: TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _tile('速率', '392 Hz')),
                        const SizedBox(width: 10),
                        Expanded(child: _tile('事件', '12039')),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _tile('模块', '50001')),
                        const SizedBox(width: 10),
                        Expanded(child: _tile('授权', 'pro')),
                      ]),
                    ],
                  )),
                  const SizedBox(height: 12),
                  _glass(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('采样设置', style: TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _row('启用采样修复', '关闭后守护不再拉起采样服务', true),
                      const SizedBox(height: 12),
                      _row('安全模式', '卡死时只采样，不写触控/温控', false),
                      const SizedBox(height: 14),
                      _primary('保存并应用'),
                    ],
                  )),
                  const SizedBox(height: 12),
                  _glass(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('线程规则', style: TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Container(
                        height: 150,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0x33000000),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x33FFFFFF)),
                        ),
                        child: const SingleChildScrollView(
                          child: Text(
                            "# 默认线程规则\n[com.kugou.android.lite]\n* = 0-2\n\n[com.tencent.qqmusic]\n* = 0-2\n\n[com.miui.player]\n* = 0-2",
                            style: TextStyle(color: _dim, fontSize: 11, height: 1.5, fontFamily: 'monospace'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _primary('保存并重载'),
                    ],
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glass({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: LiquidGlass(
        style: LiquidGlassStyle(
          tint: const Color(0x9E0E1626),
          blur: 2.5,
          refraction: 60,
          bevel: 20,
          saturation: 1.4,
          brightness: 1.0,
          rim: 0.32,
          rimWidth: 1.2,
          rimTail: 0.18,
          rimFocus: 1,
          rimAdded: 0.35,
          hairline: 0.67,
        ),
        borderRadius: BorderRadius.circular(22),
        shadows: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }

  Widget _tile(String k, String v) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0x2EFFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x22FFFFFF)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: const TextStyle(color: _dim, fontSize: 11)),
        const SizedBox(height: 6),
        Text(v, style: const TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _row(String title, String desc, bool on) {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: _ink, fontSize: 14)),
        const SizedBox(height: 3),
        Text(desc, style: const TextStyle(color: _dim, fontSize: 11)),
      ])),
      Switch(value: on, onChanged: (_) {}),
    ]);
  }

  Widget _primary(String label) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: const Color(0xFF1A1206),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
