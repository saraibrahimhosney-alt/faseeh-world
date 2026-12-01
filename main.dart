import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const FaseehWorldApp());
}

class FaseehWorldApp extends StatelessWidget {
  const FaseehWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'عَالَمُ فَصِيحٍ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.light,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainHomeScreen(),
      ),
    );
  }
}

/// مولّد المؤثرات الصوتية الحية (فرقعات، قفز، رنين نجوم، ليزر، موسيقى الفوز)
class ArcadeSoundFx {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playPop() => _playTone(startFreq: 340, endFreq: 920, duration: 0.14);
  static Future<void> playJump() => _playTone(startFreq: 240, endFreq: 680, duration: 0.22);
  static Future<void> playCatch() => _playTone(startFreq: 580, endFreq: 1040, duration: 0.18);
  static Future<void> playLaser() => _playTone(startFreq: 980, endFreq: 260, duration: 0.16);
  static Future<void> playSplash() => _playTone(startFreq: 280, endFreq: 130, duration: 0.20);
  static Future<void> playVictory() => _playFanfare();

  static Future<void> _playTone({
    required double startFreq,
    required double endFreq,
    required double duration,
  }) async {
    try {
      const int sampleRate = 22050;
      final int samples = (sampleRate * duration).toInt();
      final ByteData data = ByteData(44 + samples);
      _writeWavHeader(data, samples, sampleRate);

      for (int i = 0; i < samples; i++) {
        final double progress = i / samples;
        final double t = i / sampleRate;
        final double env = math.sin(progress * math.pi);
        final double freq = startFreq + (endFreq - startFreq) * progress;
        final double wave = math.sin(2.0 * math.pi * freq * t);
        final int val = (128 + (wave * env * 112)).clamp(0, 255).toInt();
        data.setUint8(44 + i, val);
      }

      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(BytesSource(data.buffer.asUint8List()), volume: 1.0);
    } catch (_) {}
  }

  static Future<void> _playFanfare() async {
    try {
      const int sampleRate = 22050;
      const double duration = 0.55;
      final int samples = (sampleRate * duration).toInt();
      final ByteData data = ByteData(44 + samples);
      _writeWavHeader(data, samples, sampleRate);

      const List<double> notes = [523.25, 659.25, 783.99, 1046.50];
      for (int i = 0; i < samples; i++) {
        final double progress = i / samples;
        final double t = i / sampleRate;
        final int noteIdx = (progress * notes.length).floor().clamp(0, notes.length - 1);
        final double localProg = (progress * notes.length) - noteIdx;
        final double env = math.sin(localProg * math.pi);
        final double wave = math.sin(2.0 * math.pi * notes[noteIdx] * t);
        final int val = (128 + (wave * env * 115)).clamp(0, 255).toInt();
        data.setUint8(44 + i, val);
      }

      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(BytesSource(data.buffer.asUint8List()), volume: 1.0);
    } catch (_) {}
  }

