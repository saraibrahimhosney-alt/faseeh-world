import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const FaseehWorldApp());
}

/// مدير النجوم والمكافآت على مستوى التطبيق
class StarsNotifier extends ValueNotifier<int> {
  StarsNotifier() : super(10);
  void addStars(int count) => value += count;
}

final StarsNotifier globalStars = StarsNotifier();

class FaseehWorldApp extends StatelessWidget {
  const FaseehWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'عالم فصيح',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          brightness: Brightness.light,
        ),
        fontFamily: 'sans-serif',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

/// مولد المؤثرات الصوتية الحية في الذاكرة دون الحاجة لملفات صوت خارجية
class ArcadeSoundFx {
  static final AudioPlayer _player = AudioPlayer();

  static Uint8List _buildToneWav({
    required double frequency,
    required int durationMs,
    double volume = 0.35,
  }) {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * durationMs / 1000).round();
    final int dataSize = numSamples * 2;
    final ByteData buffer = ByteData(44 + dataSize);

    // RIFF header
    buffer.setUint32(0, 0x52494646, Endian.big); // "RIFF"
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    buffer.setUint32(8, 0x57415645, Endian.big); // "WAVE"

    // fmt chunk
    buffer.setUint32(12, 0x666d7420, Endian.big); // "fmt "
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);

    // data chunk
    buffer.setUint32(36, 0x64617461, Endian.big); // "data"
    buffer.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double envelope = 1.0 - (i / numSamples);
      final double sample =
          sin(2 * pi * frequency * t) * volume * envelope * 32767;
      buffer.setInt16(44 + i * 2, sample.round().clamp(-32768, 32767), Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static Future<void> playSuccess() async {
    try {
      await _player.stop();
      await _player.play(BytesSource(_buildToneWav(frequency: 784, durationMs: 160)));
    } catch (_) {}
  }

  static Future<void> playWrong() async {
    try {
      await _player.stop();
      await _player.play(BytesSource(_buildToneWav(frequency: 220, durationMs: 220)));
    } catch (_) {}
  }

  static Future<void> playJump() async {
    try {
      await _player.stop();
      await _player.play(BytesSource(_buildToneWav(frequency: 520, durationMs: 100, volume: 0.25)));
    } catch (_) {}
  }

  static Future<void> playWin() async {
    try {
      const notes = [523.25, 659.25, 783.99, 1046.50];
      for (final f in notes) {
        await _player.stop();
        await _player.play(BytesSource(_buildToneWav(frequency: f, durationMs: 130)));
        await Future.delayed(const Duration(milliseconds: 120));
      }
    } catch (_) {}
  }
}

/// نموذج السؤال التعليمي المشكول
class ArabicQuestion {
  final String prompt;
  final String category;
  final List<String> options;
  final int correctIndex;

  const ArabicQuestion({
    required this.prompt,
    required this.category,
    required this.options,
    required this.correctIndex,
  });

  String get correctAnswer => options[correctIndex];
}

class ArabicQuestionBank {
  static final Random _rng = Random();

  static const List<ArabicQuestion> questions = [
    ArabicQuestion(
      category: 'المُفْرَدَاتُ',
      prompt: 'مَا مَعْنَى كَلِمَةِ «سَعِيدٌ»؟',
      options: ['مَسْرُورٌ', 'حَزِينٌ', 'غَاضِبٌ'],
      correctIndex: 0,
    ),
    ArabicQuestion(
      category: 'المُفْرَدَاتُ',
      prompt: 'مَا مَعْنَى كَلِمَةِ «ذَكِيٌّ»؟',
      options: ['كَسُولٌ', 'فَطِنٌ', 'بَطِيءٌ'],
      correctIndex: 1,
    ),
    ArabicQuestion(
      category: 'المُفْرَدَاتُ',
      prompt: 'مَا مَعْنَى كَلِمَةِ «جَمِيلٌ»؟',
      options: ['قَبِيحٌ', 'صَغِيرٌ', 'رَائِعٌ'],
      correctIndex: 2,
    ),
    ArabicQuestion(
      category: 'الأَضْدَادُ',
      prompt: 'مَا ضِدُّ كَلِمَةِ «كَبِيرٌ»؟',
      options: ['صَغِيرٌ', 'طَوِيلٌ', 'قَوِيٌّ'],
      correctIndex: 0,
    ),
    ArabicQuestion(
      category: 'الأَضْدَادُ',
      prompt: 'مَا ضِدُّ كَلِمَةِ «النُّورُ»؟',
      options: ['الشَّمْسُ', 'الظَّلَامُ', 'القَمَرُ'],
      correctIndex: 1,
    ),
    ArabicQuestion(
      category: 'الأَضْدَادُ',
      prompt: 'مَا ضِدُّ كَلِمَةِ «سَرِيعٌ»؟',
      options: ['نَشِيطٌ', 'خَفِيفٌ', 'بَطِيءٌ'],
      correctIndex: 2,
    ),
    ArabicQuestion(
      category: 'الأَضْدَادُ',
      prompt: 'مَا ضِدُّ كَلِمَةِ «سَاخِنٌ»؟',
      options: ['بَارِدٌ', 'دَافِئٌ', 'حَارٌّ'],
      correctIndex: 0,
    ),
    ArabicQuestion(
      category: 'المُفْرَدُ وَالجَمْعُ',
      prompt: 'مَا جَمْعُ كَلِمَةِ «كِتَابٌ»؟',
      options: ['مَكَاتِبُ', 'كُتُبٌ', 'كَاتِبُونَ'],
      correctIndex: 1,
    ),
    ArabicQuestion(
      category: 'المُفْرَدُ وَالجَمْعُ',
      prompt: 'مَا جَمْعُ كَلِمَةِ «قَلَمٌ»؟',
      options: ['قُلُوبٌ', 'أَقْوَالٌ', 'أَقْلَامٌ'],
      correctIndex: 2,
    ),
    ArabicQuestion(
      category: 'المُفْرَدُ وَالجَمْعُ',
      prompt: 'مَا جَمْعُ كَلِمَةِ «نَجْمٌ»؟',
      options: ['نُجُومٌ', 'مَنَاجِمُ', 'نَجْمَتَانِ'],
      correctIndex: 0,
    ),
    ArabicQuestion(
      category: 'المُفْرَدُ وَالجَمْعُ',
      prompt: 'مَا مُفْرَدُ كَلِمَةِ «أَشْجَارٌ»؟',
      options: ['شَجَرَتَانِ', 'شَجَرَةٌ', 'شُجَيْرَاتٌ'],
      correctIndex: 1,
    ),
    ArabicQuestion(
      category: 'المُفْرَدُ وَالجَمْعُ',
      prompt: 'مَا مُفْرَدُ كَلِمَةِ «عَصَافِيرُ»؟',
      options: ['عَاصِفَةٌ', 'عُصْفُورَانِ', 'عُصْفُورٌ'],
      correctIndex: 2,
    ),
  ];

  static ArabicQuestion nextQuestion([ArabicQuestion? exclude]) {
    if (questions.length <= 1) return questions.first;
    ArabicQuestion q;
    do {
      q = questions[_rng.nextInt(questions.length)];
    } while (q == exclude);
    return q;
  }
}