  static void _writeWavHeader(ByteData buffer, int numSamples, int sampleRate) {
    void writeStr(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    buffer.setUint32(4, 36 + numSamples, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate, Endian.little);
    buffer.setUint16(32, 1, Endian.little);
    buffer.setUint16(34, 8, Endian.little);
    writeStr(36, 'data');
    buffer.setUint32(40, numSamples, Endian.little);
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bgCtrl;

  int _totalStars = 50;
  int _sectionIndex = 0; // 0: مدينة الألعاب الحركية, 1: حروفنا الجميلة, 2: قصص مصورة
  int? _activeGameIndex;
  String _owlBubble = 'مَرْحَباً يَا بَطَلُ! اخْتَرْ لُعْبَةً مُمْتِعَةً وَاجْمَعِ النُّجُومَ! 🌟';

  final List> _gamesList = const [
    {
      'title': 'فَرْقَعَةُ البَالُونَاتِ',
      'subtitle': 'فَرْقِعِ البَالُونَاتِ الطَّائِرَةَ قَبْلَ أَنْ تَهْرُبَ!',
      'emoji': '🎈',
      'badge': '💥 فَرْقَعَةٌ وَمَرَحٌ',
      'color': Color(0xFFEC4899),
    },
    {
      'title': 'قَفْزَةُ الضِّفْدَعِ',
      'subtitle': 'اقْفِزْ فَوْقَ أَوْرَاقِ اللُّوتُسِ إِلَى جَزِيرَةِ التَّاجِ!',
      'emoji': '🐸',
      'badge': '⤴️ قَفْزٌ وَمُغَامَرَةٌ',
      'color': Color(0xFF10B981),
    },
    {
      'title': 'سَلَّةُ الفَوَاكِهِ',
      'subtitle': 'حَرِّكِ السَّلَّةَ وَالْتَقِطِ الفَوَاكِهَ المُتَسَاقِطَةَ!',
      'emoji': '🧺',
      'badge': '🍎 سُرْعَةٌ وَتَرْكِيزٌ',
      'color': Color(0xFFF59E0B),
    },
    {
      'title': 'صَارُوخُ الفَضَاءِ',
      'subtitle': 'أَطْلِقِ اللَّيْزَرَ النَّجْمِيَّ وَفَجِّرِ الكَوَاكِبَ!',
      'emoji': '🚀',
      'badge': '⚡ انْطِلَاقٌ فَضَائِيٌّ',
      'color': Color(0xFF7C3AED),
    },
    {
      'title': 'صَيْدُ الأَسْمَاكِ',
      'subtitle': 'أَنْزِلِ الصِّنَّارَةَ وَاصْطَدِ الأَسْمَاكَ السَّرِيعَةَ!',
      'emoji': '🎣',
      'badge': '🐠 صَيْدٌ وَتَحَدٍّ',
      'color': Color(0xFF0284C7),
    },
    {
      'title': 'طَائِرَةُ السَّحَابِ',
      'subtitle': 'حَلِّقْ بِالطَّائِرَةِ وَاجْمَعِ النُّجُومَ الذَّهَبِيَّةَ!',
      'emoji': '✈️',
      'badge': '🌈 طَيَرَانٌ حُرٌّ',
      'color': Color(0xFF0EA5E9),
    },
  ];

  final List> _arabicLetters = const [
    {'letter': 'أ', 'word': 'أَسَدٌ', 'emoji': '🦁'},
    {'letter': 'ب', 'word': 'بَطَّةٌ', 'emoji': '🦆'},
    {'letter': 'ت', 'word': 'تُفَّاحَةٌ', 'emoji': '🍎'},
    {'letter': 'ث', 'word': 'ثَعْلَبٌ', 'emoji': '🦊'},
    {'letter': 'ج', 'word': 'جَمَلٌ', 'emoji': '🐪'},
    {'letter': 'ح', 'word': 'حِصَانٌ', 'emoji': '🐴'},
    {'letter': 'خ', 'word': 'خَرُوفٌ', 'emoji': '🐑'},
    {'letter': 'د', 'word': 'دُلْفِينٌ', 'emoji': '🐬'},
    {'letter': 'ذ', 'word': 'ذُرَةٌ', 'emoji': '🌽'},
    {'letter': 'ر', 'word': 'رُمَّانٌ', 'emoji': '🍒'},
    {'letter': 'ز', 'word': 'زَرَافَةٌ', 'emoji': '🦒'},
    {'letter': 'س', 'word': 'سَمَكَةٌ', 'emoji': '🐠'},
    {'letter': 'ش', 'word': 'شَمْسٌ', 'emoji': '☀️'},
    {'letter': 'ص', 'word': 'صَقْرٌ', 'emoji': '🦅'},
    {'letter': 'ض', 'word': 'ضِفْدَعٌ', 'emoji': '🐸'},
    {'letter': 'ط', 'word': 'طَائِرَةٌ', 'emoji': '✈️'},
    {'letter': 'ظ', 'word': 'ظَرْفٌ', 'emoji': '✉️'},
    {'letter': 'ع', 'word': 'عُصْفُورٌ', 'emoji': '🐦'},
    {'letter': 'غ', 'word': 'غَزَالٌ', 'emoji': '🦌'},
    {'letter': 'ف', 'word': 'فَرَاشَةٌ', 'emoji': '🦋'},
    {'letter': 'ق', 'word': 'قَمَرٌ', 'emoji': '🌙'},
    {'letter': 'ك', 'word': 'كُرَةٌ', 'emoji': '⚽'},
    {'letter': 'ل', 'word': 'لَيْمُونٌ', 'emoji': '🍋'},
    {'letter': 'م', 'word': 'مَوْزٌ', 'emoji': '🍌'},
    {'letter': 'ن', 'word': 'نَحْلَةٌ', 'emoji': '🐝'},
    {'letter': 'هـ', 'word': 'هِلَالٌ', 'emoji': '🌛'},
    {'letter': 'و', 'word': 'وَرْدَةٌ', 'emoji': '🌹'},
    {'letter': 'ي', 'word': 'يَمَامَةٌ', 'emoji': '🕊️'},
  ];

  final List> _miniStories = const [
    {
      'title': 'مُغَامَرَةُ الضِّفْدَعِ فَرْحَانَ',
      'emoji': '🐸👑',
      'text': 'قَفَزَ الضِّفْدَعُ فَرْحَانُ فَوْقَ أَوْرَاقِ اللُّوتُسِ الخَضْرَاءِ بِشَجَاعَةٍ حَتَّى وَصَلَ إِلَى جَزِيرَةِ التَّاجِ الذَّهَبِيِّ وَاحْتَفَلَ مَعَ أَصْدِقَائِهِ!',
    },
    {
      'title': 'رِحْلَةُ الصَّارُوخِ العَجِيبِ',
      'emoji': '🚀🌟',
      'text': 'انْطَلَقَ الصَّارُوخُ الفَضَائِيُّ بَيْنَ النُّجُومِ اللَّامِعَةِ وَالكَوَاكِبِ المُلَوَّنَةِ لِيَكْتَشِفَ أَسْرَارَ الفَضَاءِ الوَاسِعِ!',
    },
    {
      'title': 'بُسْتَانُ الفَوَاكِهِ اللَّذِيذَةِ',
      'emoji': '🍎🧺',
      'text': 'تَسَاقَطَتِ التُّفَّاحَاتُ الحَمْرَاءُ وَالمَوْزُ الأَصْفَرُ مِنَ الأَشْجَارِ، فَجَمَعَهَا الأَطْفَالُ فِي السَّلَّةِ الكَبِيرَةِ بِسَعَادَةٍ وَنَشَاطٍ!',
    },
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  void _awardStars(int stars, String message) {
    setState(() {
      _totalStars += stars;
      _owlBubble = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // الخلفية الطبيعية المتحركة
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgCtrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: _AnimatedForestLandscapePainter(
                    progress: _bgCtrl.value,
                    skyColors: const [
                      Color(0xFF38BDF8),
                      Color(0xFFBAE6FD),
                      Color(0xFFFEF9C3),
                    ],
                    hillColor: const Color(0xFF4ADE80),
                  ),
                );
              },
            ),
          ),

          // المحتوى الرئيسي
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                if (_activeGameIndex == null) _buildNavigationTabs(),
                Expanded(
                  child: _activeGameIndex != null
                      ? _buildActiveArcadeGame(_activeGameIndex!)
                      : _buildCurrentTabContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(245),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF0EA5E9), width: 3),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Row(
        children: [
          if (_activeGameIndex != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () {
                  ArcadeSoundFx.playPop();
                  setState(() {
                    _activeGameIndex = null;
                    _owlBubble = '🎮 اخْتَرْ لُعْبَةً أُخْرَى مِنَ الأَلْعَابِ السِّتَّةِ!';
                  });
                },
                icon: const Icon(Icons.arrow_back_rounded, size: 22),
                label: const Text('الأَلْعَابُ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),

          // شعار التطبيق
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0284C7), Color(0xFF10B981)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🦉', style: TextStyle(fontSize: 24)),
                SizedBox(width: 6),
                Text(
                  'عَالَمُ فَصِيحٍ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // رسالة البومة التشجيعية
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBAE6FD), width: 2),
              ),
              child: Text(
                _owlBubble,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0369A1),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // عداد النجوم
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF59E0B), width: 2.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⭐', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 4),
                Text(
                  '$_totalStars',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTabs() {
    final List> tabs = [
      {'label': '🎮 مَدِينَةُ الأَلْعَابِ', 'color': const Color(0xFFEC4899)},
      {'label': '🔤 حُرُوفُنَا الجَمِيلَةُ', 'color': const Color(0xFF0EA5E9)},
      {'label': '📖 قِصَصٌ مُمْتِعَةٌ', 'color': const Color(0xFF10B981)},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(tabs.length, (index) {
          final bool selected = _sectionIndex == index;
          final Color color = tabs[index]['color'] as Color;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ChoiceChip(
              selected: selected,
              showCheckmark: false,
              selectedColor: color,
              backgroundColor: Colors.white.withAlpha(240),
              side: BorderSide(color: color, width: 2.5),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              label: Text(
                tabs[index]['label'] as String,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : color,
                ),
              ),
              onSelected: (_) {
                ArcadeSoundFx.playPop();
                setState(() => _sectionIndex = index);
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentTabContent() {
    if (_sectionIndex == 1) return _buildLettersGrid();
    if (_sectionIndex == 2) return _buildStoriesView();
    return _buildGamesHub();
  }

  Widget _buildGamesHub() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int crossCount = constraints.maxWidth > 720 ? 3 : 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: constraints.maxWidth > 720 ? 1.35 : 1.15,
          ),
          itemCount: _gamesList.length,
          itemBuilder: (context, index) {
            final item = _gamesList[index];
            final Color color = item['color'] as Color;
            return GestureDetector(
              onTap: () {
                ArcadeSoundFx.playJump();
                setState(() {
                  _activeGameIndex = index;
                  _owlBubble = 'هَيَّا نَلْعَبُ ${item['title']}! انْطَلِقْ يَا بَطَلُ! 🚀';
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(248),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: color, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: color.withAlpha(80),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        item['badge'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(item['emoji'] as String, style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 4),
                    Text(
                      item['title'] as String,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      child: Text(
                        item['subtitle'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActiveArcadeGame(int index) {
    void onComplete(int starsWon, String victoryMsg) {
      _awardStars(starsWon, victoryMsg);
    }

    void onExit() {
      setState(() {
        _activeGameIndex = null;
        _owlBubble = '🎮 اخْتَرْ لُعْبَةً جَدِيدَةً لِتَجْمَعَ نُجُوماً أَكْثَرَ!';
      });
    }

    switch (index) {
      case 0:
        return _BalloonPopGame(onVictory: onComplete, onExit: onExit);
      case 1:
        return _FrogHopperGame(onVictory: onComplete, onExit: onExit);
      case 2:
        return _FruitCatcherGame(onVictory: onComplete, onExit: onExit);
      case 3:
        return _SpaceRocketGame(onVictory: onComplete, onExit: onExit);
      case 4:
        return _FishingHookGame(onVictory: onComplete, onExit: onExit);
      default:
        return _SkyPlaneGame(onVictory: onComplete, onExit: onExit);
    }
  }

  Widget _buildLettersGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 155,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemCount: _arabicLetters.length,
      itemBuilder: (context, index) {
        final item = _arabicLetters[index];
        final Color cardColor = Colors.primaries[index % Colors.primaries.length];
        return GestureDetector(
          onTap: () {
            ArcadeSoundFx.playCatch();
            _awardStars(2, 'أَحْسَنْتَ! حَرْفُ (${item['letter']}) — ${item['word']} ${item['emoji']} (+2 ⭐)');
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(248),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cardColor, width: 3.5),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item['letter']!,
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: cardColor),
                ),
                Text(item['emoji']!, style: const TextStyle(fontSize: 30)),
                Text(
                  item['word']!,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStoriesView() {
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: _miniStories.length,
      itemBuilder: (context, index) {
        final story = _miniStories[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(248),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFF10B981), width: 3.5),
          ),
          child: Row(
            children: [
              Text(story['emoji']!, style: const TextStyle(fontSize: 48)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story['title']!,
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      story['text']!,
                      style: const TextStyle(fontSize: 17, height: 1.5, color: Color(0xFF1E293B)),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 38),
                onPressed: () {
                  ArcadeSoundFx.playCatch();
                  _awardStars(5, 'رَائِعٌ! قَرَأْتَ القِصَّةَ بِنَجَاحٍ +5 نُجُومٍ! 📖⭐');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// شريط التقدم العلوي المشترك لكل لعبة
class _GameProgressHeader extends StatelessWidget {
  final String title;
  final int current;
  final int goal;
  final int score;
  final Color accent;

  const _GameProgressHeader({
    required this.title,
    required this.current,
    required this.goal,
    required this.score,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio = (current / goal).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(248),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent, width: 3),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 16,
                backgroundColor: accent.withAlpha(35),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$current / $goal',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: accent),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF59E0B), width: 2),
            ),
            child: Text(
              '🏅 $score',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF92400E)),
            ),
          ),
        ],
      ),
    );
  }
}

/// شاشة الاحتفال الكبرى ونهاية اللعبة
class _VictoryFinaleCard extends StatefulWidget {
  final String gameTitle;
  final int finalScore;
  final int bonusStars;
  final Color accent;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  const _VictoryFinaleCard({
    required this.gameTitle,
    required this.finalScore,
    required this.bonusStars,
    required this.accent,
    required this.onReplay,
    required this.onExit,
  });

  @override
  State<_VictoryFinaleCard> createState() => _VictoryFinaleCardState();
}

class _VictoryFinaleCardState extends State<_VictoryFinaleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final double bounce = math.sin(_anim.value * math.pi * 2).abs() * -14;
        return Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 640),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFFEF3C7), Color(0xFFECFDF5)],
              ),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: const Color(0xFFF59E0B), width: 5),
              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 20)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: Offset(0, bounce),
                  child: const Text('🎊🏆🎉🌟🎊', style: TextStyle(fontSize: 54)),
                ),
                const SizedBox(height: 8),
                Text(
                  'مَبْرُوكٌ يَا بَطَلُ! أَنْهَيْتَ ${widget.gameTitle}!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.accent),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFF59E0B), width: 2.5),
                  ),
                  child: Text(
                    'نِقَاطُكَ: ${widget.finalScore}  •  مُكَافَأَةُ الفَوْزِ: +${widget.bonusStars} ⭐',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        ArcadeSoundFx.playJump();
                        widget.onReplay();
                      },
                      icon: const Icon(Icons.replay_rounded, size: 24),
                      label: const Text('الْعَبْ مَرَّةً أُخْرَى 🔄', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: widget.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        ArcadeSoundFx.playPop();
                        widget.onExit();
                      },
                      icon: const Icon(Icons.videogame_asset_rounded, size: 24),
                      label: const Text('اخْتِيَارُ لُعْبَةٍ أُخْرَى 🎮', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 1. لعبة فرقعة البالونات الطائرة
class _BalloonPopGame extends StatefulWidget {
  final void Function(int stars, String msg) onVictory;
  final VoidCallback onExit;

  const _BalloonPopGame({required this.onVictory, required this.onExit});

  @override
  State<_BalloonPopGame> createState() => _BalloonPopGameState();
}

class _BalloonItem {
  int id;
  double x;
  double y;
  double speed;
  double phase;
  Color color;
  String word;
  String emoji;
  bool isGolden;

  _BalloonItem({
    required this.id,
    required this.x,
    required this.y,
    required this.speed,
    required this.phase,
    required this.color,
    required this.word,
    required this.emoji,
    this.isGolden = false,
  });
}

class _PopBurst {
  double x;
  double y;
  String label;
  int life;

  _PopBurst({required this.x, required this.y, required this.label, this.life = 18});
}

class _BalloonPopGameState extends State<_BalloonPopGame> {
  final math.Random _rng = math.Random();
  Timer? _timer;
  final List<_BalloonItem> _balloons = [];
  final List<_PopBurst> _bursts = [];
  int _nextId = 0;
  int _popped = 0;
  int _score = 0;
  bool _won = false;
  static const int _goal = 12;

  final List> _items = const [
    {'word': 'أَسَدٌ', 'emoji': '🦁'},
    {'word': 'نَجْمَةٌ', 'emoji': '⭐'},
    {'word': 'فَرَاشَةٌ', 'emoji': '🦋'},
    {'word': 'زَهْرَةٌ', 'emoji': '🌸'},
    {'word': 'قَمَرٌ', 'emoji': '🌙'},
    {'word': 'تُفَّاحَةٌ', 'emoji': '🍎'},
    {'word': 'عُصْفُورٌ', 'emoji': '🐦'},
    {'word': 'تَاجٌ', 'emoji': '👑'},
  ];

  final List<Color> _palette = const [
    Color(0xFFEC4899),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF97316),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
  ];

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  void _startLoop() {
    _balloons.clear();
    _bursts.clear();
    _popped = 0;
    _score = 0;
    _won = false;
    for (int i = 0; i < 4; i++) {
      _spawnBalloon(initialY: 0.4 + i * 0.22);
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _won) return;
      setState(() {
        if (_balloons.length < 6 && _rng.nextDouble() < 0.08) {
          _spawnBalloon();
        }
        for (final b in _balloons) {
          b.y -= b.speed;
          b.phase += 0.07;
        }
        _balloons.removeWhere((b) => b.y < -0.22);
        for (final p in _bursts) {
          p.life -= 1;
          p.y -= 0.004;
        }
        _bursts.removeWhere((p) => p.life <= 0);
      });
    });
  }

  void _spawnBalloon({double initialY = 1.12}) {
    final data = _items[_rng.nextInt(_items.length)];
    final bool golden = _rng.nextDouble() < 0.2;
    _balloons.add(
      _BalloonItem(
        id: _nextId++,
        x: 0.12 + _rng.nextDouble() * 0.76,
        y: initialY,
        speed: 0.006 + _rng.nextDouble() * 0.005,
        phase: _rng.nextDouble() * math.pi * 2,
        color: golden ? const Color(0xFFF59E0B) : _palette[_rng.nextInt(_palette.length)],
        word: golden ? 'نَجْمَةٌ ذَهَبِيَّةٌ' : data['word']!,
        emoji: golden ? '🌟' : data['emoji']!,
        isGolden: golden,
      ),
    );
  }

  void _popBalloon(_BalloonItem b) {
    if (_won) return;
    ArcadeSoundFx.playPop();
    setState(() {
      _balloons.removeWhere((item) => item.id == b.id);
      _bursts.add(_PopBurst(x: b.x, y: b.y, label: b.isGolden ? '💥 +20 🌟' : '💥 بُوم! +10'));
      _popped += 1;
      _score += b.isGolden ? 20 : 10;
      if (_popped >= _goal) {
        _won = true;
        _timer?.cancel();
        ArcadeSoundFx.playVictory();
        widget.onVictory(50, '🎊 مَبْرُوكٌ! فَرْقَعْتَ كُلَّ البَالُونَاتِ +50 نَجْمَةً!');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_won) {
      return _VictoryFinaleCard(
        gameTitle: 'لُعْبَةَ البَالُونَاتِ',
        finalScore: _score,
        bonusStars: 50,
        accent: const Color(0xFFEC4899),
        onReplay: () => setState(_startLoop),
        onExit: widget.onExit,
      );
    }

    return Column(
      children: [
        _GameProgressHeader(
          title: '🎈 فَرْقِعِ البَالُونَاتِ الطَّائِرَةَ!',
          current: _popped,
          goal: _goal,
          score: _score,
          accent: const Color(0xFFEC4899),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF38BDF8), Color(0xFFFDF2F8)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFEC4899), width: 4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // البالونات الطائرة
                      ..._balloons.map((b) {
                        final double sway = math.sin(b.phase) * 16;
                        final double left = (b.x * w - 52 + sway).clamp(6.0, w - 110);
                        final double top = b.y * h - 60;
                        return Positioned(
                          left: left,
                          top: top,
                          child: GestureDetector(
                            onTap: () => _popBalloon(b),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 104,
                                  height: 118,
                                  decoration: BoxDecoration(
                                    color: b.color,
                                    borderRadius: BorderRadius.circular(60),
                                    border: Border.all(
                                      color: b.isGolden ? const Color(0xFFFEF08A) : Colors.white,
                                      width: 3.5,
                                    ),
                                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(b.emoji, style: const TextStyle(fontSize: 30)),
                                      Text(
                                        b.word,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(width: 2.5, height: 22, color: b.color),
                              ],
                            ),
                          ),
                        );
                      }),

                      // انفجارات الفرقعة
                      ..._bursts.map((p) {
                        return Positioned(
                          left: (p.x * w - 50).clamp(8.0, w - 110),
                          top: (p.y * h - 20).clamp(8.0, h - 50),
                          child: Text(
                            p.label,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFBE185D),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 2. لعبة قفزة الضفدع المغامر (٥ صفوف من أوراق اللوتس المتحركة نحو التاج)
class _FrogHopperGame extends StatefulWidget {
  final void Function(int stars, String msg) onVictory;
  final VoidCallback onExit;

  const _FrogHopperGame({required this.onVictory, required this.onExit});

  @override
  State<_FrogHopperGame> createState() => _FrogHopperGameState();
}

class _FrogHopperGameState extends State<_FrogHopperGame>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _hopCtrl;

  // الصفوف: -1 = الضفة السفلى، 0..4 = أوراق اللوتس المتحركة، 5 = جزيرة التاج
  int _currentLane = -1;
  double _frogX = 0.5;
  int _score = 0;
  bool _won = false;
  String _statusEmoji = '🐸';

  final List<double> _padX = [0.2, 0.7, 0.35, 0.65, 0.5];
  final List<double> _padSpeed = [0.008, -0.010, 0.011, -0.012, 0.009];
  final List<String> _laneWords = ['زَهْرَةٌ 🌸', 'سَمَكَةٌ 🐟', 'بَطَّةٌ 🦆', 'فَرَاشَةٌ 🦋', 'نَجْمَةٌ ⭐'];

  @override
  void initState() {
    super.initState();
    _hopCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
    _startLoop();
  }

  void _startLoop() {
    _currentLane = -1;
    _frogX = 0.5;
    _score = 0;
    _won = false;
    _statusEmoji = '🐸';
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _won) return;
      setState(() {
        for (int i = 0; i < 5; i++) {
          _padX[i] += _padSpeed[i];
          if (_padX[i] > 0.85 || _padX[i] < 0.15) {
            _padSpeed[i] = -_padSpeed[i];
          }
        }
        if (_currentLane >= 0 && _currentLane < 5) {
          _frogX = _padX[_currentLane];
        }
      });
    });
  }

  void _jumpForward() {
    if (_won || _hopCtrl.isAnimating) return;
    final int nextLane = _currentLane + 1;
    _hopCtrl.forward(from: 0.0);

    if (nextLane >= 5) {
      // الوصول لجزيرة التاج
      ArcadeSoundFx.playVictory();
      setState(() {
        _currentLane = 5;
        _frogX = 0.5;
        _score += 40;
        _won = true;
        _timer?.cancel();
      });
      widget.onVictory(60, '👑 أَحْسَنْتَ! قَفَزَ الضِّفْدَعُ إِلَى جَزِيرَةِ التَّاجِ +60 نَجْمَةً!');
      return;
    }

    // التحقق من وجود ورقة اللوتس أمام الضفدع
    final double diff = (_frogX - _padX[nextLane]).abs();
    if (diff < 0.24) {
      ArcadeSoundFx.playJump();
      setState(() {
        _currentLane = nextLane;
        _frogX = _padX[nextLane];
        _score += 20;
        _statusEmoji = '🐸✨';
      });
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _statusEmoji = '🐸');
      });
    } else {
      // طرطشة ماء لطيفة والعودة لنفس الورقة للمحاولة
      ArcadeSoundFx.playSplash();
      setState(() {
        _statusEmoji = '💦🐸';
      });
      Future.delayed(const Duration(milliseconds: 360), () {
        if (mounted) setState(() => _statusEmoji = '🐸');
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hopCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_won) {
      return _VictoryFinaleCard(
        gameTitle: 'قَفْزَةَ الضِّفْدَعِ',
        finalScore: _score,
        bonusStars: 60,
        accent: const Color(0xFF10B981),
        onReplay: () => setState(_startLoop),
        onExit: widget.onExit,
      );
    }

    return Column(
      children: [
        _GameProgressHeader(
          title: '🐸 اضْغَطْ (اقْفِزْ!) عِنْدَمَا تَقْتَرِبُ وَرَقَةُ اللُّوتُسِ!',
          current: (_currentLane + 1).clamp(0, 5),
          goal: 5,
          score: _score,
          accent: const Color(0xFF10B981),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFEF08A), Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF4ADE80)],
                stops: [0.0, 0.2, 0.85, 1.0],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFF10B981), width: 4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;

                double laneY(int lane) {
                  if (lane == 5) return h * 0.06;
                  if (lane == -1) return h * 0.84;
                  return h * (0.68 - lane * 0.13);
                }

                return GestureDetector(
                  onTap: _jumpForward,
                  child: Stack(
                    children: [
                      // جزيرة التاج بالأعلى
                      Positioned(
                        top: 8,
                        left: w * 0.5 - 95,
                        child: Container(
                          width: 190,
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFFF59E0B), width: 3),
                          ),
                          child: const Text(
                            '🏝️ جَزِيرَةُ التَّاجِ 👑',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF92400E)),
                          ),
                        ),
                      ),

                      // أوراق اللوتس الخمس المتحركة
                      ...List.generate(5, (i) {
                        return Positioned(
                          left: (_padX[i] * w - 65).clamp(6.0, w - 136),
                          top: laneY(i),
                          child: Container(
                            width: 130,
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                            ),
                            child: Text(
                              '🪷 ${_laneWords[i]}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.5),
                            ),
                          ),
                        );
                      }),

                      // الضفدع القافز
                      AnimatedBuilder(
                        animation: _hopCtrl,
                        builder: (context, _) {
                          final double arc = math.sin(_hopCtrl.value * math.pi) * 34;
                          return Positioned(
                            left: (_frogX * w - 26).clamp(10.0, w - 60),
                            top: laneY(_currentLane) - 14 - arc,
                            child: Text(_statusEmoji, style: const TextStyle(fontSize: 46)),
                          );
                        },
                      ),

                      // زر القفز الكبير أسفل الشاشة
                      Positioned(
                        bottom: 10,
                        left: 18,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                          ),
                          onPressed: _jumpForward,
                          icon: const Icon(Icons.arrow_upward_rounded, size: 26),
                          label: const Text('اقْفِزْ! 🐸', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 3. لعبة سلة الفواكه المتساقطة
class _FruitCatcherGame extends StatefulWidget {
  final void Function(int stars, String msg) onVictory;
  final VoidCallback onExit;

  const _FruitCatcherGame({required this.onVictory, required this.onExit});

  @override
  State<_FruitCatcherGame> createState() => _FruitCatcherGameState();
}

class _FallingFruit {
  double x;
  double y;
  double speed;
  String emoji;
  String name;

  _FallingFruit({
    required this.x,
    required this.y,
    required this.speed,
    required this.emoji,
    required this.name,
  });
}

class _FruitCatcherGameState extends State<_FruitCatcherGame> {
  final math.Random _rng = math.Random();
  Timer? _timer;
  final List<_FallingFruit> _fruits = [];
  double _basketX = 0.5;
  int _caught = 0;
  int _score = 0;
  bool _won = false;
  String _catchFlash = '';
  static const int _goal = 10;

  final List> _types = const [
    {'emoji': '🍎', 'name': 'تُفَّاحَةٌ'},
    {'emoji': '🍌', 'name': 'مَوْزَةٌ'},
    {'emoji': '🍓', 'name': 'فَرَاوِلَةٌ'},
    {'emoji': '🍊', 'name': 'بُرْتُقَالَةٌ'},
    {'emoji': '🍉', 'name': 'بِطِّيخَةٌ'},
    {'emoji': '🍇', 'name': 'عِنَبٌ'},
  ];

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  void _startLoop() {
    _fruits.clear();
    _basketX = 0.5;
    _caught = 0;
    _score = 0;
    _won = false;
    _catchFlash = '';
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _won) return;
      setState(() {
        if (_fruits.length < 4 && _rng.nextDouble() < 0.06) {
          final f = _types[_rng.nextInt(_types.length)];
          _fruits.add(
            _FallingFruit(
              x: 0.12 + _rng.nextDouble() * 0.76,
              y: -0.08,
              speed: 0.009 + _rng.nextDouble() * 0.005,
              emoji: f['emoji']!,
              name: f['name']!,
            ),
          );
        }

        final List<_FallingFruit> toRemove = [];
        for (final fruit in _fruits) {
          fruit.y += fruit.speed;
          if (fruit.y >= 0.78 && fruit.y <= 0.92 && (fruit.x - _basketX).abs() < 0.15) {
            toRemove.add(fruit);
            ArcadeSoundFx.playCatch();
            _caught += 1;
            _score += 15;
            _catchFlash = '✨ ${fruit.name} +15';
            if (_caught >= _goal) {
              _won = true;
              _timer?.cancel();
              ArcadeSoundFx.playVictory();
              widget.onVictory(50, '🧺 رَائِعٌ! جَمَعْتَ كُلَّ الفَوَاكِهِ اللَّذِيذَةِ +50 نَجْمَةً!');
              break;
            }
          } else if (fruit.y > 1.05) {
            toRemove.add(fruit);
          }
        }
        _fruits.removeWhere((f) => toRemove.contains(f));
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_won) {
      return _VictoryFinaleCard(
        gameTitle: 'سَلَّةَ الفَوَاكِهِ',
        finalScore: _score,
        bonusStars: 50,
        accent: const Color(0xFFF59E0B),
        onReplay: () => setState(_startLoop),
        onExit: widget.onExit,
      );
    }

    return Column(
      children: [
        _GameProgressHeader(
          title: '🧺 اسْحَبِ السَّلَّةَ لِتَلْتَقِطَ الفَوَاكِهَ!',
          current: _caught,
          goal: _goal,
          score: _score,
          accent: const Color(0xFFF59E0B),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFDCFCE7), Color(0xFF86EFAC)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFF16A34A), width: 4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _basketX = (_basketX + details.delta.dx / w).clamp(0.1, 0.9);
                    });
                  },
                  onTapDown: (details) {
                    setState(() {
                      _basketX = (details.localPosition.dx / w).clamp(0.1, 0.9);
                    });
                  },
                  child: Stack(
                    children: [
                      // الفواكه المتساقطة
                      ..._fruits.map((f) {
                        return Positioned(
                          left: (f.x * w - 42).clamp(6.0, w - 90),
                          top: f.y * h,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(240),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF16A34A), width: 2.5),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(f.emoji, style: const TextStyle(fontSize: 32)),
                                Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      }),

                      // السلة المتحركة بالأسفل
                      Positioned(
                        left: (_basketX * w - 65).clamp(8.0, w - 138),
                        bottom: 10,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_catchFlash.isNotEmpty)
                              Text(
                                _catchFlash,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF15803D)),
                              ),
                            Container(
                              width: 130,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: const Text(
                                '🧺 اسْحَبْنِي',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 4. لعبة صاروخ الفضاء والليزر النجمي
class _SpaceRocketGame extends StatefulWidget {
  final void Function(int stars, String msg) onVictory;
  final VoidCallback onExit;

  const _SpaceRocketGame({required this.onVictory, required this.onExit});

  @override
  State<_SpaceRocketGame> createState() => _SpaceRocketGameState();
}

class _SpaceTarget {
  double x;
  double y;
  double vx;
  String emoji;
  String label;

  _SpaceTarget({required this.x, required this.y, required this.vx, required this.emoji, required this.label});
}

class _LaserBolt {
  double x;
  double y;
  _LaserBolt({required this.x, required this.y});
}

class _SpaceRocketGameState extends State<_SpaceRocketGame> {
  final math.Random _rng = math.Random();
  Timer? _timer;
  final List<_SpaceTarget> _targets = [];
  final List<_LaserBolt> _lasers = [];
  final List<_PopBurst> _explosions = [];
  double _rocketX = 0.5;
  int _blasted = 0;
  int _score = 0;
  bool _won = false;
  static const int _goal = 10;

  final List> _spaceItems = const [
    {'emoji': '🪐', 'label': 'زُحَلُ'},
    {'emoji': '🌙', 'label': 'القَمَرُ'},
    {'emoji': '⭐', 'label': 'نَجْمٌ'},
    {'emoji': '☄️', 'label': 'مُذَنَّبٌ'},
    {'emoji': '🛸', 'label': 'مَرْكَبَةٌ'},
  ];

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  void _startLoop() {
    _targets.clear();
    _lasers.clear();
    _explosions.clear();
    _rocketX = 0.5;
    _blasted = 0;
    _score = 0;
    _won = false;

    for (int i = 0; i < 4; i++) {
      _spawnTarget(yPos: 0.1 + i * 0.11);
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _won) return;
      setState(() {
        if (_targets.length < 5 && _rng.nextDouble() < 0.05) {
          _spawnTarget(yPos: 0.08 + _rng.nextDouble() * 0.35);
        }
        for (final t in _targets) {
          t.x += t.vx;
          if (t.x > 0.88 || t.x < 0.12) t.vx = -t.vx;
        }
        for (final l in _lasers) {
          l.y -= 0.032;
        }

        final List<_LaserBolt> hitLasers = [];
        final List<_SpaceTarget> hitTargets = [];

        for (final l in _lasers) {
          for (final t in _targets) {
            if ((l.x - t.x).abs() < 0.11 && (l.y - t.y).abs() < 0.10) {
              hitLasers.add(l);
              hitTargets.add(t);
              ArcadeSoundFx.playPop();
              _explosions.add(_PopBurst(x: t.x, y: t.y, label: '💥🌟 +15'));
              _blasted += 1;
              _score += 15;
              if (_blasted >= _goal) {
                _won = true;
                _timer?.cancel();
                ArcadeSoundFx.playVictory();
                widget.onVictory(55, '🚀 أَبْدَعْتَ يَا رَائِدَ الفَضَاءِ! +55 نَجْمَةً!');
              }
              break;
            }
          }
        }

        _lasers.removeWhere((l) => hitLasers.contains(l) || l.y < -0.05);
        _targets.removeWhere((t) => hitTargets.contains(t));
        for (final e in _explosions) {
          e.life -= 1;
        }
        _explosions.removeWhere((e) => e.life <= 0);
      });
    });
  }

  void _spawnTarget({required double yPos}) {
    final item = _spaceItems[_rng.nextInt(_spaceItems.length)];
    final double dir = _rng.nextBool() ? 1 : -1;
    _targets.add(
      _SpaceTarget(
        x: 0.2 + _rng.nextDouble() * 0.6,
        y: yPos,
        vx: dir * (0.005 + _rng.nextDouble() * 0.005),
        emoji: item['emoji']!,
        label: item['label']!,
      ),
    );
  }

  void _fireAt(double normX) {
    if (_won) return;
    ArcadeSoundFx.playLaser();
    setState(() {
      _rocketX = normX.clamp(0.1, 0.9);
      _lasers.add(_LaserBolt(x: _rocketX, y: 0.78));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_won) {
      return _VictoryFinaleCard(
        gameTitle: 'صَارُوخَ الفَضَاءِ',
        finalScore: _score,
        bonusStars: 55,
        accent: const Color(0xFF7C3AED),
        onReplay: () => setState(_startLoop),
        onExit: widget.onExit,
      );
    }

    return Column(
      children: [
        _GameProgressHeader(
          title: '🚀 المَسِ الكَوَاكِبَ لإِطْلَاقِ اللَّيْزَرِ النَّجْمِيِّ!',
          current: _blasted,
          goal: _goal,
          score: _score,
          accent: const Color(0xFF7C3AED),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0F172A), Color(0xFF312E81)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFA78BFA), width: 4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _fireAt(d.localPosition.dx / w),
                  child: Stack(
                    children: [
                      // الكواكب والأهداف
                      ..._targets.map((t) {
                        return Positioned(
                          left: (t.x * w - 45).clamp(6.0, w - 95),
                          top: t.y * h,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: const Color(0xFFA78BFA), width: 2.5),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(t.emoji, style: const TextStyle(fontSize: 34)),
                                Text(
                                  t.label,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      // أشعة الليزر
                      ..._lasers.map((l) {
                        return Positioned(
                          left: l.x * w - 12,
                          top: l.y * h,
                          child: const Text('⚡', style: TextStyle(fontSize: 28)),
                        );
                      }),

                      // الانفجارات
                      ..._explosions.map((e) {
                        return Positioned(
                          left: (e.x * w - 45).clamp(8.0, w - 100),
                          top: e.y * h,
                          child: Text(
                            e.label,
                            style: const TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.bold, fontSize: 22),
                          ),
                        );
                      }),

                      // الصاروخ بالأسفل
                      Positioned(
                        left: (_rocketX * w - 26).clamp(10.0, w - 60),
                        bottom: 10,
                        child: const Text('🚀🔥', style: TextStyle(fontSize: 46)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 5. لعبة صيد الأسماك السريعة بالصنارة
class _FishingHookGame extends StatefulWidget {
  final void Function(int stars, String msg) onVictory;
  final VoidCallback onExit;

  const _FishingHookGame({required this.onVictory, required this.onExit});

  @override
  State<_FishingHookGame> createState() => _FishingHookGameState();
}

class _SeaCreature {
  double x;
  double y;
  double vx;
  String emoji;
  String name;

  _SeaCreature({required this.x, required this.y, required this.vx, required this.emoji, required this.name});
}

class _FishingHookGameState extends State<_FishingHookGame> {
  final math.Random _rng = math.Random();
  Timer? _timer;
  final List<_SeaCreature> _fishList = [];
  double _boatX = 0.5;
  double _hookDepth = 0.0; // 0.0 .. 0.72
  bool _dropping = false;
  bool _reeling = false;
  String? _hookedEmoji;
  int _caught = 0;
  int _score = 0;
  bool _won = false;
  static const int _goal = 8;

  final List> _seaTypes = const [
    {'emoji': '🐠', 'name': 'ذَهَبِيَّةٌ'},
    {'emoji': '🐟', 'name': 'سَمَكَةٌ'},
    {'emoji': '🐬', 'name': 'دُلْفِينٌ'},
    {'emoji': '🐙', 'name': 'أُخْطُبُوطٌ'},
    {'emoji': '🐢', 'name': 'سُلَحْفَاةٌ'},
  ];

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  void _startLoop() {
    _fishList.clear();
    _boatX = 0.5;
    _hookDepth = 0.0;
    _dropping = false;
    _reeling = false;
    _hookedEmoji = null;
    _caught = 0;
    _score = 0;
    _won = false;

    for (int i = 0; i < 5; i++) {
      _spawnFish(depth: 0.30 + i * 0.11);
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _won) return;
      setState(() {
        for (final f in _fishList) {
          f.x += f.vx;
          if (f.x > 0.9 || f.x < 0.1) f.vx = -f.vx;
        }

        if (_dropping) {
          _hookDepth += 0.025;
          final double hookY = 0.20 + _hookDepth;
          for (final f in _fishList) {
            if ((f.x - _boatX).abs() < 0.11 && (f.y - hookY).abs() < 0.08) {
              _dropping = false;
              _reeling = true;
              _hookedEmoji = f.emoji;
              ArcadeSoundFx.playCatch();
              _fishList.remove(f);
              _spawnFish(depth: f.y);
              break;
            }
          }
          if (_hookDepth >= 0.68) {
            _dropping = false;
            _reeling = true;
          }
        } else if (_reeling) {
          _hookDepth -= 0.03;
          if (_hookDepth <= 0.0) {
            _hookDepth = 0.0;
            _reeling = false;
            if (_hookedEmoji != null) {
              _hookedEmoji = null;
              _caught += 1;
              _score += 20;
              if (_caught >= _goal) {
                _won = true;
                _timer?.cancel();
                ArcadeSoundFx.playVictory();
                widget.onVictory(50, '🎣 مُمْتَازٌ يَا صَيَّادُ! اصْطَدْتَ كُلَّ الأَسْمَاكِ +50 نَجْمَةً!');
              }
            }
          }
        }
      });
    });
  }

  void _spawnFish({required double depth}) {
    final item = _seaTypes[_rng.nextInt(_seaTypes.length)];
    final double dir = _rng.nextBool() ? 1 : -1;
    _fishList.add(
      _SeaCreature(
        x: 0.15 + _rng.nextDouble() * 0.7,
        y: depth,
        vx: dir * (0.005 + _rng.nextDouble() * 0.006),
        emoji: item['emoji']!,
        name: item['name']!,
      ),
    );
  }

  void _castHook(double normX) {
    if (_won || _dropping || _reeling) return;
    ArcadeSoundFx.playSplash();
    setState(() {
      _boatX = normX.clamp(0.12, 0.88);
      _dropping = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_won) {
      return _VictoryFinaleCard(
        gameTitle: 'صَيْدَ الأَسْمَاكِ',
        finalScore: _score,
        bonusStars: 50,
        accent: const Color(0xFF0284C7),
        onReplay: () => setState(_startLoop),
        onExit: widget.onExit,
      );
    }

    return Column(
      children: [
        _GameProgressHeader(
          title: '🎣 المَسِ البَحْرَ لإِنْزَالِ الصِّنَّارَةِ وَاصْطِيَادِ السَّمَكِ!',
          current: _caught,
          goal: _goal,
          score: _score,
          accent: const Color(0xFF0284C7),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFBAE6FD), Color(0xFF0EA5E9), Color(0xFF0369A1)],
                stops: [0.0, 0.22, 1.0],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _castHook(d.localPosition.dx / w),
                  child: Stack(
                    children: [
                      // القارب والصنارة
                      Positioned(
                        left: _boatX * w - 28,
                        top: h * 0.08,
                        child: Column(
                          children: [
                            const Text('🚤', style: TextStyle(fontSize: 42)),
                            Container(
                              width: 3,
                              height: 16 + (_hookDepth * h),
                              color: Colors.white,
                            ),
                            Text(
                              _hookedEmoji != null ? '🪝$_hookedEmoji' : '🪝',
                              style: const TextStyle(fontSize: 26),
                            ),
                          ],
                        ),
                      ),

                      // الأسماك السابحة
                      ..._fishList.map((f) {
                        return Positioned(
                          left: (f.x * w - 45).clamp(6.0, w - 95),
                          top: f.y * h,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(235),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0xFF0284C7), width: 2.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(f.emoji, style: const TextStyle(fontSize: 28)),
                                const SizedBox(width: 4),
                                Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 6. لعبة طائرة السحاب والنجوم الذهبية
class _SkyPlaneGame extends StatefulWidget {
  final void Function(int stars, String msg) onVictory;
  final VoidCallback onExit;

  const _SkyPlaneGame({required this.onVictory, required this.onExit});

  @override
  State<_SkyPlaneGame> createState() => _SkyPlaneGameState();
}

class _SkyItem {
  double x;
  double y;
  String emoji;
  String label;

  _SkyItem({required this.x, required this.y, required this.emoji, required this.label});
}

class _SkyPlaneGameState extends State<_SkyPlaneGame> {
  final math.Random _rng = math.Random();
  Timer? _timer;
  final List<_SkyItem> _items = [];
  double _planeY = 0.45;
  double _velY = 0.0;
  int _collected = 0;
  int _score = 0;
  bool _won = false;
  static const int _goal = 10;

  final List> _skyTypes = const [
    {'emoji': '🌟', 'label': 'نَجْمَةٌ'},
    {'emoji': '🌈', 'label': 'قَوْسُ قُزَحَ'},
    {'emoji': '💎', 'label': 'جَوْهَرَةٌ'},
    {'emoji': '👑', 'label': 'تَاجٌ'},
  ];

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  void _startLoop() {
    _items.clear();
    _planeY = 0.45;
    _velY = 0.0;
    _collected = 0;
    _score = 0;
    _won = false;

    for (int i = 0; i < 3; i++) {
      _spawnItem(startX: 0.55 + i * 0.25);
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _won) return;
      setState(() {
        _velY += 0.0014;
        _planeY = (_planeY + _velY).clamp(0.06, 0.84);
        if (_planeY >= 0.84 || _planeY <= 0.06) {
          _velY = 0.0;
        }

        if (_items.length < 4 && _rng.nextDouble() < 0.05) {
          _spawnItem(startX: 1.08);
        }

        final List<_SkyItem> collectedList = [];
        for (final item in _items) {
          item.x -= 0.011;
          if ((item.x - 0.22).abs() < 0.11 && (item.y - _planeY).abs() < 0.13) {
            collectedList.add(item);
            ArcadeSoundFx.playCatch();
            _collected += 1;
            _score += 15;
            if (_collected >= _goal) {
              _won = true;
              _timer?.cancel();
              ArcadeSoundFx.playVictory();
              widget.onVictory(50, '✈️ طَيَّارٌ مَاهِرٌ! جَمَعْتَ كُلَّ النُّجُومِ +50 نَجْمَةً!');
              break;
            }
          }
        }
        _items.removeWhere((it) => collectedList.contains(it) || it.x < -0.15);
      });
    });
  }

  void _spawnItem({required double startX}) {
    final data = _skyTypes[_rng.nextInt(_skyTypes.length)];
    _items.add(
      _SkyItem(
        x: startX,
        y: 0.14 + _rng.nextDouble() * 0.65,
        emoji: data['emoji']!,
        label: data['label']!,
      ),
    );
  }

  void _boostPlane() {
    if (_won) return;
    ArcadeSoundFx.playJump();
    setState(() {
      _velY = -0.026;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_won) {
      return _VictoryFinaleCard(
        gameTitle: 'طَائِرَةَ السَّحَابِ',
        finalScore: _score,
        bonusStars: 50,
        accent: const Color(0xFF0EA5E9),
        onReplay: () => setState(_startLoop),
        onExit: widget.onExit,
      );
    }

    return Column(
      children: [
        _GameProgressHeader(
          title: '✈️ المَسِ الشَّاشَةَ لِتَحْلِيقِ الطَّائِرَةِ نَحْوَ النُّجُومِ!',
          current: _collected,
          goal: _goal,
          score: _score,
          accent: const Color(0xFF0EA5E9),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0284C7), Color(0xFFBAE6FD)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _boostPlane,
                  child: Stack(
                    children: [
                      // النجوم والغيوم القادمة
                      ..._items.map((item) {
                        return Positioned(
                          left: item.x * w - 40,
                          top: item.y * h,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(240),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0xFF0284C7), width: 2.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(item.emoji, style: const TextStyle(fontSize: 28)),
                                const SizedBox(width: 4),
                                Text(item.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          ),
                        );
                      }),

                      // الطائرة
                      Positioned(
                        left: w * 0.16,
                        top: _planeY * h,
                        child: const Text('✈️💨', style: TextStyle(fontSize: 48)),
                      ),

                      // زر التحليق
                      Positioned(
                        bottom: 12,
                        right: 16,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                          ),
                          onPressed: _boostPlane,
                          icon: const Icon(Icons.flight_takeoff_rounded, size: 24),
                          label: const Text('حَلِّقْ أَعْلَى! ⬆️', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// رسام الخلفية الطبيعية المتحركة (سماء، شمس، غيوم، وتلال خضراء)
class _AnimatedForestLandscapePainter extends CustomPainter {
  final double progress;
  final List<Color> skyColors;
  final Color hillColor;

  _AnimatedForestLandscapePainter({
    required this.progress,
    required this.skyColors,
    required this.hillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: skyColors,
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // الشمس المشرقة
    final Paint sunPaint = Paint()..color = const Color(0xFFFACC15).withAlpha(220);
    canvas.drawCircle(Offset(size.width * 0.14, size.height * 0.16), 44, sunPaint);

    // الغيوم المتحركة
    final Paint cloudPaint = Paint()..color = Colors.white.withAlpha(210);
    for (int i = 0; i < 3; i++) {
      final double cx = ((progress + i * 0.34) % 1.2 - 0.1) * size.width;
      final double cy = size.height * (0.14 + i * 0.08);
      canvas.drawCircle(Offset(cx, cy), 26, cloudPaint);
      canvas.drawCircle(Offset(cx + 24, cy - 6), 32, cloudPaint);
      canvas.drawCircle(Offset(cx + 50, cy), 25, cloudPaint);
    }

    // التلال الخضراء
    final Path hillPath = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.72, size.width * 0.55, size.height * 0.83)
      ..quadraticBezierTo(size.width * 0.82, size.height * 0.91, size.width, size.height * 0.79)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(hillPath, Paint()..color = hillColor.withAlpha(200));
  }

  @override
  bool shouldRepaint(covariant _AnimatedForestLandscapePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