/// الشاشة الرئيسية لتطبيق عالم فصيح
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.auto_stories, size: 28, color: Colors.amberAccent),
            SizedBox(width: 10),
            Text(
              'عَالَمُ فَصِيحٍ',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: globalStars,
            builder: (context, stars, _) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.deepOrange, size: 22),
                    const SizedBox(width: 6),
                    Text(
                      '$stars',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة الترحيب
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x331E88E5),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مَرْحَبًا بِكَ يَا بَطَلُ فِي عَالَمِ فَصِيحٍ! 🌟',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'الْعَبْ، وَاقْرَأْ، وَتَعَلَّمِ اللُّغَةَ العَرَبِيَّةَ الفُصْحَى بِمَرَحٍ وَذَكَاءٍ!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // بطاقة مدينة الألعاب البارزة
            _SectionCard(
              title: 'مَدِينَةُ الأَلْعَابِ الحَرَكِيَّةِ 🎮',
              subtitle: '٦ أَلْعَابٍ تَفَاعُلِيَّةٍ مُمْتِعَةٍ لِتَنْمِيَةِ المُفْرَدَاتِ وَالأَضْدَادِ',
              icon: Icons.videogame_asset_rounded,
              colors: const [Color(0xFFFF7043), Color(0xFFFFA726)],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Directionality(
                      textDirection: TextDirection.rtl,
                      child: GameCityScreen(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // شبكة الأقسام التعليمية
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                _MiniSectionCard(
                  title: 'القِصَصُ المُصَوَّرَةُ',
                  subtitle: 'قِصَصٌ تَفَاعُلِيَّةٌ مَشْكُولَةٌ',
                  icon: Icons.menu_book_rounded,
                  color: const Color(0xFF8E24AA),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Directionality(
                          textDirection: TextDirection.rtl,
                          child: InteractiveStoriesScreen(),
                        ),
                      ),
                    );
                  },
                ),
                _MiniSectionCard(
                  title: 'قِسْمُ التِّلَاوَةِ',
                  subtitle: 'تِلَاوَاتٌ عَطِرَةٌ لِلْأَطْفَالِ',
                  icon: Icons.mosque_rounded,
                  color: const Color(0xFF00897B),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Directionality(
                          textDirection: TextDirection.rtl,
                          child: PlaylistWebViewScreen(
                            title: 'قِسْمُ التِّلَاوَةِ',
                            playlistUrl:
                                'https://www.youtube.com/embed/videoseries?list=PLAlCUgIGlphRU9Qc1IbmubwpYzyckh_ol',
                          ),
                        ),
                      ),
                    );
                  },
                ),
                _MiniSectionCard(
                  title: 'قِسْمُ التَّفْسِيرِ',
                  subtitle: 'فَهْمُ مَعَانِي القُرْآنِ الكَرِيمِ',
                  icon: Icons.lightbulb_rounded,
                  color: const Color(0xFF3949AB),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Directionality(
                          textDirection: TextDirection.rtl,
                          child: PlaylistWebViewScreen(
                            title: 'قِسْمُ التَّفْسِيرِ',
                            playlistUrl:
                                'https://www.youtube.com/embed/videoseries?list=PLdddiW8jFqWs',
                          ),
                        ),
                      ),
                    );
                  },
                ),
                _MiniSectionCard(
                  title: 'الأَنَاشِيدُ التَّعْلِيمِيَّةُ',
                  subtitle: 'أَنَاشِيدُ الحُرُوفِ وَالكَلِمَاتِ',
                  icon: Icons.music_note_rounded,
                  color: const Color(0xFFD81B60),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Directionality(
                          textDirection: TextDirection.rtl,
                          child: PlaylistWebViewScreen(
                            title: 'الأَنَاشِيدُ التَّعْلِيمِيَّةُ',
                            playlistUrl:
                                'https://www.youtube.com/results?search_query=%D8%A3%D9%86%D8%A7%D8%B4%D9%8A%D8%AF+%D8%A7%D9%84%D9%84%D8%BA%D8%A9+%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A%D8%A9+%D9%84%D9%84%D8%A3%D8%B7%D9%81%D8%A7%D9%84',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33FF7043),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: Colors.white, size: 42),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _MiniSectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MiniSectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withAlpha(70), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withAlpha(35),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاشة عرض قوائم اليوتيوب عبر WebView
class PlaylistWebViewScreen extends StatefulWidget {
  final String title;
  final String playlistUrl;

  const PlaylistWebViewScreen({
    super.key,
    required this.title,
    required this.playlistUrl,
  });

  @override
  State<PlaylistWebViewScreen> createState() => _PlaylistWebViewScreenState();
}

class _PlaylistWebViewScreenState extends State<PlaylistWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.playlistUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

/// شاشة القصص المصورة التفاعلية
class InteractiveStoriesScreen extends StatefulWidget {
  const InteractiveStoriesScreen({super.key});

  @override
  State<InteractiveStoriesScreen> createState() =>
      _InteractiveStoriesScreenState();
}

class _InteractiveStoriesScreenState extends State<InteractiveStoriesScreen> {
  int _storyIndex = 0;
  bool _answered = false;

  final List> _stories = [
    {
      'title': 'الأَرْنَبُ الذَّكِيُّ وَالسُّلَحْفَاةُ',
      'emoji': '🐇🐢',
      'text':
          'فِي غَابَةٍ خَضْرَاءَ جَمِيلَةٍ، تَسَابَقَ الأَرْنَبُ السَّرِيعُ وَالسُّلَحْفَاةُ الصَّبُورَةُ. '
          'سَارَتِ السُّلَحْفَاةُ بِجِدٍّ وَنَشَاطٍ دُونَ تَوَقُّفٍ، بَيْنَمَا غَرَّ الأَرْنَبَ سُرْعَتُهُ فَنَامَ تَحْتَ الشَّجَرَةِ، '
          'فَفَازَتِ السُّلَحْفَاةُ فِي النِّهَايَةِ بِنَشَاطِهَا وَإِصْرَارِهَا.',
      'question': 'لِمَاذَا فَازَتِ السُّلَحْفَاةُ فِي السِّبَاقِ؟',
      'options': ['لِأَنَّهَا نَامَتْ', 'لِأَنَّهَا سَارَتْ بِجِدٍّ دُونَ تَوَقُّفٍ', 'لِأَنَّهَا طَارَتْ'],
      'correct': 1,
    },
    {
      'title': 'النَّمْلَةُ النَّشِيطَةُ',
      'emoji': '🐜🌾',
      'text':
          'كَانَتِ النَّمْلَةُ الصَّغِيرَةُ تَجْمَعُ حُبُوبَ القَمْحِ طَوَالَ الصَّيْفِ وَتَخْزِنُهَا فِي بَيْتِهَا الدَّافِئِ. '
          'وَعِنْدَمَا جَاءَ الشِّتَاءُ البَارِدُ وَهَطَلَتِ الأَمْطَارُ، وَجَدَتِ النَّمْلَةُ طَعَامًا وَفِيرًا لَهَا وَلِأُسْرَتِهَا.',
      'question': 'مَتَى كَانَتِ النَّمْلَةُ تَجْمَعُ الطَّعَامَ؟',
      'options': ['فِي الصَّيْفِ', 'فِي الشِّتَاءِ', 'فِي اللَّيْلِ فَقَطْ'],
      'correct': 0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final story = _stories[_storyIndex];
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7FF),
      appBar: AppBar(
        title: const Text('القِصَصُ المُصَوَّرَةُ التَّفَاعُلِيَّةُ'),
        backgroundColor: const Color(0xFF8E24AA),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A8E24AA), blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  Text(story['emoji'], style: const TextStyle(fontSize: 54)),
                  const SizedBox(height: 8),
                  Text(
                    story['title'],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6A1B9A),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    story['text'],
                    style: const TextStyle(fontSize: 18, height: 1.7),
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              story['question'],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...List.generate(3, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E24AA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    if (i == story['correct']) {
                      ArcadeSoundFx.playWin();
                      if (!_answered) {
                        globalStars.addStars(5);
                        setState(() => _answered = true);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('أَحْسَنْتَ! إِجَابَةٌ صَحِيحَةٌ (+٥ نُجُومٍ) 🌟'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ArcadeSoundFx.playWrong();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('حَاوِلْ مَرَّةً أُخْرَى يَا بَطَلُ!'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                  child: Text(
                    story['options'][i],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _storyIndex = (_storyIndex + 1) % _stories.length;
                  _answered = false;
                });
              },
              icon: const Icon(Icons.swap_horiz),
              label: const Text('القِصَّةُ التَّالِيَةُ', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

/// مدينة الألعاب - تحتوي على الألعاب الحركية الست
class GameCityScreen extends StatelessWidget {
  const GameCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final games = [
      {
        'title': 'صَيْدُ الأَسْمَاكِ',
        'emoji': '🎣🐟',
        'desc': 'اصْطَدِ السَّمَكَةَ الَّتِي تَحْمِلُ الإِجَابَةَ الصَّحِيحَةَ',
        'color': const Color(0xFF0288D1),
        'builder': () => const FishingGameScreen(),
      },
      {
        'title': 'تَفْجِيرُ البَالُونَاتِ',
        'emoji': '🎈✨',
        'desc': 'انْقُرْ عَلَى البَالُونِ الصَّحِيحِ قَبْلَ أَنْ يَطِيرَ',
        'color': const Color(0xFFE91E63),
        'builder': () => const BalloonsGameScreen(),
      },
      {
        'title': 'مُغَامَرَةُ الطَّائِرَةِ',
        'emoji': '✈️☁️',
        'desc': 'حَلِّقْ بِالطَّائِرَةِ نَحْوَ السَّحَابَةِ الصَّحِيحَةِ',
        'color': const Color(0xFF00ACC1),
        'builder': () => const PlaneGameScreen(),
      },
      {
        'title': 'صَارُوخُ الفَضَاءِ',
        'emoji': '🚀🌟',
        'desc': 'وَجِّهِ الصَّارُوخَ لِالْتِقَاطِ النَّجْمَةِ الصَّحِيحَةِ',
        'color': const Color(0xFF5E35B1),
        'builder': () => const RocketGameScreen(),
      },
      {
        'title': 'سَلَّةُ الكَلِمَاتِ',
        'emoji': '🧺🍎',
        'desc': 'حَرِّكِ السَّلَّةَ لِالْتِقَاطِ التُّفَّاحَةِ الصَّحِيحَةِ',
        'color': const Color(0xFF43A047),
        'builder': () => const BasketGameScreen(),
      },
      {
        'title': 'قَفْزَةُ الضِّفْدَعِ',
        'emoji': '🐸🪷',
        'desc': 'اقْفِزْ بِالضِّفْدَعِ عَلَى وَرَقَةِ اللُّوتَسِ الصَّحِيحَةِ',
        'color': const Color(0xFF2E7D32),
        'builder': () => const FrogGameScreen(),
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: const Text('مَدِينَةُ الأَلْعَابِ الحَرَكِيَّةِ 🎮'),
        backgroundColor: const Color(0xFFFF6F00),
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.92,
        ),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final g = games[index];
          final Color color = g['color'] as Color;
          return InkWell(
            onTap: () {
              final Widget Function() builder =
                  g['builder'] as Widget Function();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Directionality(
                    textDirection: TextDirection.rtl,
                    child: builder(),
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: color, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(g['emoji'] as String, style: const TextStyle(fontSize: 42)),
                  const SizedBox(height: 10),
                  Text(
                    g['title'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    g['desc'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// شريط السؤال والنقاط المشترك للألعاب الست
class _GameHud extends StatelessWidget {
  final ArabicQuestion question;
  final int score;
  final int targetScore;
  final int hearts;

  const _GameHud({
    required this.question,
    required this.score,
    required this.targetScore,
    required this.hearts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  question.category,
                  style: const TextStyle(
                    color: Color(0xFF1565C0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'النِّقَاطُ: $score / $targetScore',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.green,
                ),
              ),
              Row(
                children: List.generate(
                  3,
                  (i) => Icon(
                    i < hearts ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.prompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

/// نافذة الفوز الاحتفالية المشتركة
void showGameVictoryDialog({
  required BuildContext context,
  required String gameName,
  required VoidCallback onReplay,
}) {
  ArcadeSoundFx.playWin();
  globalStars.addStars(10);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '🎉 مَبْرُوكٌ الفَوْزُ يَا بَطَلُ! 🎉',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆⭐⭐⭐🏆', style: TextStyle(fontSize: 38)),
            const SizedBox(height: 12),
            Text(
              'لَقَدْ أَتْمَمْتَ لُعْبَةَ «$gameName» بِنَجَاحٍ وَحَصَلْتَ عَلَى ١٠ نُجُومٍ جَدِيدَةٍ!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('مَدِينَةُ الأَلْعَابِ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              onReplay();
            },
            child: const Text('الْعَبْ مَرَّةً أُخْرَى'),
          ),
        ],
      ),
    ),
  );
}

void showGameOverDialog({
  required BuildContext context,
  required VoidCallback onReplay,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'انْتَهَتِ المُحَاوَلَاتُ 💪',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'لَا بَأْسَ يَا بَطَلُ! حَاوِلْ مَرَّةً أُخْرَى وَسَتَفُوزُ بِإِذْنِ اللَّهِ.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('خُرُوجٌ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onReplay();
            },
            child: const Text('إِعَادَةُ اللُّعْبَةِ'),
          ),
        ],
      ),
    ),
  );
}

// ============================================================================
// ١. لعبة صيد الأسماك (Fishing Game)
// ============================================================================
class FishingGameScreen extends StatefulWidget {
  const FishingGameScreen({super.key});

  @override
  State<FishingGameScreen> createState() => _FishingGameScreenState();
}

class _FishingGameScreenState extends State<FishingGameScreen> {
  ArabicQuestion _question = ArabicQuestionBank.nextQuestion();
  int _score = 0;
  int _hearts = 3;
  double _boatX = 0.0;
  bool _hookDown = false;
  late Timer _timer;
  double _phase = 0.0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (!mounted) return;
      setState(() => _phase += 0.05);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _score = 0;
      _hearts = 3;
      _hookDown = false;
      _question = ArabicQuestionBank.nextQuestion();
    });
  }

  void _catchFish(int index) {
    setState(() => _hookDown = true);
    Future.delayed(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      setState(() => _hookDown = false);
      if (index == _question.correctIndex) {
        ArcadeSoundFx.playSuccess();
        setState(() {
          _score++;
          if (_score >= 5) {
            showGameVictoryDialog(
              context: context,
              gameName: 'صَيْدُ الأَسْمَاكِ',
              onReplay: _resetGame,
            );
          } else {
            _question = ArabicQuestionBank.nextQuestion(_question);
          }
        });
      } else {
        ArcadeSoundFx.playWrong();
        setState(() {
          _hearts--;
          if (_hearts <= 0) {
            showGameOverDialog(context: context, onReplay: _resetGame);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final fishColors = [Colors.orange, Colors.pinkAccent, Colors.amber];
    return Scaffold(
      backgroundColor: const Color(0xFF0288D1),
      appBar: AppBar(
        title: const Text('صَيْدُ الأَسْمَاكِ 🎣'),
        backgroundColor: const Color(0xFF01579B),
        foregroundColor: Colors.white,
      ),
      body: GestureDetector(
        onHorizontalDragUpdate: (d) {
          setState(() {
            _boatX = (_boatX - d.delta.dx / 150).clamp(-0.85, 0.85);
          });
        },
        child: Column(
          children: [
            _GameHud(
              question: _question,
              score: _score,
              targetScore: 5,
              hearts: _hearts,
            ),
            Expanded(
              child: Stack(
                children: [
                  // سطح الماء والقارب
                  Align(
                    alignment: Alignment(_boatX, -0.92),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('⛵', style: TextStyle(fontSize: 48)),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 3,
                          height: _hookDown ? 170 : 40,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  // الأسماك الثلاث
                  ...List.generate(3, (i) {
                    final double fx = sin(_phase + i * 2.1) * 0.72;
                    final double fy = -0.2 + i * 0.42;
                    return Align(
                      alignment: Alignment(fx, fy),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _boatX = fx);
                          _catchFish(i);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: fishColors[i],
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 6),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🐟 ', style: TextStyle(fontSize: 24)),
                              Text(
                                _question.options[i],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(10),
              child: Text(
                'انْقُرْ عَلَى السَّمَكَةِ الَّتِي تَحْمِلُ الإِجَابَةَ الصَّحِيحَةَ لِاصْطِيَادِهَا!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ٢. لعبة البالونات (Balloons Game)
// ============================================================================
class BalloonsGameScreen extends StatefulWidget {
  const BalloonsGameScreen({super.key});

  @override
  State<BalloonsGameScreen> createState() => _BalloonsGameScreenState();
}

class _BalloonsGameScreenState extends State<BalloonsGameScreen> {
  ArabicQuestion _question = ArabicQuestionBank.nextQuestion();
  int _score = 0;
  int _hearts = 3;
  double _balloonY = 0.95;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 45), (_) {
      if (!mounted) return;
      setState(() {
        _balloonY -= 0.012;
        if (_balloonY < -0.95) {
          _balloonY = 0.95;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _score = 0;
      _hearts = 3;
      _balloonY = 0.95;
      _question = ArabicQuestionBank.nextQuestion();
    });
  }

  void _popBalloon(int index) {
    if (index == _question.correctIndex) {
      ArcadeSoundFx.playSuccess();
      setState(() {
        _score++;
        _balloonY = 0.95;
        if (_score >= 5) {
          showGameVictoryDialog(
            context: context,
            gameName: 'تَفْجِيرُ البَالُونَاتِ',
            onReplay: _resetGame,
          );
        } else {
          _question = ArabicQuestionBank.nextQuestion(_question);
        }
      });
    } else {
      ArcadeSoundFx.playWrong();
      setState(() {
        _hearts--;
        if (_hearts <= 0) {
          showGameOverDialog(context: context, onReplay: _resetGame);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final balloonColors = [
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
      const Color(0xFFFF5722),
    ];
    final xPositions = [-0.68, 0.0, 0.68];

    return Scaffold(
      backgroundColor: const Color(0xFFB3E5FC),
      appBar: AppBar(
        title: const Text('تَفْجِيرُ البَالُونَاتِ 🎈'),
        backgroundColor: const Color(0xFFC2185B),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _GameHud(
            question: _question,
            score: _score,
            targetScore: 5,
            hearts: _hearts,
          ),
          Expanded(
            child: Stack(
              children: List.generate(3, (i) {
                final double yOffset =
                    ((_balloonY + i * 0.25 + 1.0) % 2.0) - 1.0;
                return Align(
                  alignment: Alignment(xPositions[i], yOffset),
                  child: GestureDetector(
                    onTap: () => _popBalloon(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 105,
                          height: 118,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: balloonColors[i],
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 8),
                            ],
                          ),
                          child: Text(
                            _question.options[i],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Container(width: 2, height: 28, color: Colors.black45),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ٣. لعبة الطائرة (Plane Game)
// ============================================================================
class PlaneGameScreen extends StatefulWidget {
  const PlaneGameScreen({super.key});

  @override
  State<PlaneGameScreen> createState() => _PlaneGameScreenState();
}

class _PlaneGameScreenState extends State<PlaneGameScreen> {
  ArabicQuestion _question = ArabicQuestionBank.nextQuestion();
  int _score = 0;
  int _hearts = 3;
  int _planeLane = 1; // 0: أعلى، 1: وسط، 2: أسفل
  double _cloudX = -1.0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 45), (_) {
      if (!mounted) return;
      setState(() {
        _cloudX += 0.022;
        if (_cloudX >= 0.68 && _cloudX <= 0.75) {
          _checkPlaneCollision();
          _cloudX = -1.0;
        } else if (_cloudX > 1.0) {
          _cloudX = -1.0;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _score = 0;
      _hearts = 3;
      _planeLane = 1;
      _cloudX = -1.0;
      _question = ArabicQuestionBank.nextQuestion();
    });
  }

  void _checkPlaneCollision() {
    if (_planeLane == _question.correctIndex) {
      ArcadeSoundFx.playSuccess();
      _score++;
      if (_score >= 5) {
        showGameVictoryDialog(
          context: context,
          gameName: 'مُغَامَرَةُ الطَّائِرَةِ',
          onReplay: _resetGame,
        );
      } else {
        _question = ArabicQuestionBank.nextQuestion(_question);
      }
    } else {
      ArcadeSoundFx.playWrong();
      _hearts--;
      if (_hearts <= 0) {
        showGameOverDialog(context: context, onReplay: _resetGame);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final laneY = [-0.6, 0.0, 0.6];
    return Scaffold(
      backgroundColor: const Color(0xFF4FC3F7),
      appBar: AppBar(
        title: const Text('مُغَامَرَةُ الطَّائِرَةِ ✈️'),
        backgroundColor: const Color(0xFF00838F),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _GameHud(
            question: _question,
            score: _score,
            targetScore: 5,
            hearts: _hearts,
          ),
          Expanded(
            child: Stack(
              children: [
                // السحب الثلاث
                ...List.generate(3, (i) {
                  return Align(
                    alignment: Alignment(_cloudX, laneY[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 6),
                        ],
                      ),
                      child: Text(
                        '☁️ ${_question.options[i]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF006064),
                        ),
                      ),
                    ),
                  );
                }),
                // الطائرة
                AnimatedAlign(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment(0.75, laneY[_planeLane]),
                  child: const Text('✈️', style: TextStyle(fontSize: 52)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _planeLane = (_planeLane - 1).clamp(0, 2));
                  },
                  icon: const Icon(Icons.arrow_upward),
                  label: const Text('أَعْلَى', style: TextStyle(fontSize: 18)),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _planeLane = (_planeLane + 1).clamp(0, 2));
                  },
                  icon: const Icon(Icons.arrow_downward),
                  label: const Text('أَسْفَلُ', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ٤. لعبة الصاروخ (Rocket Game)
// ============================================================================
class RocketGameScreen extends StatefulWidget {
  const RocketGameScreen({super.key});

  @override
  State<RocketGameScreen> createState() => _RocketGameScreenState();
}

class _RocketGameScreenState extends State<RocketGameScreen> {
  ArabicQuestion _question = ArabicQuestionBank.nextQuestion();
  int _score = 0;
  int _hearts = 3;
  int _rocketLane = 1; // 0: يمين، 1: وسط، 2: يسار
  double _starY = -0.95;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 45), (_) {
      if (!mounted) return;
      setState(() {
        _starY += 0.022;
        if (_starY >= 0.72 && _starY <= 0.82) {
          _checkRocketHit();
          _starY = -0.95;
        } else if (_starY > 1.0) {
          _starY = -0.95;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _score = 0;
      _hearts = 3;
      _rocketLane = 1;
      _starY = -0.95;
      _question = ArabicQuestionBank.nextQuestion();
    });
  }

  void _checkRocketHit() {
    if (_rocketLane == _question.correctIndex) {
      ArcadeSoundFx.playSuccess();
      _score++;
      if (_score >= 5) {
        showGameVictoryDialog(
          context: context,
          gameName: 'صَارُوخُ الفَضَاءِ',
          onReplay: _resetGame,
        );
      } else {
        _question = ArabicQuestionBank.nextQuestion(_question);
      }
    } else {
      ArcadeSoundFx.playWrong();
      _hearts--;
      if (_hearts <= 0) {
        showGameOverDialog(context: context, onReplay: _resetGame);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final laneX = [0.68, 0.0, -0.68];
    return Scaffold(
      backgroundColor: const Color(0xFF1A237E),
      appBar: AppBar(
        title: const Text('صَارُوخُ الفَضَاءِ 🚀'),
        backgroundColor: const Color(0xFF311B92),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _GameHud(
            question: _question,
            score: _score,
            targetScore: 5,
            hearts: _hearts,
          ),
          Expanded(
            child: Stack(
              children: [
                ...List.generate(3, (i) {
                  return Align(
                    alignment: Alignment(laneX[i], _starY),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        '⭐ ${_question.options[i]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  );
                }),
                AnimatedAlign(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment(laneX[_rocketLane], 0.85),
                  child: const Text('🚀', style: TextStyle(fontSize: 54)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _rocketLane = 0);
                  },
                  child: const Text('يَمِينٌ', style: TextStyle(fontSize: 17)),
                ),
                ElevatedButton(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _rocketLane = 1);
                  },
                  child: const Text('وَسَطٌ', style: TextStyle(fontSize: 17)),
                ),
                ElevatedButton(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _rocketLane = 2);
                  },
                  child: const Text('يَسَارٌ', style: TextStyle(fontSize: 17)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ٥. لعبة السلة (Basket Game)
// ============================================================================
class BasketGameScreen extends StatefulWidget {
  const BasketGameScreen({super.key});

  @override
  State<BasketGameScreen> createState() => _BasketGameScreenState();
}

class _BasketGameScreenState extends State<BasketGameScreen> {
  ArabicQuestion _question = ArabicQuestionBank.nextQuestion();
  int _score = 0;
  int _hearts = 3;
  int _basketLane = 1;
  double _appleY = -0.95;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 45), (_) {
      if (!mounted) return;
      setState(() {
        _appleY += 0.022;
        if (_appleY >= 0.72 && _appleY <= 0.82) {
          _checkBasketCatch();
          _appleY = -0.95;
        } else if (_appleY > 1.0) {
          _appleY = -0.95;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _score = 0;
      _hearts = 3;
      _basketLane = 1;
      _appleY = -0.95;
      _question = ArabicQuestionBank.nextQuestion();
    });
  }

  void _checkBasketCatch() {
    if (_basketLane == _question.correctIndex) {
      ArcadeSoundFx.playSuccess();
      _score++;
      if (_score >= 5) {
        showGameVictoryDialog(
          context: context,
          gameName: 'سَلَّةُ الكَلِمَاتِ',
          onReplay: _resetGame,
        );
      } else {
        _question = ArabicQuestionBank.nextQuestion(_question);
      }
    } else {
      ArcadeSoundFx.playWrong();
      _hearts--;
      if (_hearts <= 0) {
        showGameOverDialog(context: context, onReplay: _resetGame);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final laneX = [0.68, 0.0, -0.68];
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        title: const Text('سَلَّةُ الكَلِمَاتِ 🧺'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _GameHud(
            question: _question,
            score: _score,
            targetScore: 5,
            hearts: _hearts,
          ),
          Expanded(
            child: Stack(
              children: [
                ...List.generate(3, (i) {
                  return Align(
                    alignment: Alignment(laneX[i], _appleY),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        '🍎 ${_question.options[i]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                }),
                AnimatedAlign(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment(laneX[_basketLane], 0.85),
                  child: const Text('🧺', style: TextStyle(fontSize: 56)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _basketLane = 0);
                  },
                  child: const Text('يَمِينٌ', style: TextStyle(fontSize: 17)),
                ),
                ElevatedButton(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _basketLane = 1);
                  },
                  child: const Text('وَسَطٌ', style: TextStyle(fontSize: 17)),
                ),
                ElevatedButton(
                  onPressed: () {
                    ArcadeSoundFx.playJump();
                    setState(() => _basketLane = 2);
                  },
                  child: const Text('يَسَارٌ', style: TextStyle(fontSize: 17)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ٦. لعبة الضفدع (Frog Game)
// ============================================================================
class FrogGameScreen extends StatefulWidget {
  const FrogGameScreen({super.key});

  @override
  State<FrogGameScreen> createState() => _FrogGameScreenState();
}

class _FrogGameScreenState extends State<FrogGameScreen> {
  ArabicQuestion _question = ArabicQuestionBank.nextQuestion();
  int _score = 0;
  int _hearts = 3;
  Alignment _frogAlignment = const Alignment(0.0, 0.78);

  void _resetGame() {
    setState(() {
      _score = 0;
      _hearts = 3;
      _frogAlignment = const Alignment(0.0, 0.78);
      _question = ArabicQuestionBank.nextQuestion();
    });
  }

  void _jumpToPad(int index, double targetX) {
    ArcadeSoundFx.playJump();
    setState(() {
      _frogAlignment = Alignment(targetX, -0.15);
    });

    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      if (index == _question.correctIndex) {
        ArcadeSoundFx.playSuccess();
        setState(() {
          _score++;
          _frogAlignment = const Alignment(0.0, 0.78);
          if (_score >= 5) {
            showGameVictoryDialog(
              context: context,
              gameName: 'قَفْزَةُ الضِّفْدَعِ',
              onReplay: _resetGame,
            );
          } else {
            _question = ArabicQuestionBank.nextQuestion(_question);
          }
        });
      } else {
        ArcadeSoundFx.playWrong();
        setState(() {
          _hearts--;
          _frogAlignment = const Alignment(0.0, 0.78);
          if (_hearts <= 0) {
            showGameOverDialog(context: context, onReplay: _resetGame);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final padX = [0.68, 0.0, -0.68];
    return Scaffold(
      backgroundColor: const Color(0xFF00ACC1),
      appBar: AppBar(
        title: const Text('قَفْزَةُ الضِّفْدَعِ 🐸'),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _GameHud(
            question: _question,
            score: _score,
            targetScore: 5,
            hearts: _hearts,
          ),
          Expanded(
            child: Stack(
              children: [
                // أوراق اللوتس الثلاث في النهر
                ...List.generate(3, (i) {
                  return Align(
                    alignment: Alignment(padX[i], -0.15),
                    child: GestureDetector(
                      onTap: () => _jumpToPad(i, padX[i]),
                      child: Container(
                        width: 108,
                        height: 108,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF43A047),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.lightGreenAccent, width: 3),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 8),
                          ],
                        ),
                        child: Text(
                          '🪷\n${_question.options[i]}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                // الضفدع
                AnimatedAlign(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  alignment: _frogAlignment,
                  child: const Text('🐸', style: TextStyle(fontSize: 56)),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'انْقُرْ عَلَى وَرَقَةِ اللُّوتَسِ الصَّحِيحَةِ لِيَقْفِزَ الضِّفْدَعُ إِلَيْهَا!',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
