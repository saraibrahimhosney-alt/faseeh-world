
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FaseehWorldApp());
}

class FaseehWorldApp extends StatelessWidget {
  const FaseehWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'عالم فصيح',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Amiri',
        colorSchemeSeed: const Color(0xFF10B981),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: FaseehHomeScreen(),
      ),
    );
  }
}

class SongItem {
  final String title;
  final String englishTitle;
  final String subtitle;
  final String audioFile;
  final String emoji;
  final String imagePath;
  final Color color;
  final List<String> verses;

  const SongItem({
    required this.title,
    required this.englishTitle,
    required this.subtitle,
    required this.audioFile,
    required this.emoji,
    required this.imagePath,
    required this.color,
    required this.verses,
  });
}

class StoryPageData {
  final String pageTitle;
  final String text;
  final String mainActor;
  final String actor2;
  final String actor3;
  final String skyElement;
  final List<Color> skyGradient;
  final Color hillColor;

  const StoryPageData({
    required this.pageTitle,
    required this.text,
    required this.mainActor,
    required this.actor2,
    required this.actor3,
    required this.skyElement,
    required this.skyGradient,
    required this.hillColor,
  });
}

class StoryQuestionData {
  final String question;
  final List<String> options;
  final int correctIndex;

  const StoryQuestionData({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class StoryBookItem {
  final String title;
  final String englishTitle;
  final String moral;
  final String imagePath;
  final Color color;
  final StoryQuestionData quiz;
  final List<StoryPageData> pages;

  const StoryBookItem({
    required this.title,
    required this.englishTitle,
    required this.moral,
    required this.imagePath,
    required this.color,
    required this.quiz,
    required this.pages,
  });
}

class GameQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const GameQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class GameCategory {
  final String categoryTitle;
  final String englishTitle;
  final String audioFile;
  final String emoji;
  final String imagePath;
  final Color color;
  final List<GameQuestion> questions;

  const GameCategory({
    required this.categoryTitle,
    required this.englishTitle,
    required this.audioFile,
    required this.emoji,
    required this.imagePath,
    required this.color,
    required this.questions,
  });
}

class VideoEpisodeItem {
  final String title;
  final String videoId;

  const VideoEpisodeItem({
    required this.title,
    required this.videoId,
  });
}

class FaseehHomeScreen extends StatefulWidget {
  const FaseehHomeScreen({super.key});

  @override
  State<FaseehHomeScreen> createState() => _FaseehHomeScreenState();
}

class _FaseehHomeScreenState extends State<FaseehHomeScreen>
    with TickerProviderStateMixin {
  String _tafsirPlaylistId = 'PLdddiW8jFqWs';
  String _recitationPlaylistId = 'PLAlCUgIGlphRU9Qc1IbmubwpYzyckh_ol';

  final Map<String, List<VideoEpisodeItem>> _playlistCache = {};
  List<VideoEpisodeItem> _tafsirEpisodes = [];
  List<VideoEpisodeItem> _recitationEpisodes = [];
  bool _isLoadingPlaylist = false;
  String? _playlistLoadError;

  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _ambiencePlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  WebViewController? _webController;
  bool _hasActiveVideo = false;
  bool _isVideoPlaying = false;

  late final AnimationController _natureAnimCtrl;
  late final AnimationController _pageTurnCtrl;

  int _screenIndex = 0;

  int _selectedSongIndex = -1;
  int _selectedBookIndex = -1;
  int _currentPageIndex = 0;
  bool _isStoryQuizMode = false;
  int? _storyQuizSelectedOption;

  int _selectedGameIndex = -1;
  int _selectedFunGameIndex = -1;
  Map<String, int> _highScores = {};
  List<String> _ownedAccessories = ['none'];
  String _equippedAccessory = 'none';
  int _completedStoriesCount = 0;
  int _completedEduGamesCount = 0;

  static const List<Map<String, dynamic>> _owlAccessories = [
    {'id': 'none', 'name': 'بِدُونِ إِكْسِسْوَارٍ', 'emoji': '', 'price': 0},
    {'id': 'bow', 'name': 'فِيُونْكَةُ الفَرَحِ', 'emoji': '🎀', 'price': 15},
    {'id': 'glasses', 'name': 'نَظَّارَةُ العَالِمِ', 'emoji': '🕶️', 'price': 20},
    {'id': 'scarf', 'name': 'وِشَاحُ المُغَامِرِ', 'emoji': '🧣', 'price': 25},
    {'id': 'crown', 'name': 'تَاجُ الذَّكَاءِ', 'emoji': '👑', 'price': 30},
    {'id': 'grad', 'name': 'قُبَّعَةُ التَّفَوُّقِ', 'emoji': '🎓', 'price': 40},
  ];
  int _currentGameQuestionIndex = 0;
  int? _selectedGameOptionIndex;
  int _gameCorrectCount = 0;
  bool _currentQuestionScored = false;
  bool _isGameCompleted = false;

  int _selectedTafsirIndex = 0;
  int _selectedRecitationIndex = 0;
  bool _isVideoExpanded = false;

  int _stars = 25;
  bool _isPlaying = false;
  bool _natureSoundEnabled = true;
  String _currentTrack = 'welcome.mp3';
  String _owlBubble = 'أَهْلاً بِكَ فِي عَالَمِ فَصِيحٍ! اخْتَرْ أَيَّ أَيْقُونَةٍ دَائِرِيَّةٍ!';
  bool _owlBounce = false;
  double _storyFontSize = 19.5;

  final List<SongItem> _songs = const [
    SongItem(
      title: 'أُنْشُودَةُ الحُرُوفِ الهِجَائِيَّةِ',
      englishTitle: 'Arabic Alphabet Chant',
      subtitle: 'هَيَّا نُنْشِدُ حُرُوفَ لُغَتِنَا الجَمِيلَةِ!',
      audioFile: 'song_alphabet.mp3',
      emoji: '🔤',
      imagePath: 'assets/images/card_songs.png',
      color: Color(0xFFEC4899),
      verses: [
        'أَلِفٌ أَرْنَبٌ يَجْرِي يَلْعَبْ 🐰',
        'بَاءٌ بَطَّةٌ نَطَّتْ نَطَّةً 🦆',
        'تَاءٌ تَاجٌ فَوْقَ الرَّأْسِ 👑',
        'ثَاءٌ ثَعْلَبٌ صَادَ دَجَاجَةً 🦊',
        'جِيمٌ جَمَلٌ فِي الصَّحْرَاءِ 🐪',
        'حَاءٌ حَجٌّ أَسْمَى رَغْبَةً 🕋',
        'خَاءٌ خُبْزٌ عِنْدَ البَائِعِ 🥖',
        'دَالٌ دِيكٌ حَسَنُ الصَّوْتِ 🐓',
        'ذَالٌ ذِئْبٌ وَحْشٌ صَلْبٌ 🐺',
        'رَاءٌ رَجُلٌ عَرَفَ الدِّينَ 🌟',
        'زَايٌ زَهْرَةٌ أَصْفَرُ أَحْمَرُ 🌺',
        'سِينٌ سَاعَةٌ تَحْفَظُ وَقْتِي ⏰',
        'شِينٌ شَمْسٌ صُنْعُ قَدِيرٍ ☀️',
        'صَادٌ صَائِدٌ أَلْقَى الشَّبَكَةَ 🎣',
        'ضَادٌ ضَابِطٌ يَحْمِي وَطَنِي 🛡️',
        'طَاءٌ طِفْلٌ أَجْمَلُ طِفْلٍ 👶',
        'ظَاءٌ ظُفْرٌ نَظَّفْنَاهُ ✨',
        'عَيْنٌ عَيْنٌ تَخْشَى اللهَ 👁️',
        'غَيْنٌ غَارٌ غَارُ حِرَاءَ ⛰️',
        'فَاءٌ فِيلٌ ذُو أَنْيَابٍ 🐘',
        'قَافٌ قَمَرٌ فِيهِ مَنَازِلُ 🌙',
        'كَافٌ كَلْبٌ عَاشَ جِوَارِي 🐕',
        'لَامٌ لَحْمٌ يَنْمُو جِسْمِي 🍖',
        'مِيمٌ مَسْجِدُ بَيْتِ اللهِ 🕌',
        'نُونٌ نَهْرٌ نَهْرُ النِّيلِ 🌊',
        'هَاءٌ هَرَمٌ عَالِي القِمَّةِ 🔺',
        'وَاوٌ وَجْهٌ لِلْإِنْسَانِ 😊',
        'يَاءٌ يَدٌ تَرْسُمُ زَهْرَةً 🎨',
      ],
    ),
    SongItem(
      title: 'أُنْشُودَةُ الأَرْقَامِ المَرِحَةِ',
      englishTitle: 'Numbers Song (1 - 10)',
      subtitle: 'تَعَلَّمِ العَدَّ بِالعَرَبِيَّةِ الفُصْحَى!',
      audioFile: 'song_numbers.mp3',
      emoji: '🔢',
      imagePath: 'assets/images/owl_mascot.png',
      color: Color(0xFF0284C7),
      verses: [
        'الوَاحِدُ هُوَ رَبِّي ☝️',
        'وَالِاثْنَانِ مَامَا وَبَابَا 👨‍👩‍👦',
        'وَالثَّلَاثَةُ هُمْ إِخْوَانِي 👧👦👶',
        'وَالأَرْبَعَةُ هُمْ أَصْحَابِي 🤝',
        'وَالخَمْسَةُ أَصَابِعُ يَدِي 🖐️',
        'وَالسِّتَّةُ أَيَّامُ العَمَلِ 📚',
        'وَالسَّبْعَةُ أَيَّامُ الأُسْبُوعِ 📅',
        'وَالثَّمَانِيَةُ أَبْوَابُ الجَنَّةِ 🌿',
        'وَالتِّسْعَةُ أَرْقَامٌ جَمِيلَةٌ ✨',
        'وَالعَشَرَةُ أَصَابِعُ اليَدَيْنِ 🙌',
      ],
    ),
    SongItem(
      title: 'أُنْشُودَةُ الطَّبِيعَةِ وَالصَّبَاحِ',
      englishTitle: 'Nature & Morning Song',
      subtitle: 'أُنْشُودَةُ الأَشْجَارِ وَالعَصَافِيرِ!',
      audioFile: 'song_morning.mp3',
      emoji: '🌳',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFF059669),
      verses: [
        'فِي غَابَتِنَا الخَضْرَاءِ الجَمِيلَةِ 🌳',
        'تَشْدُو الطُّيُورُ بِأَحْلَى الأَلْحَانِ 🐦',
        'وَالشَّمْسُ تُشْرِقُ كُلَّ صَبَاحٍ ☀️',
        'تَمْلَأُ الدُّنْيَا نُوراً وَأَمَاناً ✨',
        'النَّهْرُ يَجْرِي بِمَاءٍ عَذْبٍ 💧',
        'يَسْقِي الأَزْهَارَ وَالأَغْصَانَ 🌺',
        'وَالفَرَاشَاتُ تَطِيرُ بِفَرَحٍ 🦋',
        'بَيْنَ الوُرُودِ فِي البُسْتَانِ 🌷',
        'مَا أَجْمَلَ خَلْقَ اللهِ لَنَا 🌍',
        'نَحْمَدُ رَبَّنَا كُلَّ أَوَانٍ 🤲',
      ],
    ),
  ];

  final List<StoryBookItem> _books = const [
    StoryBookItem(
      title: 'مُغَامَرَةُ الأَرْنَبِ الفَصِيحِ',
      englishTitle: 'الصِّدْقُ وَحُبُّ القِرَاءَةِ',
      moral: 'الحِكْمَةُ: القِرَاءَةُ تُنِيرُ العَقْلَ، وَالتَّعَاوُنُ يَجْعَلُ الغَابَةَ سَعِيدَةً!',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFF8B5CF6),
      quiz: StoryQuestionData(
        question: 'مَاذَا وَجَدَ الأَرْنَبُ «فَصِيحٌ» تَحْتَ شَجَرَةِ البَلُّوطِ الكَبِيرَةِ؟',
        options: [
          'كِتَاباً ذَهَبِيّاً جَمِيلاً مَكْتُوباً بِالعَرَبِيَّةِ الفُصْحَى 📖✨',
          'سَلَّةً مَلِيئَةً بِالحَلْوَى 🍬',
          'كُرَةً حَمْرَاءَ كَبِيرَةً ⚽',
        ],
        correctIndex: 0,
      ),
      pages: [
        StoryPageData(
          pageTitle: 'صَبَاحٌ جَمِيلٌ فِي الغَابَةِ',
          text: 'فِي غَابَةٍ خَضْرَاءَ وَاسِعَةٍ، عَاشَ أَرْنَبٌ صَغِيرٌ ذَكِيٌّ اسْمُهُ «فَصِيحٌ».\nكَانَ «فَصِيحٌ» يُحِبُّ اللُّغَةَ العَرَبِيَّةَ الفُصْحَى وَيَسْتَيْقِظُ مُبَكِّراً لِيَسْتَمِعَ إِلَى زَقْزَقَةِ العَصَافِيرِ.',
          mainActor: '🐰',
          actor2: '🐦',
          actor3: '🦋',
          skyElement: '☀️',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'الكِتَابُ الذَّهَبِيُّ العَجِيبُ',
          text: 'بَيْنَمَا كَانَ «فَصِيحٌ» يَقْفِزُ بِمَرَحٍ بَيْنَ الأَزْهَارِ المُلَوَّنَةِ، وَجَدَ كِتَاباً ذَهَبِيّاً جَمِيلاً تَحْتَ شَجَرَةِ البَلُّوطِ الكَبِيرَةِ!\nفَتَحَ الكِتَابَ بِفُضُولٍ، فَوَجَدَ فِيهِ قِصَصاً مُمْتِعَةً مَكْتُوبَةً بِالعَرَبِيَّةِ الفُصْحَى.',
          mainActor: '📖',
          actor2: '🐰',
          actor3: '✨',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'لِقَاءُ البُومَةِ الحَكِيمَةِ',
          text: 'رَآهُ البُومَةُ الحَكِيمَةُ «حَكِيمٌ» فَوْقَ الغُصْنِ العَالِي وَقَالَ لَهُ: «مَا أَجْمَلَ حُبَّكَ لِلْقِرَاءَةِ يَا فَصِيحُ! هَلْ تَعْرِفُ قِرَاءَةَ الكَلِمَاتِ بِالتَّشْكِيلِ؟».\nابْتَسَمَ «فَصِيحٌ» وَقَالَ: «نَعَمْ يَا أُسْتَاذِي، القِرَاءَةُ تُنِيرُ عَقْلِي!»',
          mainActor: '🦉',
          actor2: '🐰',
          actor3: '📚',
          skyElement: '☀️',
          skyGradient: [Color(0xFF60A5FA), Color(0xFFDBEAFE), Color(0xFFD1FAE5)],
          hillColor: Color(0xFF15803D),
        ),
        StoryPageData(
          pageTitle: 'عِنْدَ الغَدِيرِ الصَّافِي',
          text: 'سَارَ «فَصِيحٌ» إِلَى الغَدِيرِ الصَّافِي لِيَشْرَبَ المَاءَ العَذْبَ.\nرَأَى أَسْمَاكاً مُلَوَّنَةً تَسْبَحُ بِسُرُورٍ، فَقَرَأَ لَهَا نَشِيداً عَنِ المَاءِ وَالحَيَاةِ، فَقَفَزَتِ الأَسْمَاكُ فَرِحَةً!',
          mainActor: '🐟',
          actor2: '🐰',
          actor3: '💧',
          skyElement: '⛅',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFE0F2FE), Color(0xFFCCFBF1)],
          hillColor: Color(0xFF10B981),
        ),
        StoryPageData(
          pageTitle: 'مُسَاعَدَةُ السُّلَحْفَاةِ الصَّغِيرَةِ',
          text: 'فِي الطَّرِيقِ، وَجَدَ سُلَحْفَاةً صَغِيرَةً تَبْحَثُ عَنْ بَيْتِهَا.\nسَاعَدَهَا «فَصِيحٌ» بِلُطْفٍ وَأَرْشَدَهَا إِلَى الطَّرِيقِ الصَّحِيحِ، فَشَكَرَتْهُ السُّلَحْفَاةُ وَدَعَتْ لَهُ بِالخَيْرِ.',
          mainActor: '🐢',
          actor2: '🐰',
          actor3: '💛',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFDE68A), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'حَلْقَةُ القِرَاءَةِ مَعَ الأَصْدِقَاءِ',
          text: 'اجْتَمَعَتْ حَيَوَانَاتُ الغَابَةِ حَوْلَ «فَصِيحٍ»: الغَزَالُ وَالسِّنْجَابُ وَالقُنْفُذُ.\nبَدَأَ «فَصِيحٌ» يَقْرَأُ لَهُمْ مِنَ الكِتَابِ الذَّهَبِيِّ بِصَوْتٍ وَاضِحٍ وَفَصِيحٍ، وَالجَمِيعُ يُنْصِتُونَ بِإِعْجَابٍ.',
          mainActor: '🐿️',
          actor2: '🦌',
          actor3: '📖',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF93C5FD), Color(0xFFFEF9C3), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'مَسَابَقَةُ الكَلِمَاتِ الجَمِيلَةِ',
          text: 'طَرَحَ «فَصِيحٌ» سُؤَالاً عَلَى أَصْدِقَائِهِ: «مَا أَجْمَلُ كَلِمَةٍ نَبْدَأُ بِهَا يَوْمَنَا؟».\nأَجَابَ العُصْفُورُ: «بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ!» فَصَفَّقَ الجَمِيعُ بِحَمَاسٍ كَبِيرٍ.',
          mainActor: '🐦',
          actor2: '👏',
          actor3: '🌟',
          skyElement: '🌈',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFDE047), Color(0xFF86EFAC)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'وِسَامُ التَّمَيُّزِ وَالسَّعَادَةِ',
          text: 'عَادَ «فَصِيحٌ» إِلَى بَيْتِهِ مَسَاءً وَهُوَ سَعِيدٌ لِأَنَّهُ نَشَرَ العِلْمَ وَالفَرَحَ بَيْنَ أَصْدِقَائِهِ.\nوَتَعَلَّمَ الجَمِيعُ أَنَّ القِرَاءَةَ وَالتَّعَاوُنَ يَجْعَلَانِ الحَيَاةَ أَجْمَلَ!',
          mainActor: '🏆',
          actor2: '🐰',
          actor3: '❤️',
          skyElement: '🌙',
          skyGradient: [Color(0xFF1E3A8A), Color(0xFF60A5FA), Color(0xFF166534)],
          hillColor: Color(0xFF15803D),
        ),
      ],
    ),
    StoryBookItem(
      title: 'حِكَايَةُ المَطَرِ وَالبُذُورِ',
      englishTitle: 'الشُّكْرُ وَنِعَمُ اللهِ',
      moral: 'الحِكْمَةُ: المَاءُ نِعْمَةٌ عَظِيمَةٌ مِنَ اللهِ تُحْيِي الأَرْضَ وَتُنْبِتُ الزَّرْعَ!',
      imagePath: 'assets/images/card_songs.png',
      color: Color(0xFF059669),
      quiz: StoryQuestionData(
        question: 'مَاذَا حَدَثَ لِلْبُذُورِ الصَّغِيرَةِ بَعْدَ أَنْ نَزَلَ عَلَيْهَا المَطَرُ العَذْبُ؟',
        options: [
          'نَمَتْ وَأَخْرَجَتْ أَوْرَاقاً خَضْرَاءَ وَأَزْهَاراً مُلَوَّنَةً 🌱🌺',
          'ذَهَبَتْ إِلَى الصَّحْرَاءِ 🐪',
          'نَامَتْ وَلَمْ تَكْبُرْ أَبَداً 😴',
        ],
        correctIndex: 0,
      ),
      pages: [
        StoryPageData(
          pageTitle: 'بُذُورٌ صَغِيرَةٌ فِي التُّرْبَةِ',
          text: 'فِي حَدِيقَةٍ جَمِيلَةٍ، نَامَتْ بُذُورٌ صَغِيرَةٌ تَحْتَ التُّرَابِ الدَّافِئِ تَنْتَظِرُ رَحْمَةَ اللهِ.\nقَالَتْ بَذْرَةُ القَمْحِ لِأُخْتِهَا بَذْرَةِ الزَّهْرَةِ: «مَتَى سَنَكْبُرُ وَنَرَى ضَوْءَ الشَّمْسِ الجَمِيلَ؟»',
          mainActor: '🌱',
          actor2: '🪱',
          actor3: '✨',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF93C5FD), Color(0xFFE0F2FE), Color(0xFFD97706)],
          hillColor: Color(0xFFB45309),
        ),
        StoryPageData(
          pageTitle: 'الغَيْمَةُ البَيْضَاءُ الكَرِيمَةُ',
          text: 'فِي السَّمَاءِ العَالِيَةِ، تَجَمَّعَتْ غُيُومٌ بَيْضَاءُ كَبِيرَةٌ تَحْمِلُ المَاءَ العَذْبَ.\nنَادَتِ الغَيْمَةُ البُذُورَ بِلُطْفٍ: «اسْتَعِدِّي يَا بُذُورُ، سَأُرْسِلُ لَكِ قَطَرَاتِ المَطَرِ بِإِذْنِ اللهِ!»',
          mainActor: '☁️',
          actor2: '💧',
          actor3: '🕊️',
          skyElement: '⛅',
          skyGradient: [Color(0xFF64748B), Color(0xFFCBD5E1), Color(0xFFE2E8F0)],
          hillColor: Color(0xFF78350F),
        ),
        StoryPageData(
          pageTitle: 'نُزُولُ قَطَرَاتِ المَطَرِ',
          text: 'بَدَأَتْ قَطَرَاتُ المَطَرِ تَنْزِلُ بِهُدُوءٍ: «تِكْ.. تِكْ.. تِكْ» فَوْقَ الأَرْضِ العَطْشَى!\nفَرِحَتِ البُذُورُ كَثِيراً وَشَرِبَتْ مِنَ المَاءِ النَّقِيِّ وَقَالَتْ: «الحَمْدُ لِلَّهِ عَلَى نِعْمَةِ المَطَرِ!»',
          mainActor: '🌧️',
          actor2: '🌱',
          actor3: '💦',
          skyElement: '🌧️',
          skyGradient: [Color(0xFF475569), Color(0xFF94A3B8), Color(0xFF15803D)],
          hillColor: Color(0xFF166534),
        ),
        StoryPageData(
          pageTitle: 'إِشْرَاقُ الشَّمْسِ الدَّافِئَةِ',
          text: 'تَوَقَّفَ المَطَرُ، وَأَشْرَقَتِ الشَّمْسُ الذَّهَبِيَّةُ تَنْشُرُ الدِّفْءَ وَالنُّورَ فِي كُلِّ مَكَانٍ.\nأَحَسَّتِ البُذُورُ بِالنَّشَاطِ وَالقُوَّةِ، فَبَدَأَتْ تَشُقُّ التُّرْبَةَ إِلَى الأَعْلَى!',
          mainActor: '☀️',
          actor2: '🌿',
          actor3: '✨',
          skyElement: '☀️',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFEF08A), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'مِيلَادُ الأَوْرَاقِ الخَضْرَاءِ',
          text: 'خَرَجَتِ البَرَاعِمُ الخَضْرَاءُ الصَّغِيرَةُ فَوْقَ سَطْحِ الأَرْضِ تُحَيِّي السَّمَاءَ!\nتَمَايَلَتْ مَعَ النَّسِيمِ العَلِيلِ وَهِيَ تَقُولُ: «مَا أَجْمَلَ الدُّنْيَا! سُبْحَانَ اللهِ الخَالِقِ!»',
          mainActor: '🌿',
          actor2: '🍃',
          actor3: '🐞',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFBAE6FD), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'تَفَتُّحُ الأَزْهَارِ المُلَوَّنَةِ',
          text: 'كَبُرَتِ النَّبْتَاتُ وَأَخْرَجَتْ أَزْهَاراً حَمْرَاءَ وَصَفْرَاءَ وَبَنَفْسَجِيَّةً تَفُوحُ بِالعِطْرِ الزَّكِيِّ!\nجَاءَتِ الفَرَاشَاتُ المُلَوَّنَةُ وَالنَّحْلَاتُ النَّشِيطَةُ لِتَزُورَ الحَدِيقَةَ السَّعِيدَةَ.',
          mainActor: '🌺',
          actor2: '🦋',
          actor3: '🐝',
          skyElement: '☀️',
          skyGradient: [Color(0xFF60A5FA), Color(0xFFFDE68A), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'قَوْسُ قُزَحَ فِي السَّمَاءِ',
          text: 'ظَهَرَ قَوْسُ قُزَحَ بِأَلْوَانِهِ السَّبْعَةِ الرَّائِعَةِ يَزِينُ السَّمَاءَ بَعْدَ المَطَرِ.\nغَنَّتِ العَصَافِيرُ فَوْقَ الأَغْصَانِ أُنْشُودَةَ الشُّكْرِ لِلَّهِ عَلَى جَمَالِ الطَّبِيعَةِ.',
          mainActor: '🌈',
          actor2: '🐦',
          actor3: '🌷',
          skyElement: '🌈',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFBCFE8), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF10B981),
        ),
        StoryPageData(
          pageTitle: 'حِفْظُ النِّعْمَةِ وَالمُحَافَظَةُ عَلَى البِيئَةِ',
          text: 'جَاءَ الأَطْفَالُ إِلَى الحَدِيقَةِ، فَسَقَوُا الأَشْجَارَ وَلَمْ يَقْطِفُوا الأَزْهَارَ، بَلْ حَافَظُوا عَلَى نَظَافَتِهَا.\nوَهَكَذَا تَعَلَّمْنَا أَنَّ شُكْرَ اللهِ يَكُونُ بِالحِفَاظِ عَلَى نِعَمِهِ!',
          mainActor: '🌻',
          actor2: '👧',
          actor3: '💚',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFF86EFAC)],
          hillColor: Color(0xFF16A34A),
        ),
      ],
    ),
    StoryBookItem(
      title: 'النَّمْلَةُ النَّشِيطَةُ وَحَبَّةُ القَمْحِ',
      englishTitle: 'الاجْتِهَادُ وَالتَّعَاوُنُ',
      moral: 'الحِكْمَةُ: العَمَلُ الجَمَاعِيُّ وَالتَّعَاوُنُ يَجْعَلَانِ الصَّعْبَ سَهْلاً!',
      imagePath: 'assets/images/owl_mascot.png',
      color: Color(0xFFD97706),
      quiz: StoryQuestionData(
        question: 'كَيْفَ اسْتَطَاعَتْ «نَمُولَةُ» حَمْلَ حَبَّةِ القَمْحِ الكَبِيرَةِ إِلَى البَيْتِ؟',
        options: [
          'تَرَكَتْهَا فِي الطَّرِيقِ وَذَهَبَتْ لِتَلْعَبَ 🦗',
          'تَعَاوَنَتْ مَعَ أَخَوَاتِهَا النَّمْلَاتِ وَرَفَعْنَهَا مَعاً 🐜🤝',
          'قَالَتْ إِنَّ حَبَّةَ القَمْحِ لَا تُؤْكَلُ 🌾',
        ],
        correctIndex: 1,
      ),
      pages: [
        StoryPageData(
          pageTitle: 'قَرْيَةُ النَّمْلِ النَّشِيطَةِ',
          text: 'فِي أَسْفَلِ تَلَّةٍ خَضْرَاءَ جَمِيلَةٍ، عَاشَتْ نَمْلَةٌ صَغِيرَةٌ نَشِيطَةٌ تُدْعَى «نَمُولَةُ».\nكَانَتْ «نَمُولَةُ» تَسْتَيْقِظُ كُلَّ صَبَاحٍ بَاكِراً لِتَجْمَعَ الطَّعَامَ مَعَ أُسْرَتِهَا قَبْلَ قُدُومِ فَصْلِ الشِّتَاءِ البَارِدِ.',
          mainActor: '🐜',
          actor2: '🌾',
          actor3: '☀️',
          skyElement: '☀️',
          skyGradient: [Color(0xFFFEF08A), Color(0xFFBAE6FD), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'حَبَّةُ القَمْحِ الذَّهَبِيَّةُ',
          text: 'بَيْنَمَا كَانَتْ «نَمُولَةُ» تَبْحَثُ بَيْنَ الأَعْشَابِ، وَجَدَتْ حَبَّةَ قَمْحٍ كَبِيرَةً تَلْمَعُ تَحْتَ الشَّمْسِ!\nفَرِحَتْ «نَمُولَةُ» كَثِيراً وَقَالَتْ: «هَذِهِ الحَبَّةُ تَكْفِي أُسْرَتِي أُسْبُوعاً كَامِلاً، سَأَحْمِلُهَا إِلَى البَيْتِ!»',
          mainActor: '🌾',
          actor2: '🐜',
          actor3: '✨',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFDE68A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'ثِقَلُ الحَمْلِ وَالتَّعَبُ',
          text: 'حَاوَلَتْ «نَمُولَةُ» رَفْعَ حَبَّةِ القَمْحِ عَلَى ظَهْرِهَا الصَّغِيرِ، لَكِنَّ الحَبَّةَ كَانَتْ أَثْقَلَ مِنْهَا بِكَثِيرٍ!\nسَقَطَتِ الحَبَّةُ عَلَى الأَرْضِ، فَقَالَتْ «نَمُولَةُ» بِعَزِيمَةٍ: «لَنْ أَسْتَسْلِمَ، سَأُفَكِّرُ فِي حَلٍّ ذَكِيٍّ!»',
          mainActor: '🐜',
          actor2: '💦',
          actor3: '🌾',
          skyElement: '⛅',
          skyGradient: [Color(0xFF93C5FD), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF15803D),
        ),
        StoryPageData(
          pageTitle: 'سُخْرِيَةُ الجَرَادَةِ الكَسُولَةِ',
          text: 'رَأَتْهَا الجَرَادَةُ الكَسُولَةُ وَهِيَ تَلْعَبُ وَتَضْحَكُ قَائِلَةً: «لِمَاذَا تُتْعِبِينَ نَفْسَكِ يَا نَمُولَةُ؟ الجَوُّ جَمِيلٌ، تَعَالَيِ العَبِي مَعِي!».\nأَجَابَتْ «نَمُولَةُ» بِأَدَبٍ: «اللَّعِبُ جَمِيلٌ بَعْدَ العَمَلِ، أَمَّا الآنَ فَوَقْتُ الاجْتِهَادِ».',
          mainActor: '🦗',
          actor2: '🐜',
          actor3: '🌿',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'نِدَاءُ التَّعَاوُنِ',
          text: 'أَسْرَعَتْ «نَمُولَةُ» إِلَى أَخَوَاتِهَا النَّمْلَاتِ وَأَخْبَرَتْهُنَّ بِمَكَانِ حَبَّةِ القَمْحِ الكَبِيرَةِ.\nاصْطَفَّتْ خَمْسُ نَمْلَاتٍ نَشِيطَاتٍ فِي نِظَامٍ دَقِيقٍ، وَتَقَدَّمْنَ مَعاً نَحْوَ الحَبَّةِ بِحَمَاسٍ.',
          mainActor: '🐜',
          actor2: '🐜',
          actor3: '🤝',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF67E8F9), Color(0xFFFDE68A), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF10B981),
        ),
        StoryPageData(
          pageTitle: 'قُوَّةُ الفَرِيقِ الوَاحِدِ',
          text: 'رَفَعَتِ النَّمْلَاتُ الخَمْسُ حَبَّةَ القَمْحِ مَعاً فِي وَقْتٍ وَاحِدٍ، فَأَصْبَحَتْ خَفِيفَةً كَالرِّيشَةِ!\nسِرْنَ فِي صَفٍّ مُنْتَظِمٍ وَهُنَّ يُنْشِدْنَ: «بِالعَمَلِ وَالنِّظَامِ.. نَحْيَا فِي سَلَامٍ!»',
          mainActor: '🌾',
          actor2: '🐜',
          actor3: '🎶',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'فِي بَيْتِ النَّمْلِ الدَّافِئِ',
          text: 'وَصَلَتِ النَّمْلَاتُ إِلَى مَخْزَنِ القَرْيَةِ وَوَضَعْنَ حَبَّةَ القَمْحِ بِأَمَانٍ.\nشَكَرَتْ مَلِكَةُ النَّمْلِ «نَمُولَةَ» عَلَى ذَكَائِهَا وَنَشَاطِهَا، وَأَعْطَتْهَا وِسَامَ الاجْتِهَادِ.',
          mainActor: '🏅',
          actor2: '🐜',
          actor3: '❤️',
          skyElement: '🌈',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFDE047), Color(0xFF86EFAC)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'دَرْسٌ لِلْجَرَادَةِ',
          text: 'وَعِنْدَمَا جَاءَ المَطَرُ، شَعَرَتِ الجَرَادَةُ بِالجُوعِ، فَقَدَّمَتْ لَهَا «نَمُولَةُ» بَعْضَ القَمْحِ بِكَرَمٍ.\nتَعَلَّمَتِ الجَرَادَةُ أَنَّ الاجْتِهَادَ وَالتَّخْطِيطَ هُمَا سِرُّ السَّعَادَةِ وَالأَمَانِ.',
          mainActor: '🐜',
          actor2: '🦗',
          actor3: '🌟',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFBCFE8), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
      ],
    ),
    StoryBookItem(
      title: 'السُّلَحْفَاةُ الأَمِينَةُ وَالكَنْزُ',
      englishTitle: 'الصِّدْقُ وَالأَمَانَةُ',
      moral: 'الحِكْمَةُ: الأَمَانَةُ صِفَةٌ عَظِيمَةٌ تُحِبُّهَا القُلُوبُ، وَمَنْ يَرُدُّ الحَقَّ إِلَى أَصْحَابِهِ يُبَارِكُ اللهُ لَهُ!',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFF0284C7),
      quiz: StoryQuestionData(
        question: 'مَاذَا فَعَلَتِ السُّلَحْفَاةُ «سَلْمَى» عِنْدَمَا وَجَدَتْ كِيسَ البُنْدُقِ المَفْقُودَ؟',
        options: [
          'أَكَلَتِ البُنْدُقَ كُلَّهُ وَحْدَهَا 🌰',
          'بَحَثَتْ عَنْ صَاحِبِهِ بِأَمَانَةٍ وَرَدَّتْهُ إِلَى السِّنْجَابِ كَامِلاً 🐢🎒',
          'رَمَتِ الكِيسَ فِي النَّهْرِ 🌊',
        ],
        correctIndex: 1,
      ),
      pages: [
        StoryPageData(
          pageTitle: 'نُزْهَةٌ بِجَانِبِ النَّهْرِ',
          text: 'كَانَتِ السُّلَحْفَاةُ الطَّيِّبَةُ «سَلْمَى» تَمْشِي بِهُدُوءٍ عَلَى ضِفَّةِ النَّهْرِ الصَّافِي تَتَأَمَّلُ السَّمَكَ الصَّغِيرَ.\nكَانَتْ «سَلْمَى» مَعْرُوفَةً بَيْنَ جَمِيعِ حَيَوَانَاتِ الغَابَةِ بِصِدْقِهَا وَأَمَانَتِهَا وَحُبِّهَا لِلْخَيْرِ.',
          mainActor: '🐢',
          actor2: '🐟',
          actor3: '🌊',
          skyElement: '☀️',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFCCFBF1)],
          hillColor: Color(0xFF10B981),
        ),
        StoryPageData(
          pageTitle: 'الكِيسُ المُلَوَّنُ المَفْقُودُ',
          text: 'فَجْأَةً، رَأَتْ «سَلْمَى» كِيساً مُلَوَّناً جَمِيلاً مَلِيئاً بِالبُنْدُقِ وَاللَّوْزِ اللَّذِيذِ مَوْضُوعاً تَحْتَ شَجَرَةِ البَلُّوطِ!\nنَظَرَتْ حَوْلَهَا فَلَمْ تَجِدْ أَحَداً، فَقَالَتْ: «لَقَدْ نَسِيَهُ أَحَدُ الأَصْدِقَاءِ هُنَا، يَجِبُ أَنْ أَبْحَثَ عَنْ صَاحِبِهِ!»',
          mainActor: '🎒',
          actor2: '🐢',
          actor3: '🌰',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'سُؤَالُ البَطَّةِ البَيْضَاءِ',
          text: 'حَمَلَتِ السُّلَحْفَاةُ الكِيسَ بِأَمَانَةٍ وَسَارَتْ تَبْحَثُ عَنْ صَاحِبِهِ.\nقَابَلَتِ البَطَّةَ البَيْضَاءَ فَسَأَلَتْهَا: «هَلْ هَذَا الكِيسُ لَكِ يَا بَطَّةُ؟».\nقَالَتِ البَطَّةُ: «لَا يَا سَلْمَى، جَزَاكِ اللهُ خَيْراً عَلَى أَمَانَتِكِ!»',
          mainActor: '🦆',
          actor2: '🐢',
          actor3: '💬',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'سُؤَالُ الغَزَالِ السَّرِيعِ',
          text: 'ثُمَّ قَابَلَتْ «سَلْمَى» الغَزَالَ السَّرِيعَ فَسَأَلَتْهُ: «هَلْ أَضَعْتَ كِيسَ طَعَامٍ يَا صَدِيقِي؟».\nابْتَسَمَ الغَزَالُ وَقَالَ: «لَا يَا سَلْمَى، أَنَا آكُلُ العُشْبَ الأَخْضَرَ، رُبَّمَا يَكُونُ لِلسِّنْجَابِ الصَّغِيرِ!»',
          mainActor: '🦌',
          actor2: '🐢',
          actor3: '🌿',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF67E8F9), Color(0xFFFDE68A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'بُكَاءُ السِّنْجَابِ الصَّغِيرِ',
          text: 'تَابَعَتِ السُّلَحْفَاةُ المَسِيرَ حَتَّى سَمِعَتْ صَوْتَ بُكَاءٍ خَفِيفٍ عِنْدَ الشَّجَرَةِ الكَبِيرَةِ!\nكَانَ السِّنْجَابُ الصَّغِيرُ يَبْحَثُ بِحُزْنٍ وَيَقُولُ: «أَيْنَ ذَهَبَ كِيسُ البُنْدُقِ الَّذِي جَمَعْتُهُ لِإِخْوَتِي الصِّغَارِ؟»',
          mainActor: '🐿️',
          actor2: '💧',
          actor3: '🌳',
          skyElement: '⛅',
          skyGradient: [Color(0xFF93C5FD), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF15803D),
        ),
        StoryPageData(
          pageTitle: 'رَدُّ الأَمَانَةِ إِلَى صَاحِبِهَا',
          text: 'اقْتَرَبَتْ «سَلْمَى» بِابْتِسَامَةٍ دَافِئَةٍ وَقَالَتْ: «لَا تَحْزَنْ يَا صَدِيقِي، هَا هُوَ كِيسُكَ كَامِلاً لَمْ يَنْقُصْ مِنْهُ شَيْءٌ!».\nقَفَزَ السِّنْجَابُ مِنَ الفَرَحِ وَاحْتَضَنَ السُّلَحْفَاةَ شَاكِراً لَهَا أَمَانَتَهَا العَظِيمَةَ.',
          mainActor: '🐢',
          actor2: '🐿️',
          actor3: '🎒',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'مُكَافَأَةُ الصِّدْقِ وَالأَمَانَةِ',
          text: 'فَتَحَ السِّنْجَابُ الكِيسَ وَقَدَّمَ لِلسُّلَحْفَاةِ أَطْيَبَ الثِّمَارِ وَقَالَ: «أَنْتِ أَصْدَقُ صَدِيقَةٍ فِي الغَابَةِ يَا سَلْمَى!».\nفَرِحَتْ «سَلْمَى» لِأَنَّهَا أَدْخَلَتِ السُّرُورَ عَلَى قَلْبِ صَدِيقِهَا.',
          mainActor: '🌰',
          actor2: '🐢',
          actor3: '❤️',
          skyElement: '🌈',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFDE047), Color(0xFF86EFAC)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'قُدْوَةٌ لِلْجَمِيعِ',
          text: 'انْتَشَرَتْ قِصَّةُ أَمَانَةِ «سَلْمَى» فِي كُلِّ الغَابَةِ، وَأَصْبَحَ الجَمِيعُ يَثِقُونَ بِهَا وَيُحِبُّونَهَا.\nوَتَعَلَّمَ الصِّغَارُ أَنَّ الأَمَانَةَ تَجْعَلُ الإِنْسَانَ مَحْبُوباً عِنْدَ اللهِ وَعِنْدَ النَّاسِ.',
          mainActor: '🏆',
          actor2: '🐢',
          actor3: '🌟',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFBCFE8), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
      ],
    ),
    StoryBookItem(
      title: 'العُصْفُورُ النَّظِيفُ وَالغَابَةُ',
      englishTitle: 'النَّظَافَةُ وَحِمَايَةُ البِيئَةِ',
      moral: 'الحِكْمَةُ: النَّظَافَةُ مِنَ الإِيمَانِ، وَالمُحَافَظَةُ عَلَى بِيئَتِنَا تَجْعَلُ الدُّنْيَا جَمِيلَةً وَصِحِّيَّةً لِلْجَمِيعِ!',
      imagePath: 'assets/images/card_songs.png',
      color: Color(0xFF10B981),
      quiz: StoryQuestionData(
        question: 'أَيْنَ يَجِبُ أَنْ نَضَعَ القُشُورَ وَالأَوْرَاقَ لِنُحَافِظَ عَلَى نَظَافَةِ البِيئَةِ؟',
        options: [
          'نَرْمِيهَا عَلَى العُشْبِ وَفِي الشَّارِعِ 🍂',
          'نَضَعُهَا فِي سَلَّةِ المُهْمَلَاتِ المُخَصَّصَةِ لَهَا 🗑️✨',
          'نَتْرُكُهَا تَحْتَ الأَشْجَارِ 🌳',
        ],
        correctIndex: 1,
      ),
      pages: [
        StoryPageData(
          pageTitle: 'عُشُّ العُصْفُورِ الجَمِيلُ',
          text: 'فَوْقَ غُصْنٍ أَخْضَرَ مُزْهِرٍ، عَاشَ العُصْفُورُ الصَّغِيرُ «زَقْزُوقٌ» فِي عُشٍّ نَظِيفٍ وَمُرَتَّبٍ.\nكَانَ «زَقْزُوقٌ» يُحِبُّ النَّظَافَةَ كَثِيراً، فَيُرَتِّبُ رِيشَهُ كُلَّ صَبَاحٍ وَيُحَافِظُ عَلَى جَمَالِ حَدِيقَتِهِ.',
          mainActor: '🐤',
          actor2: '🌺',
          actor3: '✨',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'مَنْظَرٌ مُحْزِنٌ عِنْدَ البُحَيْرَةِ',
          text: 'طَارَ «زَقْزُوقٌ» إِلَى البُحَيْرَةِ الزَّرْقَاءِ، فَرَأَى بَعْضَ الأَوْرَاقِ وَالقُشُورِ مَرْمِيَّةً عَلَى العُشْبِ الأَخْضَرِ!\nحَزِنَ العُصْفُورُ وَقَالَ: «مَنْ رَمَى هَذِهِ القُمَامَةَ هُنَا؟ إِنَّهَا تُشَوِّهُ جَمَالَ غَابَتِنَا!»',
          mainActor: '🐤',
          actor2: '🍂',
          actor3: '💧',
          skyElement: '⛅',
          skyGradient: [Color(0xFFCBD5E1), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF15803D),
        ),
        StoryPageData(
          pageTitle: 'نَصِيحَةٌ لَطِيفَةٌ لِلثَّعْلَبِ الصَّغِيرِ',
          text: 'شَاهَدَ «زَقْزُوقٌ» الثَّعْلَبَ الصَّغِيرَ يَأْكُلُ مَوْزَةً ثُمَّ يَرْمِي قِشْرَتَهَا عَلَى الأَرْضِ!\nنَزَلَ العُصْفُورُ وَقَالَ لَهُ بِلُطْفٍ: «يَا صَدِيقِي، رَمْيُ القُشُورِ عَلَى الأَرْضِ قَدْ يُؤْذِي مَنْ يَمْشِي، وَيُفْسِدُ نَظَافَةَ المَكَانِ!»',
          mainActor: '🦊',
          actor2: '🐤',
          actor3: '🍌',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'اعْتِذَارُ الثَّعْلَبِ الصَّغِيرِ',
          text: 'خَجِلَ الثَّعْلَبُ الصَّغِيرُ وَقَالَ: «أَنْتَ عَلَى حَقٍّ يَا زَقْزُوقُ، لَمْ أَنْتَبِهْ لِذَلِكَ! سَأَرْفَعُ القِشْرَةَ فَوْراً وَأَضَعُهَا فِي سَلَّةِ المُهْمَلَاتِ».\nفَرِحَ العُصْفُورُ بِاسْتِجَابَةِ صَدِيقِهِ السَّرِيعَةِ.',
          mainActor: '🦊',
          actor2: '🗑️',
          actor3: '👏',
          skyElement: '☀️',
          skyGradient: [Color(0xFF67E8F9), Color(0xFFCCFBF1), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF10B981),
        ),
        StoryPageData(
          pageTitle: 'حَمْلَةُ نَظَافَةِ الغَابَةِ',
          text: 'اتَّفَقَ «زَقْزُوقٌ» وَالثَّعْلَبُ وَالأَرْنَبُ عَلَى تَنْظِيفِ ضِفَّةِ البُحَيْرَةِ مَعاً.\nجَمَعُوا كُلَّ الأَوْرَاقِ وَالأَغْصَانِ اليَابِسَةِ، وَوَضَعُوهَا فِي الأَمَاكِنِ المُخَصَّصَةِ لَهَا بِنَشَاطٍ وَسُرُورٍ.',
          mainActor: '🐤',
          actor2: '🐰',
          actor3: '🦊',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFDE68A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'زِرَاعَةُ الأَزْهَارِ المُلَوَّنَةِ',
          text: 'وَبَعْدَ أَنْ أَصْبَحَ المَكَانُ نَظِيفاً لَامِعاً، زَرَعَ الأَصْدِقَاءُ أَزْهَاراً حَمْرَاءَ وَصَفْرَاءَ حَوْلَ البُحَيْرَةِ، وَسَقَوْهَا بِالمَاءِ العَذْبِ.',
          mainActor: '🌷',
          actor2: '🌻',
          actor3: '🦋',
          skyElement: '🌈',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFDE047), Color(0xFF86EFAC)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'عَوْدَةُ الفَرَاشَاتِ وَالنَّحْلِ',
          text: 'فَرِحَتِ الفَرَاشَاتُ وَالنَّحْلَاتُ بِالأَزْهَارِ الجَدِيدَةِ وَالمَاءِ الصَّافِي، وَعَادَتْ تُحَلِّقُ فَوْقَ البُحَيْرَةِ فِي مَنْظَرٍ يَسُرُّ النَّاظِرِينَ!',
          mainActor: '🐝',
          actor2: '🦋',
          actor3: '🌸',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'شِعَارُ الغَابَةِ الجَمِيلَةِ',
          text: 'وَضَعَ الأَصْدِقَاءُ لَافِتَةً جَمِيلَةً كُتِبَ عَلَيْهَا: «النَّظَافَةُ مِنَ الإِيمَانِ.. حَافِظُوا عَلَى جَمَالِ غَابَتِنَا!».\nوَعَاشَ الجَمِيعُ فِي بِيئَةٍ نَظِيفَةٍ صِحِّيَّةٍ مَلِيئَةٍ بِالسَّعَادَةِ.',
          mainActor: '🌍',
          actor2: '🐤',
          actor3: '❤️',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFBCFE8), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
      ],
    ),
    StoryBookItem(
      title: 'القِطُّ الصَّغِيرُ وَآدَابُ الطَّعَامِ',
      englishTitle: 'الآدَابُ اليَوْمِيَّةُ وَالاحْتِرَامُ',
      moral: 'الحِكْمَةُ: التَّسْمِيَةُ قَبْلَ الطَّعَامِ وَالحَمْدُ بَعْدَهُ وَالأَكْلُ بِأَدَبٍ تَجْعَلُ الطِّفْلَ مُهَذَّباً وَمَحْبُوباً!',
      imagePath: 'assets/images/owl_mascot.png',
      color: Color(0xFFEC4899),
      quiz: StoryQuestionData(
        question: 'مَاذَا نَقُولُ قَبْلَ أَنْ نَبْدَأَ بِتَنَاوُلِ الطَّعَامِ؟',
        options: [
          'نَقُولُ: بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ، وَنَأْكُلُ بِاليَمِينِ 🤲✨',
          'نَبْدَأُ الأَكْلَ بِسُرْعَةٍ دُونَ غَسْلِ اليَدَيْنِ 🍽️',
          'نَأْخُذُ الطَّعَامَ مِنْ طَبَقِ أُخْتِنَا 🐱',
        ],
        correctIndex: 0,
      ),
      pages: [
        StoryPageData(
          pageTitle: 'مَائِدَةُ الغَدَاءِ الشَّهِيَّةُ',
          text: 'عَادَ القِطُّ الصَّغِيرُ «مِشْمِشٌ» مِنَ المَدْرَسَةِ جَائِعاً بَعْدَ يَوْمٍ مَلِيءٍ بِالعِلْمِ وَاللَّعِبِ.\nأَعَدَّتْ لَهُ أُمُّهُ مَائِدَةً لَذِيذَةً مِنَ السَّمَكِ المَشْوِيِّ وَالحَلِيبِ الدَّافِئِ وَالفَوَاكِهِ الطَّازَجَةِ.',
          mainActor: '🐱',
          actor2: '🐟',
          actor3: '🥛',
          skyElement: '☀️',
          skyGradient: [Color(0xFFFBCFE8), Color(0xFFFEF08A), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'غَسْلُ اليَدَيْنِ أَوَّلاً',
          text: 'أَرَادَ «مِشْمِشٌ» أَنْ يَبْدَأَ الأَكْلَ بِسُرْعَةٍ، فَذَكَّرَتْهُ أُمُّهُ بِلُطْفٍ: «يَا بُنَيَّ، هَلْ غَسَلْتَ يَدَيْكَ بِالمَاءِ وَالصَّابُونِ قَبْلَ الطَّعَامِ؟».\nابْتَسَمَ «مِشْمِشٌ» وَأَسْرَعَ لِيَغْسِلَ يَدَيْهِ جَيِّداً لِيَحْمِيَ نَفْسَهُ مِنَ الجَرَاثِيمِ.',
          mainActor: '🧼',
          actor2: '🐱',
          actor3: '💧',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'قَوْلُ «بِسْمِ اللهِ»',
          text: 'جَلَسَ «مِشْمِشٌ» بِأَدَبٍ عَلَى الكُرْسِيِّ وَقَالَ بِصَوْتٍ وَاضِحٍ: «بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ».\nقَالَتِ الأُمُّ: «أَحْسَنْتَ يَا بُنَيَّ، التَّسْمِيَةُ تَجْلِبُ البَرَكَةَ فِي الطَّعَامِ!»',
          mainActor: '🐱',
          actor2: '✨',
          actor3: '💛',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFDE68A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'الأَكْلُ بِاليَمِينِ وَمِمَّا يَلِينَا',
          text: 'بَدَأَ «مِشْمِشٌ» يَأْكُلُ بِيَدِهِ اليُمْنَى بِهُدُوءٍ، وَيَأْخُذُ مِنَ الطَّعَامِ الَّذِي أَمَامَهُ دُونَ أَنْ يَمُدَّ يَدَهُ إِلَى طَبَقِ أُخْتِهِ الصَّغِيرَةِ.',
          mainActor: '🍽️',
          actor2: '🐱',
          actor3: '🍎',
          skyElement: '🌤️',
          skyGradient: [Color(0xFF67E8F9), Color(0xFFCCFBF1), Color(0xFFDCFCE7)],
          hillColor: Color(0xFF10B981),
        ),
        StoryPageData(
          pageTitle: 'عَدَمُ الإِسْرَافِ فِي الطَّعَامِ',
          text: 'وَضَعَ «مِشْمِشٌ» فِي طَبَقِهِ كَمِّيَّةً مُنَاسِبَةً عَلَى قَدْرِ حَاجَتِهِ، فَأَكَلَهَا كُلَّهَا وَلَمْ يَتْرُكْ شَيْئاً يُرْمَى، لِأَنَّ الطَّعَامَ نِعْمَةٌ كَبِيرَةٌ مِنَ اللهِ.',
          mainActor: '🐱',
          actor2: '🍌',
          actor3: '🌟',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'شُكْرُ الأُمِّ وَحَمْدُ اللهِ',
          text: 'وَبَعْدَ أَنِ انْتَهَى «مِشْمِشٌ» مِنْ طَعَامِهِ، رَفَعَ يَدَيْهِ وَقَالَ: «الحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا»، ثُمَّ قَالَ لِأُمِّهِ: «شُكْراً يَا أُمِّي عَلَى الطَّعَامِ اللَّذِيذِ!»',
          mainActor: '🤲',
          actor2: '🐱',
          actor3: '❤️',
          skyElement: '🌈',
          skyGradient: [Color(0xFF38BDF8), Color(0xFFFDE047), Color(0xFF86EFAC)],
          hillColor: Color(0xFF16A34A),
        ),
        StoryPageData(
          pageTitle: 'مُسَاعَدَةُ الأُمِّ فِي التَّرْتِيبِ',
          text: 'لَمْ يَتْرُكْ «مِشْمِشٌ» طَبَقَهُ عَلَى المَائِدَةِ، بَلْ حَمَلَهُ بِأَدَبٍ إِلَى المَطْبَخِ لِيُسَاعِدَ أُمَّهُ فِي تَرْتِيبِ المَكَانِ.',
          mainActor: '🐱',
          actor2: '👏',
          actor3: '✨',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFBCFE8), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
        StoryPageData(
          pageTitle: 'وِسَامُ الطِّفْلِ المُهَذَّبِ',
          text: 'قَبَّلَتِ الأُمُّ «مِشْمِشاً» وَقَالَتْ لَهُ بِفَخْرٍ: «أَنْتَ طِفْلٌ مُهَذَّبٌ وَرَائِعٌ تَلْتَزِمُ بِآدَابِ الإِسْلَامِ الجَمِيلَةِ!».\nوَتَعَلَّمَ الصِّغَارُ أَنَّ الآدَابَ الجَمِيلَةَ تَزِيدُ الطِّفْلَ جَمَالاً وَحُبّاً.',
          mainActor: '👑',
          actor2: '🐱',
          actor3: '🌟',
          skyElement: '☀️',
          skyGradient: [Color(0xFF7DD3FC), Color(0xFFFEF08A), Color(0xFFBBF7D0)],
          hillColor: Color(0xFF22C55E),
        ),
      ],
    ),
  ];

  final List<GameCategory> _games = const [
    GameCategory(
      categoryTitle: 'تَحَدِّي المُفْرَدَاتِ',
      englishTitle: 'Vocabulary (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '💧',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFF0284C7),
      questions: [
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «غَدِيرٌ»؟', options: ['نَهْرٌ صَغِيرٌ عَذْبٌ 💧', 'جَبَلٌ كَبِيرٌ ⛰️', 'رِيَاحٌ قَوِيَّةٌ 🌪️'], correctIndex: 0),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «بَاكِراً»؟', options: ['فِي اللَّيْلِ المُتَأَخِّرِ 🌙', 'فِي أَوَّلِ الصَّبَاحِ 🌅', 'عِنْدَ الغُرُوبِ 🌇'], correctIndex: 1),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «مَسْرُورٌ»؟', options: ['فَرِحٌ وَسَعِيدٌ 😊', 'غَاضِبٌ جِدّاً 😠', 'خَائِفٌ 😨'], correctIndex: 0),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «بُسْتَانٌ»؟', options: ['صَحْرَاءُ وَاسِعَةٌ 🏜️', 'بَحْرٌ عَمِيقٌ 🌊', 'حَدِيقَةٌ مَلِيئَةٌ بِالأَشْجَارِ 🌳'], correctIndex: 2),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «عَذْبٌ»؟', options: ['مَالِحٌ جِدّاً 🧂', 'طَيِّبٌ وَنَقِيٌّ 💧', 'سَاخِنٌ 🔥'], correctIndex: 1),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «يَشْدُو»؟', options: ['يُغَنِّي بِصَوْتٍ جَمِيلٍ 🐦', 'يَنَامُ بِعُمْقٍ 😴', 'يَبْكِي 😢'], correctIndex: 0),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «نَسِيمٌ»؟', options: ['عَاصِفَةٌ شَدِيدَةٌ 🌪️', 'مَطَرٌ غَزِيرٌ 🌧️', 'هَوَاءٌ لَطِيفٌ خَفِيفٌ 🍃'], correctIndex: 2),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «شُجَاعٌ»؟', options: ['جَبَانٌ يَخَافُ 😨', 'قَوِيٌّ لَا يَخَافُ 🦁', 'كَسُولٌ 😴'], correctIndex: 1),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «يَتَأَمَّلُ»؟', options: ['يَنْظُرُ وَيُفَكِّرُ بِهُدُوءٍ 🤔', 'يَجْرِي بِسُرْعَةٍ 🏃', 'يَصْرُخُ بِصَوْتٍ عَالٍ 📢'], correctIndex: 0),
        GameQuestion(question: 'مَا مَعْنَى كَلِمَةِ «فَصِيحٌ»؟', options: ['قَلِيلُ الكَلَامِ 🤐', 'بَلِيغٌ وَاضِحُ اللِّسَانِ 🌟', 'سَرِيعُ الغَضَبِ 💢'], correctIndex: 1),
      ],
    ),
    GameCategory(
      categoryTitle: 'تَحَدِّي الأَضْدَادِ',
      englishTitle: 'Antonyms (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '🔄',
      imagePath: 'assets/images/card_songs.png',
      color: Color(0xFFEC4899),
      questions: [
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «كَبِيرٌ»؟', options: ['طَوِيلٌ 📏', 'صَغِيرٌ 🐜', 'عَرِيضٌ ↔️'], correctIndex: 1),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «نَشِيطٌ»؟', options: ['كَسُولٌ 😴', 'سَرِيعٌ ⚡', 'ذَكِيٌّ 🧠'], correctIndex: 0),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «سَعِيدٌ»؟', options: ['فَرِحٌ 😄', 'مُبْتَسِمٌ 😊', 'حَزِينٌ 😢'], correctIndex: 2),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «النُّورُ»؟', options: ['الظَّلَامُ 🌑', 'الشَّمْسُ ☀️', 'الضِّيَاءُ ✨'], correctIndex: 0),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «قَرِيبٌ»؟', options: ['مُجَاوِرٌ 🏠', 'بَعِيدٌ 🔭', 'أَمَامَ ➡️'], correctIndex: 1),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «سَرِيعٌ»؟', options: ['خَفِيفٌ 🪶', 'نَشِيطٌ 🏃', 'بَطِيءٌ 🐢'], correctIndex: 2),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «نَظِيفٌ»؟', options: ['مُتَّسِخٌ 🧹', 'جَمِيلٌ 🌸', 'لَامِعٌ ✨'], correctIndex: 0),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «حَارٌّ»؟', options: ['دَافِئٌ ☀️', 'بَارِدٌ ❄️', 'مُشْتَعِلٌ 🔥'], correctIndex: 1),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «صِدْقٌ»؟', options: ['أَمَانَةٌ 🤝', 'وَعْدٌ 📜', 'كَذِبٌ ❌'], correctIndex: 2),
        GameQuestion(question: 'مَا ضِدُّ كَلِمَةِ «يَصْعَدُ»؟', options: ['يَنْزِلُ ⬇️', 'يَطِيرُ 🕊️', 'يَقْفِزُ 🦘'], correctIndex: 0),
      ],
    ),
    GameCategory(
      categoryTitle: 'المُفْرَدُ وَالجَمْعُ',
      englishTitle: 'Singular & Plural (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '📚',
      imagePath: 'assets/images/owl_mascot.png',
      color: Color(0xFF8B5CF6),
      questions: [
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «كِتَابٌ»؟', options: ['كُتُبٌ 📚', 'مَكْتَبَةٌ 🏛️', 'كَاتِبٌ ✍️'], correctIndex: 0),
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «شَجَرَةٌ»؟', options: ['غَابَةٌ 🌲', 'وَرَقَةٌ 🍃', 'أَشْجَارٌ 🌳'], correctIndex: 2),
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «عُصْفُورٌ»؟', options: ['عُشٌّ 🪺', 'عَصَافِيرُ 🐦', 'رِيشَةٌ 🪶'], correctIndex: 1),
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «نَجْمٌ»؟', options: ['نُجُومٌ ⭐', 'سَمَاءٌ 🌌', 'قَمَرٌ 🌙'], correctIndex: 0),
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «بَحْرٌ»؟', options: ['نَهْرٌ 💧', 'سَفِينَةٌ 🚢', 'بِحَارٌ 🌊'], correctIndex: 2),
        GameQuestion(question: 'مَا مُفْرَدُ كَلِمَةِ «أَزْهَارٌ»؟', options: ['بُسْتَانٌ 🏡', 'زَهْرَةٌ 🌺', 'عِطْرٌ 🌸'], correctIndex: 1),
        GameQuestion(question: 'مَا مُفْرَدُ كَلِمَةِ «أَصْدِقَاءُ»؟', options: ['صَدِيقٌ 🤝', 'أَخٌ 👦', 'جَارٌ 🏘️'], correctIndex: 0),
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «قَلَمٌ»؟', options: ['دَفْتَرٌ 📓', 'حِبْرٌ 🖋️', 'أَقْلَامٌ ✏️'], correctIndex: 2),
        GameQuestion(question: 'مَا جَمْعُ كَلِمَةِ «مَدْرَسَةٌ»؟', options: ['فَصْلٌ 🪑', 'مَدَارِسُ 🏫', 'مُعَلِّمٌ 👨‍🏫'], correctIndex: 1),
        GameQuestion(question: 'مَا مُفْرَدُ كَلِمَةِ «أَقْمَارٌ»؟', options: ['قَمَرٌ 🌙', 'شَمْسٌ ☀️', 'كَوْكَبٌ 🪐'], correctIndex: 0),
      ],
    ),
    GameCategory(
      categoryTitle: 'أَصْوَاتُ الطَّبِيعَةِ',
      englishTitle: 'Nature Sounds (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '🍃',
      imagePath: 'assets/images/card_songs.png',
      color: Color(0xFF059669),
      questions: [
        GameQuestion(question: 'مَا صَوْتُ أَوْرَاقِ الشَّجَرِ؟', options: ['زَئِيرٌ 🦁', 'حَفِيفٌ 🍃', 'خَرِيرٌ 🌊'], correctIndex: 1),
        GameQuestion(question: 'مَا صَوْتُ المَاءِ الجَارِي؟', options: ['طَنِينٌ 🐝', 'صَهِيلٌ 🐴', 'خَرِيرٌ 🌊'], correctIndex: 2),
        GameQuestion(question: 'مَا صَوْتُ الأَسَدِ؟', options: ['زَئِيرٌ 🦁', 'مُوَاءٌ 🐱', 'هَدِيلٌ 🕊️'], correctIndex: 0),
        GameQuestion(question: 'مَا صَوْتُ العُصْفُورِ؟', options: ['قَصْفٌ ⛈️', 'زَقْزَقَةٌ 🐦', 'صَفِيرٌ 🌬️'], correctIndex: 1),
        GameQuestion(question: 'مَا صَوْتُ الرِّيَاحِ القَوِيَّةِ؟', options: ['صَفِيرٌ 🌬️', 'خَرِيرٌ 💧', 'حَفِيفٌ 🌿'], correctIndex: 0),
        GameQuestion(question: 'مَا صَوْتُ النَّحْلَةِ؟', options: ['زَئِيرٌ 🦁', 'صَهِيلٌ 🐴', 'طَنِينٌ 🐝'], correctIndex: 2),
        GameQuestion(question: 'مَا صَوْتُ الرَّعْدِ فِي السَّمَاءِ؟', options: ['هَدِيلٌ 🕊️', 'قَصْفٌ ⛈️', 'مُوَاءٌ 🐱'], correctIndex: 1),
        GameQuestion(question: 'مَا صَوْتُ الحِصَانِ؟', options: ['صَهِيلٌ 🐴', 'زَقْزَقَةٌ 🐦', 'طَنِينٌ 🐝'], correctIndex: 0),
        GameQuestion(question: 'مَا صَوْتُ القِطِّ الصَّغِيرِ؟', options: ['زَئِيرٌ 🦁', 'حَفِيفٌ 🍃', 'مُوَاءٌ 🐱'], correctIndex: 2),
        GameQuestion(question: 'مَا صَوْتُ الحَمَامَةِ؟', options: ['قَصْفٌ ⛈️', 'هَدِيلٌ 🕊️', 'صَهِيلٌ 🐴'], correctIndex: 1),
      ],
    ),
    GameCategory(
      categoryTitle: 'الإِشَارَةُ وَالضَّمَائِرُ',
      englishTitle: 'Demonstratives (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '👉',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFFD97706),
      questions: [
        GameQuestion(question: 'أَكْمِلْ: «..... وَلَدٌ مُهَذَّبٌ»', options: ['هَذَا 👦', 'هَذِهِ 👧', 'هَؤُلَاءِ 👫'], correctIndex: 0),
        GameQuestion(question: 'أَكْمِلْ: «..... بِنْتٌ ذَكِيَّةٌ»', options: ['هَذَا 👦', 'هَذِهِ 👧', 'ذَلِكَ 🌙'], correctIndex: 1),
        GameQuestion(question: 'أَكْمِلْ: «..... أَطْفَالٌ نَشِيطُونَ»', options: ['هَذَا 👦', 'تِلْكَ ☀️', 'هَؤُلَاءِ 👧👦'], correctIndex: 2),
        GameQuestion(question: 'أَكْمِلْ: «..... قَمَرٌ مُنِيرٌ فِي السَّمَاءِ»', options: ['ذَلِكَ 🌙', 'تِلْكَ ☀️', 'هَذِهِ 🌸'], correctIndex: 0),
        GameQuestion(question: 'أَكْمِلْ: «..... شَمْسٌ مُشْرِقَةٌ»', options: ['هَذَا 🌳', 'تِلْكَ ☀️', 'هَذَانِ 📚'], correctIndex: 1),
        GameQuestion(question: 'أَكْمِلْ: «..... أُحِبُّ القِرَاءَةَ»', options: ['أَنَا 📖', 'نَحْنُ 🤝', 'هُمْ 👥'], correctIndex: 0),
        GameQuestion(question: 'أَكْمِلْ: «..... نَتَعَاوَنُ فِي الخَيْرِ»', options: ['أَنَا 🙋', 'هِيَ 👧', 'نَحْنُ 🤝'], correctIndex: 2),
        GameQuestion(question: 'أَكْمِلْ: «..... تِلْمِيذٌ مُجْتَهِدٌ»', options: ['هِيَ 👧', 'هُوَ 🎓', 'نَحْنُ 👫'], correctIndex: 1),
        GameQuestion(question: 'أَكْمِلْ: «..... مُعَلِّمَةٌ رَائِعَةٌ»', options: ['هِيَ 👩‍🏫', 'هُوَ 👨‍🏫', 'أَنْتُمْ 👥'], correctIndex: 0),
        GameQuestion(question: 'أَكْمِلْ: «..... كِتَابَانِ مُفِيدَانِ»', options: ['هَذِهِ 📖', 'هَؤُلَاءِ 👫', 'هَذَانِ 📚'], correctIndex: 2),
      ],
    ),
    GameCategory(
      categoryTitle: 'عَالَمُ الحَيَوَانِ',
      englishTitle: 'Animal World (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '🦁',
      imagePath: 'assets/images/owl_mascot.png',
      color: Color(0xFFEA580C),
      questions: [
        GameQuestion(question: 'مَا الحَيَوَانُ المُلَقَّبُ بِـ «سَفِينَةِ الصَّحْرَاءِ»؟', options: ['الحِصَانُ 🐴', 'الجَمَلُ 🐪', 'الأَرْنَبُ 🐰'], correctIndex: 1),
        GameQuestion(question: 'مَا الطَّائِرُ الَّذِي يُضْرَبُ بِهِ المَثَلُ فِي الحِكْمَةِ؟', options: ['البُومَةُ 🦉', 'البَطَّةُ 🦆', 'الدِّيكُ 🐓'], correctIndex: 0),
        GameQuestion(question: 'مَا الحَشَرَةُ النَّشِيطَةُ الَّتِي تَصْنَعُ العَسَلَ؟', options: ['النَّمْلَةُ 🐜', 'الفَرَاشَةُ 🦋', 'النَّحْلَةُ 🐝'], correctIndex: 2),
        GameQuestion(question: 'مَا الحَيَوَانُ البَطِيءُ الَّذِي يَحْمِلُ بَيْتَهُ عَلَى ظَهْرِهِ؟', options: ['السُّلَحْفَاةُ 🐢', 'القُنْفُذُ 🦔', 'السِّنْجَابُ 🐿️'], correctIndex: 0),
        GameQuestion(question: 'مَا أَطْوَلُ الحَيَوَانَاتِ رَقَبَةً؟', options: ['الغَزَالُ 🦌', 'الزَّرَافَةُ 🦒', 'الفِيلُ 🐘'], correctIndex: 1),
        GameQuestion(question: 'مَا الحَيَوَانُ الضَّخْمُ ذُو الخُرْطُومِ الطَّوِيلِ؟', options: ['الدُّبُّ 🐻', 'الأَسَدُ 🦁', 'الفِيلُ 🐘'], correctIndex: 2),
        GameQuestion(question: 'أَيْنَ تَعِيشُ الأَسْمَاكُ؟', options: ['فِي المَاءِ 🐟', 'فَوْقَ الشَّجَرِ 🌳', 'فِي الصَّحْرَاءِ 🏜️'], correctIndex: 0),
        GameQuestion(question: 'مَا الحَيَوَانُ الَّذِي يُحِبُّ الجَزَرَ وَيَقْفِزُ بِسُرْعَةٍ؟', options: ['الثَّعْلَبُ 🦊', 'الأَرْنَبُ 🐰', 'القِطُّ 🐱'], correctIndex: 1),
        GameQuestion(question: 'مَا الحَشَرَةُ المُلَوَّنَةُ الَّتِي تَطِيرُ فَوْقَ الأَزْهَارِ؟', options: ['الجَرَادَةُ 🦗', 'النَّمْلَةُ 🐜', 'الفَرَاشَةُ 🦋'], correctIndex: 2),
        GameQuestion(question: 'مَا الحَيَوَانُ المُلَقَّبُ بِـ «مَلِكِ الغَابَةِ»؟', options: ['الأَسَدُ 🦁', 'الذِّئْبُ 🐺', 'القِرْدُ 🐒'], correctIndex: 0),
      ],
    ),
    GameCategory(
      categoryTitle: 'تَحَدِّي الفُصْحَى',
      englishTitle: 'Classical Arabic (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '🌟',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFFF59E0B),
      questions: [
        GameQuestion(question: 'أَيُّ جُمْلَةٍ بِالعَرَبِيَّةِ الفُصْحَى؟', options: ['الولد راح بدري', 'ذَهَبَ الطِّفْلُ مُبَكِّراً 🌟', 'أيمتى رح نلعب؟'], correctIndex: 1),
        GameQuestion(question: 'كَيْفَ نَقُولُ بِالفُصْحَى: «عايز أشرب ميه»؟', options: ['أُرِيدُ أَنْ أَشْرَبَ المَاءَ 💧', 'بدي اشرب مي', 'هات ميه بسرعة'], correctIndex: 0),
        GameQuestion(question: 'كَيْفَ نَقُولُ بِالفُصْحَى: «الجو حلو النهارده»؟', options: ['الجو كويس دلوقتي', 'الدنيا حر أوي', 'الجَوُّ جَمِيلٌ اليَوْمَ ☀️'], correctIndex: 2),
        GameQuestion(question: 'أَيُّ جُمْلَةٍ صَحِيحَةٌ بِالفُصْحَى؟', options: ['القِرَاءَةُ تُنِيرُ العَقْلَ 📖', 'القراية بتفتح المخ', 'اقرا الكتاب ده'], correctIndex: 0),
        GameQuestion(question: 'كَيْفَ نُسَلِّمُ بِالعَرَبِيَّةِ الفُصْحَى؟', options: ['ازيك عامل ايه', 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللهِ 🕌', 'أهلا بيك'], correctIndex: 1),
        GameQuestion(question: 'كَيْفَ نَقُولُ بِالفُصْحَى: «متشكر أوي»؟', options: ['جَزَاكَ اللهُ خَيْراً ✨', 'ميرسي خالص', 'تسلم ايدك'], correctIndex: 0),
        GameQuestion(question: 'أَيُّ كَلِمَةٍ تَدُلُّ عَلَى الفُصْحَى؟', options: ['شباك', 'طاقة', 'نَافِذَةٌ 🪟'], correctIndex: 2),
        GameQuestion(question: 'كَيْفَ نَقُولُ بِالفُصْحَى: «فين كتابي؟»', options: ['كتابى راح فين', 'أَيْنَ كِتَابِي؟ 📚', 'وين الكتاب'], correctIndex: 1),
        GameQuestion(question: 'أَيُّ جُمْلَةٍ بِالفُصْحَى السَّلِيمَةِ؟', options: ['أُحِبُّ لُغَتِي العَرَبِيَّةَ ❤️', 'بحب العربي كتير', 'العربي حلو'], correctIndex: 0),
        GameQuestion(question: 'كَيْفَ نَقُولُ بِالفُصْحَى: «يلا نلعب سوا»؟', options: ['تعالى نلعب', 'خلينا نلعب', 'هَيَّا نَلْعَبْ مَعاً 🎈'], correctIndex: 2),
      ],
    ),
    GameCategory(
      categoryTitle: 'الأَلْوَانُ وَالطَّبِيعَةُ',
      englishTitle: 'Colors & Nature (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '🌈',
      imagePath: 'assets/images/card_songs.png',
      color: Color(0xFF06B6D4),
      questions: [
        GameQuestion(question: 'مَا لَوْنُ السَّمَاءِ الصَّافِيَةِ؟', options: ['أَزْرَقُ 🔵', 'أَحْمَرُ 🔴', 'أَسْوَدُ ⚫'], correctIndex: 0),
        GameQuestion(question: 'مَا لَوْنُ أَوْرَاقِ الشَّجَرِ فِي الرَّبِيعِ؟', options: ['بُنِّيٌّ 🟤', 'أَخْضَرُ 🟢', 'بَنَفْسَجِيٌّ 🟣'], correctIndex: 1),
        GameQuestion(question: 'مَا لَوْنُ الشَّمْسِ المُشْرِقَةِ؟', options: ['أَزْرَقُ 🔵', 'رَمَادِيٌّ ⚪', 'أَصْفَرُ 🟡'], correctIndex: 2),
        GameQuestion(question: 'مَا لَوْنُ الثَّلْجِ وَالحَلِيبِ؟', options: ['أَبْيَضُ ⚪', 'أَخْضَرُ 🟢', 'بُرْتُقَالِيٌّ 🟠'], correctIndex: 0),
        GameQuestion(question: 'مَا لَوْنُ الفَرَاوِلَةِ وَالتُّفَّاحِ؟', options: ['أَزْرَقُ 🔵', 'أَحْمَرُ 🔴', 'أَسْوَدُ ⚫'], correctIndex: 1),
        GameQuestion(question: 'مَا لَوْنُ البُرْتُقَالِ؟', options: ['أَخْضَرُ 🟢', 'أَزْرَقُ 🔵', 'بُرْتُقَالِيٌّ 🟠'], correctIndex: 2),
        GameQuestion(question: 'كَمْ لَوْناً فِي قَوْسِ قُزَحَ؟', options: ['سَبْعَةُ أَلْوَانٍ 🌈', 'لَوْنَانِ فَقَطْ ✌️', 'عِشْرُونَ لَوْناً 🎨'], correctIndex: 0),
        GameQuestion(question: 'مَا لَوْنُ الفَحْمِ وَاللَّيْلِ؟', options: ['أَبْيَضُ ⚪', 'أَسْوَدُ ⚫', 'أَصْفَرُ 🟡'], correctIndex: 1),
        GameQuestion(question: 'مَا الفَصْلُ الَّذِي تَتَفَتَّحُ فِيهِ الأَزْهَارُ؟', options: ['فَصْلُ الشِّتَاءِ ❄️', 'فَصْلُ الخَرِيفِ 🍂', 'فَصْلُ الرَّبِيعِ 🌸'], correctIndex: 2),
        GameQuestion(question: 'مَا الفَصْلُ الَّذِي يَنْزِلُ فِيهِ المَطَرُ وَالبَرْدُ؟', options: ['فَصْلُ الشِّتَاءِ 🌧️', 'فَصْلُ الصَّيْفِ ☀️', 'فَصْلُ الرَّبِيعِ 🌷'], correctIndex: 0),
      ],
    ),
    GameCategory(
      categoryTitle: 'الأَرْقَامُ وَالوَقْتُ',
      englishTitle: 'Numbers & Time (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '⏰',
      imagePath: 'assets/images/owl_mascot.png',
      color: Color(0xFF2563EB),
      questions: [
        GameQuestion(question: 'كَمْ عَدَدُ أَيَّامِ الأُسْبُوعِ؟', options: ['خَمْسَةُ أَيَّامٍ 5️⃣', 'سَبْعَةُ أَيَّامٍ 📅', 'عَشَرَةُ أَيَّامٍ 🔟'], correctIndex: 1),
        GameQuestion(question: 'كَمْ عَدَدُ صَلَوَاتِ المُسْلِمِ فِي اليَوْمِ وَاللَّيْلَةِ؟', options: ['خَمْسُ صَلَوَاتٍ 🕌', 'ثَلَاثُ صَلَوَاتٍ 3️⃣', 'سَبْعُ صَلَوَاتٍ 7️⃣'], correctIndex: 0),
        GameQuestion(question: 'مَا اليَوْمُ الَّذِي يَأْتِي بَعْدَ الخَمِيسِ؟', options: ['يَوْمُ الأَحَدِ 📆', 'يَوْمُ الثُّلَاثَاءِ 🗓️', 'يَوْمُ الجُمُعَةِ 🌟'], correctIndex: 2),
        GameQuestion(question: 'كَمْ عَدَدُ أَصَابِعِ اليَدَيْنِ مَعاً؟', options: ['خَمْسَةُ أَصَابِعَ 🖐️', 'عَشَرَةُ أَصَابِعَ 🙌', 'ثَمَانِيَةُ أَصَابِعَ 8️⃣'], correctIndex: 1),
        GameQuestion(question: 'مَتَى تُشْرِقُ الشَّمْسُ؟', options: ['فِي الصَّبَاحِ 🌅', 'فِي مُنْتَصَفِ اللَّيْلِ 🌃', 'عِنْدَ الفَجْرِ الكَاذِبِ 🌌'], correctIndex: 0),
        GameQuestion(question: 'مَتَى يَظْهَرُ القَمَرُ وَالنُّجُومُ؟', options: ['فِي الظُّهْرِ ☀️', 'فِي الصَّبَاحِ البَاكِرِ 🌤️', 'فِي اللَّيْلِ 🌙'], correctIndex: 2),
        GameQuestion(question: 'كَمْ شَهْراً فِي السَّنَةِ؟', options: ['سِتَّةُ أَشْهُرٍ 6️⃣', 'اثْنَا عَشَرَ شَهْراً 📆', 'عَشَرَةُ أَشْهُرٍ 🔟'], correctIndex: 1),
        GameQuestion(question: 'مَا الرَّقْمُ الَّذِي يَأْتِي بَعْدَ التِّسْعَةِ؟', options: ['عَشَرَةٌ 🔟', 'ثَمَانِيَةٌ 8️⃣', 'سَبْعَةٌ 7️⃣'], correctIndex: 0),
        GameQuestion(question: 'كَمْ عَدَدُ فُصُولِ السَّنَةِ؟', options: ['فَصْلَانِ اثْنَانِ 2️⃣', 'ثَلَاثَةُ فُصُولٍ 3️⃣', 'أَرْبَعَةُ فُصُولٍ 🍂'], correctIndex: 2),
        GameQuestion(question: 'مَا الرَّقْمُ الَّذِي يَسْبِقُ الخَمْسَةَ مُبَاشَرَةً؟', options: ['سِتَّةٌ 6️⃣', 'أَرْبَعَةٌ 4️⃣', 'اثْنَانِ 2️⃣'], correctIndex: 1),
      ],
    ),
    GameCategory(
      categoryTitle: 'الآدَابُ وَالأَخْلَاقُ',
      englishTitle: 'Good Manners (10 Qs)',
      audioFile: 'welcome.mp3',
      emoji: '🤲',
      imagePath: 'assets/images/card_stories.png',
      color: Color(0xFF10B981),
      questions: [
        GameQuestion(question: 'مَاذَا نَقُولُ قَبْلَ أَنْ نَأْكُلَ؟', options: ['بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ 🤲', 'الحَمْدُ لِلَّهِ ✨', 'مَعَ السَّلَامَةِ 👋'], correctIndex: 0),
        GameQuestion(question: 'مَاذَا نَقُولُ بَعْدَ أَنْ نَنْتَهِيَ مِنَ الطَّعَامِ؟', options: ['بِسْمِ اللهِ 🍽️', 'الحَمْدُ لِلَّهِ ✨', 'صَبَاحُ الخَيْرِ ☀️'], correctIndex: 1),
        GameQuestion(question: 'بِأَيِّ يَدٍ نَأْكُلُ وَنَشْرَبُ؟', options: ['بِاليَدِ اليُسْرَى 🤚', 'بِكِلْتَا اليَدَيْنِ 🙌', 'بِاليَدِ اليُمْنَى 🖐️'], correctIndex: 2),
        GameQuestion(question: 'مَاذَا نَفْعَلُ إِذَا وَجَدْنَا شَيْئاً مَفْقُوداً؟', options: ['نَرُدُّهُ إِلَى صَاحِبِهِ بِأَمَانَةٍ 🎒', 'نَأْخُذُهُ لِأَنْفُسِنَا 🤫', 'نَتْرُكُهُ فِي الشَّارِعِ 🛣️'], correctIndex: 0),
        GameQuestion(question: 'أَيْنَ نَضَعُ القُمَامَةَ وَالأَوْرَاقَ؟', options: ['عَلَى العُشْبِ الأَخْضَرِ 🌿', 'فِي سَلَّةِ المُهْمَلَاتِ 🗑️', 'فِي النَّهْرِ 🌊'], correctIndex: 1),
        GameQuestion(question: 'مَاذَا نَقُولُ لِمَنْ قَدَّمَ لَنَا مُسَاعَدَةً؟', options: ['لَا شَيْءَ 🤐', 'وداعاً 👋', 'شُكْراً لَكَ، جَزَاكَ اللهُ خَيْراً ❤️'], correctIndex: 2),
        GameQuestion(question: 'كَيْفَ نَتَحَدَّثُ مَعَ وَالِدَيْنَا وَمُعَلِّمِينَا؟', options: ['بِأَدَبٍ وَاحْتِرَامٍ وَصَوْتٍ هَادِئٍ 🌸', 'بِصَوْتٍ مُرْتَفِعٍ وَغَضَبٍ 📢', 'بِدُونِ انْتِبَاهٍ 🙈'], correctIndex: 0),
        GameQuestion(question: 'مَاذَا نَفْعَلُ قَبْلَ تَنَاوُلِ الطَّعَامِ؟', options: ['نَلْعَبُ بِالتُّرَابِ 🏜️', 'نَغْسِلُ أَيْدِيَنَا بِالمَاءِ وَالصَّابُونِ 🧼', 'نَنَامُ قَلِيلاً 😴'], correctIndex: 1),
        GameQuestion(question: 'مَاذَا نَقُولُ عِنْدَمَا نَعْطِسُ؟', options: ['بِسْمِ اللهِ 🤲', 'سُبْحَانَ اللهِ 🌟', 'الحَمْدُ لِلَّهِ 🤧'], correctIndex: 2),
        GameQuestion(question: 'مَا ثَمَرَةُ الصِّدْقِ وَالأَمَانَةِ؟', options: ['مَحَبَّةُ اللهِ وَمَحَبَّةُ النَّاسِ 🏆', 'الغَضَبُ وَالحُزْنُ 😢', 'فُقْدَانُ الأَصْدِقَاءِ 💔'], correctIndex: 0),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    AudioPlayer.global.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: true,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
    _natureAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _pageTurnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
    _loadProgress();
    Future.delayed(const Duration(milliseconds: 600), () {
      _playAudioTrack('welcome.mp3', _owlBubble);
    });
  }

  @override
  void dispose() {
    _natureAnimCtrl.dispose();
    _pageTurnCtrl.dispose();
    _player.dispose();
    _ambiencePlayer.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }

  Future<File> _getProgressFile() async {
    final Directory filesDir = Directory('${Directory.systemTemp.parent.path}/files');
    if (!await filesDir.exists()) {
      await filesDir.create(recursive: true);
    }
    return File('${filesDir.path}/faseeh_progress.json');
  }

  Future<void> _loadProgress() async {
    try {
      final File file = await _getProgressFile();
      if (!await file.exists()) return;
      final String raw = await file.readAsString();
      if (raw.isEmpty) return;
      final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        if (data['stars'] is num) _stars = (data['stars'] as num).toInt();
        if (data['highScores'] is Map) {
          final Map<String, dynamic> hs = Map<String, dynamic>.from(data['highScores'] as Map);
          _highScores = hs.map((k, v) => MapEntry(k, (v as num).toInt()));
        }
        if (data['ownedAccessories'] is List) {
          final List<String> owned = (data['ownedAccessories'] as List).map((e) => e.toString()).toList();
          if (owned.isNotEmpty) _ownedAccessories = owned;
        }
        if (data['equippedAccessory'] is String && _ownedAccessories.contains(data['equippedAccessory'])) {
          _equippedAccessory = data['equippedAccessory'] as String;
        }
        if (data['storiesDone'] is num) _completedStoriesCount = (data['storiesDone'] as num).toInt();
        if (data['eduGamesDone'] is num) _completedEduGamesCount = (data['eduGamesDone'] as num).toInt();
      });
    } catch (_) {}
  }

  Future<void> _saveProgress() async {
    try {
      final File file = await _getProgressFile();
      final Map<String, dynamic> data = {
        'stars': _stars,
        'highScores': _highScores,
        'ownedAccessories': _ownedAccessories,
        'equippedAccessory': _equippedAccessory,
        'storiesDone': _completedStoriesCount,
        'eduGamesDone': _completedEduGamesCount,
      };
      await file.writeAsString(jsonEncode(data));
    } catch (_) {}
  }

  Future<void> _showParentReportGateDialog() async {
    final TextEditingController ansCtrl = TextEditingController();
    bool unlocked = false;
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            if (!unlocked) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: const Text('🔒 تَقْرِيرُ وَلِيِّ الأَمْرِ وَالمُعَلِّمِ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'لِلْكِبَارِ فَقَطْ: أَجِبْ عَنِ السُّؤَالِ التَّالِي لِفَتْحِ التَّقْرِيرِ ( ٨ + ٧ = ؟ )',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0284C7)),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: ansCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'اكتب الرقم 15 هنا',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      if (errorMsg != null) ...[
                        const SizedBox(height: 8),
                        Text(errorMsg!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('إِلْغَاءٌ', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (ansCtrl.text.trim() == '15') {
                          setDialogState(() {
                            unlocked = true;
                            errorMsg = null;
                          });
                        } else {
                          setDialogState(() => errorMsg = 'الإجابة غير صحيحة، حاول مرة أخرى');
                        }
                      },
                      child: const Text('فَتْحُ التَّقْرِيرِ', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            }

            final List<Map<String, String>> funTitles = [
              {'emoji': '🎈', 'title': 'فَرْقَعَةُ البَالُونَاتِ'},
              {'emoji': '✈️', 'title': 'مُغَامَرَةُ الطَّائِرَةِ'},
              {'emoji': '🐰', 'title': 'قَفَزَاتُ الأَرْنَبِ'},
              {'emoji': '🫧', 'title': 'فَرْقَعَةُ الفُقَاعَاتِ'},
              {'emoji': '🚀', 'title': 'طَائِرَةُ الفَضَاءِ'},
              {'emoji': '🐸', 'title': 'قَفْزَةُ الضِّفْدَعِ'},
            ];

            final String insight = _completedStoriesCount == 0
                ? '💡 تَوْصِيَةٌ: شَجِّعِ الطِّفْلَ عَلَى قِرَاءَةِ قِصَّةٍ وَاحِدَةٍ وَالإِجَابَةِ عَنْ سُؤَالِهَا لِتَنْمِيَةِ الفَهْمِ.'
                : _completedEduGamesCount < 2
                    ? '💡 تَوْصِيَةٌ: جَمِيلٌ! يُنْصَحُ بِمُمَارَسَةِ المَزِيدِ مِنَ الأَلْعَابِ التَّعْلِيمِيَّةِ لِتَقْوِيَةِ المُفْرَدَاتِ.'
                    : '🌟 مُمْتَازٌ! تَقَدُّمُ الطِّفْلِ مُتَوَازِنٌ بَيْنَ القِرَاءَةِ وَالتَّعَلُّمِ وَالمَرَحِ.';

            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                title: const Text('📊 تَقْرِيرُ تَقَدُّمِ الطِّفْلِ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF0F172A))),
                content: SizedBox(
                  width: 480,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _reportStatTile('⭐ النُّجُومُ', '$_stars', const Color(0xFFF59E0B)),
                            const SizedBox(width: 8),
                            _reportStatTile('📖 القِصَصُ', '$_completedStoriesCount', const Color(0xFF8B5CF6)),
                            const SizedBox(width: 8),
                            _reportStatTile('🎓 تَعْلِيمِيَّةٌ', '$_completedEduGamesCount', const Color(0xFF10B981)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F9FF),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
                          ),
                          child: Text(insight, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0369A1))),
                        ),
                        const SizedBox(height: 12),
                        const Text('🏆 أَعْلَى الدَّرَجَاتِ فِي أَلْعَابِ المَرَحِ:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                        const SizedBox(height: 6),
                        ...List.generate(funTitles.length, (int i) {
                          final int best = _highScores['fun_$i'] ?? 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${funTitles[i]['emoji']} ${funTitles[i]['title']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  Text(
                                    best > 0 ? '$best نُقْطَةً' : 'لَمْ تُلْعَبْ بَعْدُ',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: best > 0 ? const Color(0xFF059669) : const Color(0xFF94A3B8)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: () {
                      setState(() {
                        _stars = 25;
                        _highScores.clear();
                        _ownedAccessories = ['none'];
                        _equippedAccessory = 'none';
                        _completedStoriesCount = 0;
                        _completedEduGamesCount = 0;
                      });
                      _saveProgress();
                      setDialogState(() {});
                    },
                    child: const Text('إِعَادَةُ تَعْيِينِ التَّقَدُّمِ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('إِغْلَاقٌ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _reportStatTile(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
          ],
        ),
      ),
    );
  }

  String get _equippedAccessoryEmoji {
    for (final item in _owlAccessories) {
      if (item['id'] == _equippedAccessory) {
        return item['emoji'] as String;
      }
    }
    return '';
  }

  Future<void> _showOwlShopDialog() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('🛍️ مَتْجَرُ البُومَةِ «حَكِيمٍ»', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(14)),
                      child: Text('⭐ $_stars', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF92400E))),
                    ),
                  ],
                ),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _owlAccessories.map((item) {
                        final String id = item['id'] as String;
                        final String name = item['name'] as String;
                        final String emoji = item['emoji'] as String;
                        final int price = item['price'] as int;
                        final bool isOwned = _ownedAccessories.contains(id);
                        final bool isEquipped = _equippedAccessory == id;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isEquipped ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isEquipped ? const Color(0xFF10B981) : const Color(0xFFCBD5E1),
                              width: isEquipped ? 2.5 : 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(emoji.isEmpty ? '🦉' : emoji, style: const TextStyle(fontSize: 28)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    if (!isOwned)
                                      Text('السِّعْرُ: $price ⭐', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                                  ],
                                ),
                              ),
                              if (isEquipped)
                                const Chip(
                                  label: Text('مُرَكَّبٌ ✅', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                                  backgroundColor: Color(0xFF10B981),
                                )
                              else if (isOwned)
                                FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0284C7)),
                                  onPressed: () {
                                    setState(() => _equippedAccessory = id);
                                    setDialogState(() {});
                                    _saveProgress();
                                  },
                                  child: const Text('تَرْكِيبٌ', style: TextStyle(fontWeight: FontWeight.bold)),
                                )
                              else
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _stars >= price ? const Color(0xFFF59E0B) : Colors.grey.shade400,
                                  ),
                                  onPressed: _stars >= price
                                      ? () {
                                          setState(() {
                                            _stars -= price;
                                            _ownedAccessories.add(id);
                                            _equippedAccessory = id;
                                          });
                                          setDialogState(() {});
                                          _saveProgress();
                                          _playAudioTrack('bravo.mp3', '🎉 مَبْرُوكٌ! اشْتَرَيْتَ $name لِلْبُومَةِ حَكِيمٍ!');
                                        }
                                      : null,
                                  child: Text('شِرَاءٌ ($price ⭐)', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('إِغْلَاقٌ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _extractPlaylistId(String rawInput) {
    final String trimmed = rawInput.trim();
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri != null && uri.queryParameters.containsKey('list')) {
      return uri.queryParameters['list']!.trim();
    }
    final RegExp listMatch = RegExp(r'[?&]list=([a-zA-Z0-9_-]+)');
    final Match? m = listMatch.firstMatch(trimmed);
    if (m != null && m.groupCount >= 1) {
      return m.group(1)!;
    }
    return trimmed;
  }

  String? _extractBalancedJsonObject(String source, String marker) {
    int markerIdx = source.indexOf(marker);
    if (markerIdx == -1) return null;
    int braceStart = source.indexOf('{', markerIdx + marker.length);
    if (braceStart == -1) return null;

    int depth = 0;
    bool inString = false;
    bool escaped = false;

    for (int i = braceStart; i < source.length; i++) {
      final int ch = source.codeUnitAt(i);
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (ch == 92) {
          escaped = true;
        } else if (ch == 34) {
          inString = false;
        }
      } else {
        if (ch == 34) {
          inString = true;
        } else if (ch == 123) {
          depth++;
        } else if (ch == 125) {
          depth--;
          if (depth == 0) {
            return source.substring(braceStart, i + 1);
          }
        }
      }
    }
    return null;
  }

  Future<String?> _fetchYouTubePageHtml(String url) async {
    final HttpClient client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final HttpClientRequest req = await client.getUrl(Uri.parse(url));
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
      );
      req.headers.set(HttpHeaders.acceptLanguageHeader, 'ar,en-US;q=0.9,en;q=0.8');
      req.headers.set(
        HttpHeaders.cookieHeader,
        'CONSENT=YES+cb.20260101-01-p0.en+FX+111; SOCS=CAI; PREF=hl=ar&gl=EG',
      );
      final HttpClientResponse res = await req.close();
      if (res.statusCode == 200) {
        return await res.transform(utf8.decoder).join();
      }
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    return null;
  }

  Future<List<VideoEpisodeItem>> _fetchFullPlaylistFromYouTube(
    String rawPlaylistId, {
    bool forceRefresh = false,
  }) async {
    final String playlistId = _extractPlaylistId(rawPlaylistId);
    if (forceRefresh) {
      _playlistCache.remove(playlistId);
    }
    if (_playlistCache.containsKey(playlistId) && _playlistCache[playlistId]!.isNotEmpty) {
      return _playlistCache[playlistId]!;
    }

    final List<VideoEpisodeItem> collected = [];
    final Set<String> seenIds = {};

    final String? playlistHtml = await _fetchYouTubePageHtml(
      'https://www.youtube.com/playlist?list=$playlistId',
    );
    if (playlistHtml != null) {
      final String? rawJson =
          _extractBalancedJsonObject(playlistHtml, 'ytInitialData =') ??
              _extractBalancedJsonObject(playlistHtml, 'ytInitialData"] =');
      if (rawJson != null) {
        try {
          final dynamic jsonRoot = jsonDecode(rawJson);
          _walkJsonForPlaylistItems(jsonRoot, collected, seenIds);
        } catch (_) {}
      }
    }

    if (collected.length <= 15) {
      final String? watchHtml = await _fetchYouTubePageHtml(
        'https://www.youtube.com/watch?list=$playlistId',
      );
      if (watchHtml != null) {
        final String? rawJson =
            _extractBalancedJsonObject(watchHtml, 'ytInitialData =') ??
                _extractBalancedJsonObject(watchHtml, 'ytInitialData"] =');
        if (rawJson != null) {
          try {
            final dynamic jsonRoot = jsonDecode(rawJson);
            _walkJsonForPlaylistItems(jsonRoot, collected, seenIds);
          } catch (_) {}
        }
      }
    }

    if (collected.isEmpty) {
      try {
        final HttpClient client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
        final HttpClientRequest req = await client.getUrl(
          Uri.parse('https://www.youtube.com/feeds/videos.xml?playlist_id=$playlistId'),
        );
        final HttpClientResponse res = await req.close();
        if (res.statusCode == 200) {
          final String xml = await res.transform(utf8.decoder).join();
          final RegExp entryRegex = RegExp(r'<entry>(.*?)</entry>', dotAll: true);
          for (final Match entryMatch in entryRegex.allMatches(xml)) {
            final String block = entryMatch.group(1) ?? '';
            final Match? idMatch = RegExp(r'<yt:videoId>([^<]+)</yt:videoId>').firstMatch(block);
            final Match? titleMatch = RegExp(r'<title>([^<]+)</title>').firstMatch(block);
            if (idMatch != null && titleMatch != null) {
              final String vid = idMatch.group(1)!.trim();
              final String rawTitle = _decodeHtmlEntities(titleMatch.group(1)!.trim());
              if (vid.isNotEmpty && !seenIds.contains(vid)) {
                seenIds.add(vid);
                collected.add(VideoEpisodeItem(title: rawTitle, videoId: vid));
              }
            }
          }
        }
        client.close(force: true);
      } catch (_) {}
    }

    if (collected.isNotEmpty) {
      _playlistCache[playlistId] = collected;
    }
    return collected;
  }

  void _walkJsonForPlaylistItems(
    dynamic node,
    List<VideoEpisodeItem> out,
    Set<String> seenIds,
  ) {
    if (node is Map<String, dynamic>) {
      final dynamic renderer =
          node['playlistVideoRenderer'] ?? node['playlistPanelVideoRenderer'];
      if (renderer is Map<String, dynamic>) {
        final String? vid = renderer['videoId'] as String?;
        String title = '';
        final dynamic titleObj = renderer['title'];
        if (titleObj is Map<String, dynamic>) {
          if (titleObj['simpleText'] is String) {
            title = titleObj['simpleText'] as String;
          } else if (titleObj['runs'] is List && (titleObj['runs'] as List).isNotEmpty) {
            title = (titleObj['runs'] as List)
                .map((dynamic r) => (r is Map && r['text'] != null) ? r['text'].toString() : '')
                .join();
          }
        }
        if (vid != null && vid.isNotEmpty && title.isNotEmpty && !seenIds.contains(vid)) {
          seenIds.add(vid);
          out.add(VideoEpisodeItem(title: title.trim(), videoId: vid.trim()));
        }
      }
      for (final dynamic value in node.values) {
        _walkJsonForPlaylistItems(value, out, seenIds);
      }
    } else if (node is List) {
      for (final dynamic item in node) {
        _walkJsonForPlaylistItems(item, out, seenIds);
      }
    }
  }

  String _decodeHtmlEntities(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }

  Future<void> _openPlaylistSection({
    required bool isTafsir,
    bool forceRefresh = false,
  }) async {
    await _player.stop();
    await _stopNatureAmbience();
    _pauseVideoIfAny();

    final String targetPlaylistId = isTafsir ? _tafsirPlaylistId : _recitationPlaylistId;
    setState(() {
      _isPlaying = false;
      _isVideoExpanded = false;
      _hasActiveVideo = false;
      _isLoadingPlaylist = true;
      _playlistLoadError = null;
      _screenIndex = isTafsir ? 4 : 5;
      _owlBubble = isTafsir
          ? 'جَارِي تَحْمِيلُ قَائِمَةِ تَفْسِيرِ القُرْآنِ الكَرِيمِ...'
          : 'جَارِي تَحْمِيلُ قَائِمَةِ تِلَاوَةِ القُرْآنِ الكَرِيمِ...';
    });

    final List<VideoEpisodeItem> episodes = await _fetchFullPlaylistFromYouTube(
      targetPlaylistId,
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;

    if (episodes.isEmpty) {
      setState(() {
        _isLoadingPlaylist = false;
        _playlistLoadError = isTafsir
            ? 'مُعَرِّفُ قَائِمَةِ التَّفْسِيرِ الحَالِيُّ ($targetPlaylistId) غَيْرُ مُكْتَمِلٍ أَوْ خَاصٌّ. اضْغَطْ عَلَى زِرِّ القُفْلِ (🔒) أَعْلَى القَائِمَةِ اليُسْرَى لِلَصْقِ رَابِطِ القَائِمَةِ الكَامِلِ.'
            : 'تَعَذَّرَ جَلْبُ حَلَقَاتِ التِّلَاوَةِ. تَأَكَّدْ مِنَ الاتِّصَالِ بِالإِنْتَرْنِتِ ثُمَّ اضْغَطْ إِعَادَةُ المُحَاوَلَةِ.';
        _owlBubble = '⚠️ اضْغَطْ عَلَى القُفْلِ (🔒) لِتَحْدِيثِ رَابِطِ القَائِمَةِ!';
      });
      return;
    }

    setState(() {
      _isLoadingPlaylist = false;
      _playlistLoadError = null;
      if (isTafsir) {
        _tafsirEpisodes = episodes;
        _selectedTafsirIndex = _selectedTafsirIndex.clamp(0, episodes.length - 1);
      } else {
        _recitationEpisodes = episodes;
        _selectedRecitationIndex = _selectedRecitationIndex.clamp(0, episodes.length - 1);
      }
      _stars += 5;
    });

    final int idx = isTafsir ? _selectedTafsirIndex : _selectedRecitationIndex;
    _playSingleLockedVideo(episodes[idx]);
  }

  String _buildChildSafeYouTubeHtml(String videoId) {
    return '''
<!DOCTYPE html>
<html lang="ar">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; -webkit-user-select: none; user-select: none; }
    html, body { width: 100%; height: 100%; background: #000000; overflow: hidden; }
    #player { position: fixed; inset: 0; width: 100%; height: 100%; background: #000000; }
    #topShield { position: fixed; top: 0; left: 0; right: 0; height: 62px; z-index: 9998; background: transparent; }
    #bottomRightShield { position: fixed; bottom: 0; right: 0; width: 112px; height: 46px; z-index: 9998; background: transparent; }
    #tapOverlay {
      position: fixed;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      z-index: 9999;
      display: none;
      cursor: pointer;
    }
    #tapBtn {
      background: rgba(16, 185, 129, 0.95);
      color: #ffffff;
      border: 3px solid #ffffff;
      border-radius: 50px;
      padding: 13px 26px;
      font-size: 19px;
      font-weight: bold;
      box-shadow: 0 8px 24px rgba(0,0,0,0.65);
      display: flex;
      align-items: center;
      gap: 10px;
      white-space: nowrap;
    }
  </style>
</head>
<body>
  <div id="player"></div>
  <div id="topShield"></div>
  <div id="bottomRightShield"></div>
  <div id="tapOverlay" onclick="handleManualTap()">
    <div id="tapBtn"><span>▶</span><span>تَشْغِيلُ الفِيدْيُو</span></div>
  </div>
  <script src="https://www.youtube.com/iframe_api"></script>
  <script>
    var ytPlayer;
    function showTapOverlay(visible) {
      var el = document.getElementById('tapOverlay');
      if (el) el.style.display = visible ? 'block' : 'none';
    }
    function handleManualTap() {
      if (ytPlayer && ytPlayer.playVideo) {
        try { ytPlayer.unMute(); ytPlayer.setVolume(100); } catch (err) {}
        ytPlayer.playVideo();
      }
      showTapOverlay(false);
    }
    function onYouTubeIframeAPIReady() {
      ytPlayer = new YT.Player('player', {
        videoId: '$videoId',
        host: 'https://www.youtube-nocookie.com',
        playerVars: {
          autoplay: 1,
          controls: 1,
          disablekb: 1,
          fs: 0,
          rel: 0,
          modestbranding: 1,
          playsinline: 1,
          iv_load_policy: 3,
          cc_load_policy: 0,
          origin: 'https://faseehworld.app'
        },
        events: {
          onReady: function(e) {
            try { e.target.unMute(); e.target.setVolume(100); } catch (err) {}
            e.target.playVideo();
            if (window.FaseehBridge) window.FaseehBridge.postMessage('READY');
            setTimeout(function() {
              if (ytPlayer && ytPlayer.getPlayerState && ytPlayer.getPlayerState() !== 1) {
                showTapOverlay(true);
              }
            }, 1300);
          },
          onStateChange: function(e) {
            if (e.data === 1) {
              showTapOverlay(false);
              if (window.FaseehBridge) window.FaseehBridge.postMessage('PLAYING');
            } else if (e.data === 2) {
              showTapOverlay(true);
              if (window.FaseehBridge) window.FaseehBridge.postMessage('PAUSED');
            } else if (e.data === 0) {
              showTapOverlay(true);
              if (window.FaseehBridge) window.FaseehBridge.postMessage('ENDED');
            }
          },
          onError: function(e) {
            if (window.FaseehBridge) window.FaseehBridge.postMessage('ERROR_' + e.data);
          }
        }
      });
    }
    function togglePlayPause() {
      if (!ytPlayer || !ytPlayer.getPlayerState) return;
      var st = ytPlayer.getPlayerState();
      if (st === 1) {
        ytPlayer.pauseVideo();
      } else {
        try { ytPlayer.unMute(); ytPlayer.setVolume(100); } catch (err) {}
        ytPlayer.playVideo();
        showTapOverlay(false);
      }
    }
    function seekBySeconds(delta) {
      if (!ytPlayer || !ytPlayer.getCurrentTime || !ytPlayer.seekTo) return;
      var cur = ytPlayer.getCurrentTime() || 0;
      var dur = ytPlayer.getDuration ? (ytPlayer.getDuration() || 0) : 0;
      var target = Math.max(0, cur + delta);
      if (dur > 0) target = Math.min(dur, target);
      ytPlayer.seekTo(target, true);
    }
  </script>
</body>
</html>
''';
  }

  void _playSingleLockedVideo(VideoEpisodeItem episode) {
    if (_webController == null) {
      late final PlatformWebViewControllerCreationParams params;
      if (WebViewPlatform.instance is AndroidWebViewPlatform) {
        params = AndroidWebViewControllerCreationParams();
      } else {
        params = const PlatformWebViewControllerCreationParams();
      }

      final WebViewController ctrl = WebViewController.fromPlatformCreationParams(params)
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF000000))
        ..setUserAgent(
          'Mozilla/5.0 (Linux; Android 14; SM-X710) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
        )
        ..addJavaScriptChannel(
          'FaseehBridge',
          onMessageReceived: (JavaScriptMessage msg) {
            if (!mounted) return;
            final String m = msg.message;
            if (m == 'PLAYING') {
              setState(() => _isVideoPlaying = true);
            } else if (m == 'PAUSED') {
              setState(() => _isVideoPlaying = false);
            } else if (m == 'ENDED') {
              setState(() {
                _isVideoPlaying = false;
                _stars += 5;
              });
              _playNextEpisodeInCurrentSection();
            }
          },
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (NavigationRequest req) {
              final String u = req.url;
              if (u.startsWith('https://faseehworld.app') ||
                  u.startsWith('https://www.youtube-nocookie.com/embed/') ||
                  u.startsWith('https://www.youtube.com/embed/') ||
                  u == 'about:blank') {
                return NavigationDecision.navigate;
              }
              return NavigationDecision.prevent;
            },
          ),
        );

      if (ctrl.platform is AndroidWebViewController) {
        (ctrl.platform as AndroidWebViewController)
            .setMediaPlaybackRequiresUserGesture(false);
      }

      _webController = ctrl;
    }

    _webController!.loadHtmlString(
      _buildChildSafeYouTubeHtml(episode.videoId),
      baseUrl: 'https://faseehworld.app/',
    );

    setState(() {
      _hasActiveVideo = true;
      _isVideoPlaying = true;
      _owlBubble = 'تُشَاهِدُ الآنَ: ${episode.title}';
    });
  }

  void _playNextEpisodeInCurrentSection() {
    if (_screenIndex == 4 && _tafsirEpisodes.isNotEmpty) {
      final int next = (_selectedTafsirIndex + 1) % _tafsirEpisodes.length;
      setState(() => _selectedTafsirIndex = next);
      _playSingleLockedVideo(_tafsirEpisodes[next]);
    } else if (_screenIndex == 5 && _recitationEpisodes.isNotEmpty) {
      final int next = (_selectedRecitationIndex + 1) % _recitationEpisodes.length;
      setState(() => _selectedRecitationIndex = next);
      _playSingleLockedVideo(_recitationEpisodes[next]);
    }
  }

  void _playPreviousEpisodeInCurrentSection() {
    if (_screenIndex == 4 && _tafsirEpisodes.isNotEmpty) {
      final int prev = (_selectedTafsirIndex - 1 + _tafsirEpisodes.length) % _tafsirEpisodes.length;
      setState(() => _selectedTafsirIndex = prev);
      _playSingleLockedVideo(_tafsirEpisodes[prev]);
    } else if (_screenIndex == 5 && _recitationEpisodes.isNotEmpty) {
      final int prev = (_selectedRecitationIndex - 1 + _recitationEpisodes.length) % _recitationEpisodes.length;
      setState(() => _selectedRecitationIndex = prev);
      _playSingleLockedVideo(_recitationEpisodes[prev]);
    }
  }

  Future<void> _showTeacherPlaylistDialog({required bool isTafsir}) async {
    final TextEditingController pinCtrl = TextEditingController();
    final TextEditingController urlCtrl = TextEditingController(
      text: isTafsir ? _tafsirPlaylistId : _recitationPlaylistId,
    );

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        String? errorMsg;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                title: Text(
                  isTafsir
                      ? '🔒 إِعْدَادَاتُ المُعَلِّمِ: قَائِمَةُ التَّفْسِيرِ'
                      : '🔒 إِعْدَادَاتُ المُعَلِّمِ: قَائِمَةُ التِّلَاوَةِ',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'لِحِمَايَةِ الطِّفْلِ: أَجِبْ عَنِ السُّؤَالِ الحِسَابِيِّ ( ٧ + ٥ = ؟ )',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0284C7)),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: pinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'اكتب الرقم 12 هنا',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'الصق رابط قائمة التشغيل الكامل من يوتيوب أو معرّفها (PL...):',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: urlCtrl,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          hintText: 'https://www.youtube.com/playlist?list=PL...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      if (errorMsg != null) ...[
                        const SizedBox(height: 8),
                        Text(errorMsg!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('إِلْغَاءٌ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  FilledButton(
                    onPressed: () {
                      if (pinCtrl.text.trim() != '12') {
                        setDialogState(() => errorMsg = 'الإجابة الحسابية غير صحيحة (اكتب 12)');
                        return;
                      }
                      final String extracted = _extractPlaylistId(urlCtrl.text);
                      if (extracted.isEmpty) {
                        setDialogState(() => errorMsg = 'يرجى إدخال رابط أو معرّف قائمة التشغيل');
                        return;
                      }
                      setState(() {
                        if (isTafsir) {
                          _tafsirPlaylistId = extracted;
                          _selectedTafsirIndex = 0;
                        } else {
                          _recitationPlaylistId = extracted;
                          _selectedRecitationIndex = 0;
                        }
                        _playlistCache.remove(extracted);
                      });
                      Navigator.of(ctx).pop();
                      _openPlaylistSection(isTafsir: isTafsir, forceRefresh: true);
                    },
                    child: const Text('حِفْظٌ وَتَحْمِيلُ القَائِمَةِ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _pauseVideoIfAny() {
    _webController?.loadRequest(Uri.parse('about:blank'));
    _isVideoPlaying = false;
  }

  Uint8List _generatePaperFlipWav() {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * 0.22).toInt();
    final ByteData buffer = ByteData(44 + numSamples);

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

    final math.Random rng = math.Random(42);
    double prev = 0.0;
    for (int i = 0; i < numSamples; i++) {
      final double progress = i / numSamples;
      final double envelope = math.sin(progress * math.pi);
      final double white = (rng.nextDouble() * 2.0 - 1.0);
      prev = prev * 0.65 + white * 0.35;
      final int sample = (128 + (prev * envelope * 115)).clamp(0, 255).toInt();
      buffer.setUint8(44 + i, sample);
    }
    return buffer.buffer.asUint8List();
  }

  Future<void> _startNatureAmbience() async {
    if (!_natureSoundEnabled) return;
    try {
      await _ambiencePlayer.stop();
      await _ambiencePlayer.setReleaseMode(ReleaseMode.loop);
      await _ambiencePlayer.play(AssetSource('audio/song_morning.mp3'), volume: 0.35);
    } catch (_) {}
  }

  Future<void> _stopNatureAmbience() async {
    try {
      await _ambiencePlayer.stop();
    } catch (_) {}
  }

  late final Map<String, Uint8List> _funSfxCache = {
    'pop': _generateToneWav(freqStart: 420, freqEnd: 920, durationSec: 0.085, volume: 0.85),
    'jump': _generateToneWav(freqStart: 280, freqEnd: 640, durationSec: 0.13, volume: 0.8),
    'star': _generateChimeWav(),
    'hit': _generateToneWav(freqStart: 190, freqEnd: 95, durationSec: 0.16, volume: 0.9),
  };

  Uint8List _generateToneWav({
    required double freqStart,
    required double freqEnd,
    required double durationSec,
    required double volume,
  }) {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * durationSec).toInt();
    final ByteData buffer = ByteData(44 + numSamples);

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

    double phase = 0.0;
    for (int i = 0; i < numSamples; i++) {
      final double progress = i / numSamples;
      final double freq = freqStart + (freqEnd - freqStart) * progress;
      phase += (2.0 * math.pi * freq) / sampleRate;
      final double envelope = (1.0 - progress) * math.sin(math.min(1.0, progress * 10) * math.pi / 2);
      final int sample = (128 + math.sin(phase) * envelope * volume * 115).clamp(0, 255).toInt();
      buffer.setUint8(44 + i, sample);
    }
    return buffer.buffer.asUint8List();
  }

  Uint8List _generateChimeWav() {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * 0.18).toInt();
    final ByteData buffer = ByteData(44 + numSamples);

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

    double phase = 0.0;
    for (int i = 0; i < numSamples; i++) {
      final double progress = i / numSamples;
      final double freq = progress < 0.45 ? 1046.5 : 1318.5; // C6 -> E6
      phase += (2.0 * math.pi * freq) / sampleRate;
      final double envelope = 1.0 - progress;
      final int sample = (128 + math.sin(phase) * envelope * 105).clamp(0, 255).toInt();
      buffer.setUint8(44 + i, sample);
    }
    return buffer.buffer.asUint8List();
  }

  Future<void> _playFunSfx(String type) async {
    try {
      if (type == 'pop') {
        HapticFeedback.lightImpact();
      } else if (type == 'jump') {
        HapticFeedback.selectionClick();
      } else if (type == 'star') {
        HapticFeedback.mediumImpact();
      } else if (type == 'hit') {
        HapticFeedback.heavyImpact();
      }
      final Uint8List? wav = _funSfxCache[type];
      if (wav != null) {
        await _sfxPlayer.stop();
        await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
        await _sfxPlayer.play(BytesSource(wav), volume: 1.0);
      }
    } catch (_) {}
  }

  Future<void> _playPageFlipSound() async {
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer.play(BytesSource(_generatePaperFlipWav()), volume: 1.0);
    } catch (_) {}
  }

  void _triggerBookPageFlip() {
    _pageTurnCtrl.forward(from: 0.0);
    _playPageFlipSound();
  }

  Future<void> _playAudioTrack(String fileName, String bubbleText, {int bonusStars = 0}) async {
    setState(() {
      _currentTrack = fileName;
      _owlBubble = bubbleText;
      _isPlaying = true;
      _owlBounce = true;
      _stars += bonusStars;
    });
    if (bonusStars != 0) _saveProgress();
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource('audio/$fileName'), volume: 1.0);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _owlBubble = '⚠️ تعذر تشغيل الصوت (audio/$fileName)';
        });
      }
    }
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _owlBounce = false);
    });
  }

  bool get _canGoBackOneStep {
    if (_screenIndex == 1 && _selectedSongIndex != -1) return true;
    if (_screenIndex == 2 && _selectedBookIndex != -1) return true;
    if (_screenIndex == 3 && _selectedGameIndex != -1) return true;
    if (_screenIndex == 6 && _selectedFunGameIndex != -1) return true;
    if ((_screenIndex == 4 || _screenIndex == 5) && _isVideoExpanded) return true;
    return false;
  }

  Future<void> _handleBackOneStep() async {
    await _player.stop();
    await _stopNatureAmbience();
    setState(() {
      _isPlaying = false;
      if (_screenIndex == 1 && _selectedSongIndex != -1) {
        _selectedSongIndex = -1;
        _owlBubble = 'اخْتَرْ أُنْشُودَةً مِنَ الدَّوَائِرِ الثَّلَاثَةِ لِتَسْتَمِعَ إِلَيْهَا!';
      } else if (_screenIndex == 2 && _selectedBookIndex != -1) {
        if (_isStoryQuizMode) {
          _isStoryQuizMode = false;
          _storyQuizSelectedOption = null;
        } else {
          _selectedBookIndex = -1;
          _owlBubble = 'اخْتَرْ قِصَّةً مِنَ المَكْتَبَةِ لِتَقْرَأَهَا فِي الكِتَابِ المُتَحَرِّكِ!';
        }
      } else if (_screenIndex == 3 && _selectedGameIndex != -1) {
        _selectedGameIndex = -1;
        _currentGameQuestionIndex = 0;
        _selectedGameOptionIndex = null;
        _gameCorrectCount = 0;
        _currentQuestionScored = false;
        _isGameCompleted = false;
        _owlBubble = 'اخْتَرْ لُعْبَةً مِنَ الأَلْعَابِ العَشَرَةِ!';
      } else if (_screenIndex == 6 && _selectedFunGameIndex != -1) {
        _selectedFunGameIndex = -1;
        _owlBubble = 'اخْتَرْ لُعْبَةً مِنَ الأَلْعَابِ التَّرْفِيهِيَّةِ السِّتَّةِ!';
      } else if ((_screenIndex == 4 || _screenIndex == 5) && _isVideoExpanded) {
        _isVideoExpanded = false;
      }
    });
  }

  Future<void> _toggleStopPlay() async {
    if (_screenIndex == 2 && _selectedBookIndex != -1) {
      setState(() => _natureSoundEnabled = !_natureSoundEnabled);
      if (_natureSoundEnabled) {
        await _startNatureAmbience();
      } else {
        await _stopNatureAmbience();
      }
      return;
    }
    if (_isPlaying) {
      await _player.stop();
      setState(() => _isPlaying = false);
    } else {
      await _playAudioTrack(_currentTrack, _owlBubble);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isReadingOpenStory = _screenIndex == 2 && _selectedBookIndex != -1;
    final bool isVideoStage = _screenIndex == 4 || _screenIndex == 5;

    return Scaffold(
      backgroundColor: isVideoStage ? const Color(0xFF064E3B) : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (!isReadingOpenStory && !isVideoStage) ...[
            Image.asset('assets/images/forest_bg.png', fit: BoxFit.cover),
            Container(color: Colors.black.withAlpha(35)),
          ],
          if (isVideoStage)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF064E3B), Color(0xFF0F172A)],
                ),
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildCurrentStage()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final bool isReadingOpenStory = _screenIndex == 2 && _selectedBookIndex != -1;
    return Container(
      color: isReadingOpenStory ? const Color(0xFF0F172A).withAlpha(170) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          if (_screenIndex != 0)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () async {
                  await _player.stop();
                  await _stopNatureAmbience();
                  _pauseVideoIfAny();
                  setState(() {
                    _isPlaying = false;
                    _isVideoExpanded = false;
                    _hasActiveVideo = false;
                    _selectedSongIndex = -1;
                    _selectedBookIndex = -1;
                    _isStoryQuizMode = false;
                    _storyQuizSelectedOption = null;
                    _selectedGameIndex = -1;
                    _selectedFunGameIndex = -1;
                    _currentGameQuestionIndex = 0;
                    _selectedGameOptionIndex = null;
                    _isGameCompleted = false;
                    _screenIndex = 0;
                    _owlBubble = 'أَهْلاً بِكَ فِي عَالَمِ فَصِيحٍ! اخْتَرْ أَيَّ أَيْقُونَةٍ دَائِرِيَّةٍ!';
                  });
                },
                icon: const Icon(Icons.home_rounded, size: 22),
                label: const Text('الرَّئِيسِيَّةُ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          if (_screenIndex != 0)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () async {
                  if (_canGoBackOneStep) {
                    await _handleBackOneStep();
                  } else {
                    await _player.stop();
                    await _stopNatureAmbience();
                    _pauseVideoIfAny();
                    setState(() {
                      _isPlaying = false;
                      _hasActiveVideo = false;
                      _screenIndex = 0;
                    });
                  }
                },
                icon: const Icon(Icons.arrow_forward_rounded, size: 22),
                label: const Text('رُجُوعٌ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          GestureDetector(
            onTap: _toggleStopPlay,
            child: AnimatedScale(
              scale: _owlBounce ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFBBF24), width: 3), color: Colors.white),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipOval(child: Image.asset('assets/images/owl_mascot.png', width: 46, height: 46, fit: BoxFit.cover)),
                    if (_equippedAccessoryEmoji.isNotEmpty)
                      Positioned(
                        top: -10,
                        right: -6,
                        child: Text(_equippedAccessoryEmoji, style: const TextStyle(fontSize: 22)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withAlpha(242), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF38BDF8), width: 2.5)),
              child: Text(_owlBubble, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A))),
            ),
          ),
          const SizedBox(width: 8),
          if (!isReadingOpenStory && _screenIndex != 4 && _screenIndex != 5)
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: _isPlaying ? const Color(0xFFEF4444) : const Color(0xFF10B981), padding: const EdgeInsets.all(9)),
              onPressed: _toggleStopPlay,
              icon: Icon(_isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded, size: 24),
            ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'تَقْرِيرُ وَلِيِّ الأَمْرِ 🔒',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withAlpha(235),
              foregroundColor: const Color(0xFF0F172A),
              padding: const EdgeInsets.all(9),
            ),
            onPressed: _showParentReportGateDialog,
            icon: const Icon(Icons.assessment_rounded, size: 22),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _showOwlShopDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFBBF24), Color(0xFFD97706)]),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 2.5),
              ),
              child: Row(
                children: [
                  const Text('⭐ ', style: TextStyle(fontSize: 17)),
                  Text('$_stars', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(width: 6),
                  const Text('🛍️', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStage() {
    if (_screenIndex == 1) return _selectedSongIndex == -1 ? _buildSongsCircleHub() : _buildSingleSongPlayer(_songs[_selectedSongIndex]);
    if (_screenIndex == 2) return _selectedBookIndex == -1 ? _buildBooksCircleHub() : _buildInteractiveFlipBookViewer(_books[_selectedBookIndex]);
    if (_screenIndex == 3) return _selectedGameIndex == -1 ? _buildGamesCircleHub() : _buildSingleGameStage(_games[_selectedGameIndex]);
    if (_screenIndex == 4) {
      return _buildLockedVideoWithLeftPlaylistStage(
        isTafsir: true,
        sectionTitle: '📖 قَائِمَةُ التَّفْسِيرِ',
        accentColor: const Color(0xFF059669),
        episodes: _tafsirEpisodes,
        selectedIndex: _selectedTafsirIndex,
        onSelect: (int idx) {
          setState(() {
            _selectedTafsirIndex = idx;
            _stars += 3;
          });
          _playSingleLockedVideo(_tafsirEpisodes[idx]);
        },
      );
    }
    if (_screenIndex == 5) {
      return _buildLockedVideoWithLeftPlaylistStage(
        isTafsir: false,
        sectionTitle: '🎧 قَائِمَةُ التِّلَاوَةِ',
        accentColor: const Color(0xFF0284C7),
        episodes: _recitationEpisodes,
        selectedIndex: _selectedRecitationIndex,
        onSelect: (int idx) {
          setState(() {
            _selectedRecitationIndex = idx;
            _stars += 3;
          });
          _playSingleLockedVideo(_recitationEpisodes[idx]);
        },
      );
    }
    if (_screenIndex == 6) {
      return _selectedFunGameIndex == -1
          ? _buildFunArcadeHub()
          : _buildSingleFunGameStage(_selectedFunGameIndex);
    }
    return _buildMainLobby();
  }

  Widget _buildLockedVideoWithLeftPlaylistStage({
    required bool isTafsir,
    required String sectionTitle,
    required Color accentColor,
    required List<VideoEpisodeItem> episodes,
    required int selectedIndex,
    required ValueChanged<int> onSelect,
  }) {
    final VideoEpisodeItem? activeEpisode =
        (episodes.isNotEmpty && selectedIndex >= 0 && selectedIndex < episodes.length)
            ? episodes[selectedIndex]
            : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
      child: Row(
        children: [
          Expanded(
            flex: 73,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(248),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentColor, width: 3.5),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _isLoadingPlaylist
                          ? const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(color: Color(0xFFFBBF24)),
                                  SizedBox(height: 12),
                                  Text(
                                    'جَارِي جَلْبُ جَمِيعِ حَلَقَاتِ قَائِمَةِ التَّشْغِيلِ...',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ],
                              ),
                            )
                          : _playlistLoadError != null
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.playlist_play_rounded, color: Color(0xFFFBBF24), size: 52),
                                        const SizedBox(height: 10),
                                        Text(
                                          _playlistLoadError!,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, height: 1.6),
                                        ),
                                        const SizedBox(height: 14),
                                        Wrap(
                                          spacing: 10,
                                          children: [
                                            FilledButton.icon(
                                              style: FilledButton.styleFrom(backgroundColor: accentColor),
                                              onPressed: () => _openPlaylistSection(isTafsir: isTafsir, forceRefresh: true),
                                              icon: const Icon(Icons.refresh_rounded),
                                              label: const Text('إِعَادَةُ المُحَاوَلَةِ', style: TextStyle(fontWeight: FontWeight.bold)),
                                            ),
                                            FilledButton.icon(
                                              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B)),
                                              onPressed: () => _showTeacherPlaylistDialog(isTafsir: isTafsir),
                                              icon: const Icon(Icons.lock_open_rounded),
                                              label: const Text('إِدْخَالُ رَابِطِ القَائِمَةِ 🔒', style: TextStyle(fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : (_hasActiveVideo && _webController != null)
                                  ? Center(
                                      child: AspectRatio(
                                        aspectRatio: 16 / 9,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: WebViewWidget(controller: _webController!),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          activeEpisode?.title ?? sectionTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: accentColor),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filledTonal(
                        tooltip: 'الحَلْقَةُ السَّابِقَةُ',
                        onPressed: episodes.length > 1 ? _playPreviousEpisodeInCurrentSection : null,
                        icon: const Icon(Icons.skip_next_rounded, size: 21),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'تَأْخِيرُ ١٠ ثَوَانٍ',
                        onPressed: _hasActiveVideo
                            ? () => _webController?.runJavaScript('seekBySeconds(-10);')
                            : null,
                        icon: const Icon(Icons.replay_10_rounded, size: 21),
                      ),
                      const SizedBox(width: 2),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _isVideoPlaying ? const Color(0xFFEF4444) : accentColor,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: _hasActiveVideo
                            ? () {
                                _webController?.runJavaScript('togglePlayPause();');
                                setState(() => _isVideoPlaying = !_isVideoPlaying);
                              }
                            : null,
                        icon: Icon(_isVideoPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 21),
                        label: Text(
                          _isVideoPlaying ? 'إِيقَافٌ' : 'تَشْغِيلٌ',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                      ),
                      const SizedBox(width: 2),
                      IconButton.filledTonal(
                        tooltip: 'تَقْدِيمُ ١٠ ثَوَانٍ',
                        onPressed: _hasActiveVideo
                            ? () => _webController?.runJavaScript('seekBySeconds(10);')
                            : null,
                        icon: const Icon(Icons.forward_10_rounded, size: 21),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'الحَلْقَةُ التَّالِيَةُ',
                        onPressed: episodes.length > 1 ? _playNextEpisodeInCurrentSection : null,
                        icon: const Icon(Icons.skip_previous_rounded, size: 21),
                      ),
                      IconButton.filledTonal(
                        tooltip: _isVideoExpanded ? 'إِظْهَارُ القَائِمَةِ' : 'تَكْبِيرُ الشَّاشَةِ',
                        onPressed: () => setState(() => _isVideoExpanded = !_isVideoExpanded),
                        icon: Icon(_isVideoExpanded ? Icons.view_sidebar_rounded : Icons.fullscreen_rounded, size: 21),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (!_isVideoExpanded) const SizedBox(width: 8),
          if (!_isVideoExpanded)
            Expanded(
              flex: 27,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(246),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentColor, width: 3.5),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$sectionTitle (${episodes.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: accentColor),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _openPlaylistSection(isTafsir: isTafsir, forceRefresh: true),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: accentColor.withAlpha(28),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.refresh_rounded, size: 17, color: accentColor),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _showTeacherPlaylistDialog(isTafsir: isTafsir),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: accentColor.withAlpha(28),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.lock_outline_rounded, size: 17, color: accentColor),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 10),
                    Expanded(
                      child: _isLoadingPlaylist
                          ? const Center(child: CircularProgressIndicator())
                          : episodes.isEmpty
                              ? Center(
                                  child: TextButton.icon(
                                    onPressed: () => _showTeacherPlaylistDialog(isTafsir: isTafsir),
                                    icon: const Icon(Icons.edit_note_rounded),
                                    label: const Text('إِضَافَةُ رَابِطِ القَائِمَةِ 🔒', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: episodes.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    final VideoEpisodeItem ep = episodes[index];
                                    final bool isSelected = index == selectedIndex;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Material(
                                        color: isSelected ? accentColor : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(13),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(13),
                                          onTap: () => onSelect(index),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 26,
                                                  height: 26,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: isSelected ? Colors.white : accentColor.withAlpha(35),
                                                  ),
                                                  child: isSelected
                                                      ? Icon(Icons.play_arrow_rounded, size: 17, color: accentColor)
                                                      : Text(
                                                          '${index + 1}',
                                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: accentColor),
                                                        ),
                                                ),
                                                const SizedBox(width: 7),
                                                Expanded(
                                                  child: Text(
                                                    ep.title,
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                      height: 1.3,
                                                      color: isSelected ? Colors.white : const Color(0xFF0F172A),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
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

  Widget _buildMainLobby() {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCircularIconPortal(
              label: '🎵 الأَنَاشِيدُ',
              subLabel: 'Arabic Chants',
              imagePath: 'assets/images/card_songs.png',
              ringColor: const Color(0xFFEC4899),
              badgeBg: const Color(0xFFFDF2F8),
              onTap: () async {
                await _player.stop();
                await _stopNatureAmbience();
                setState(() {
                  _isPlaying = false;
                  _screenIndex = 1;
                  _selectedSongIndex = -1;
                  _owlBubble = '👏 اخْتَرْ أُنْشُودَةً مِنَ الدَّوَائِرِ وَاضْغَطْ عَلَيْهَا لِتَبْدَأَ!';
                });
              },
            ),
            const SizedBox(width: 14),
            _buildCircularIconPortal(
              label: '📖 القِصَصُ المَقْرُوءَةُ',
              subLabel: '6 Books + Quizzes',
              imagePath: 'assets/images/card_stories.png',
              ringColor: const Color(0xFF8B5CF6),
              badgeBg: const Color(0xFFF5F3FF),
              onTap: () async {
                await _player.stop();
                await _stopNatureAmbience();
                setState(() {
                  _isPlaying = false;
                  _screenIndex = 2;
                  _selectedBookIndex = -1;
                  _isStoryQuizMode = false;
                  _storyQuizSelectedOption = null;
                  _owlBubble = '📖 اخْتَرْ قِصَّةً مِنَ الكُتُبِ السِّتَّةِ لِتَقْرَأَهَا وَتُجِيبَ عَنْ سُؤَالِهَا!';
                });
              },
            ),
            const SizedBox(width: 14),
            _buildCircularIconPortal(
              label: '🎮 الأَلْعَابُ',
              subLabel: '10 Games • 100 Qs',
              imagePath: 'assets/images/owl_mascot.png',
              ringColor: const Color(0xFFF59E0B),
              badgeBg: const Color(0xFFFFFBEB),
              onTap: () async {
                await _player.stop();
                await _stopNatureAmbience();
                setState(() {
                  _isPlaying = false;
                  _screenIndex = 3;
                  _selectedGameIndex = -1;
                  _currentGameQuestionIndex = 0;
                  _selectedGameOptionIndex = null;
                  _isGameCompleted = false;
                  _owlBubble = '👏 اخْتَرْ لُعْبَةً مِنَ الأَلْعَابِ العَشَرَةِ المُمْتِعَةِ!';
                });
              },
            ),
            const SizedBox(width: 14),
            _buildCircularIconPortal(
              label: '🕌 تَفْسِيرُ القُرْآنِ',
              subLabel: 'Tafsir Playlist',
              imagePath: 'assets/images/card_stories.png',
              ringColor: const Color(0xFF059669),
              badgeBg: const Color(0xFFECFDF5),
              onTap: () => _openPlaylistSection(isTafsir: true),
            ),
            const SizedBox(width: 14),
            _buildCircularIconPortal(
              label: '🎧 تِلَاوَةُ القُرْآنِ',
              subLabel: 'Quran Recitation',
              imagePath: 'assets/images/card_songs.png',
              ringColor: const Color(0xFF0284C7),
              badgeBg: const Color(0xFFF0F9FF),
              onTap: () => _openPlaylistSection(isTafsir: false),
            ),
            const SizedBox(width: 14),
            _buildCircularIconPortal(
              label: '🚀 أَلْعَابُ المَرَحِ',
              subLabel: '6 Fun Arcade Games',
              imagePath: 'assets/images/owl_mascot.png',
              ringColor: const Color(0xFFEF4444),
              badgeBg: const Color(0xFFFEF2F2),
              onTap: () async {
                await _player.stop();
                await _stopNatureAmbience();
                setState(() {
                  _isPlaying = false;
                  _screenIndex = 6;
                  _selectedFunGameIndex = -1;
                  _owlBubble = '🚀 اخْتَرْ لُعْبَةً مِنَ الأَلْعَابِ التَّرْفِيهِيَّةِ السِّتَّةِ!';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularIconPortal({
    required String label,
    required String subLabel,
    required String imagePath,
    required Color ringColor,
    required Color badgeBg,
    required VoidCallback onTap,
    double circleSize = 132,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: ringColor, width: 5),
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12, offset: Offset(0, 6))],
            ),
            child: ClipOval(child: Image.asset(imagePath, fit: BoxFit.cover)),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ringColor, width: 2.5),
              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: Column(
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: circleSize < 115 ? 14 : 16, fontWeight: FontWeight.bold, color: ringColor),
                ),
                Text(
                  subLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongsCircleHub() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_songs.length, (int i) {
          final SongItem s = _songs[i];
          return _buildCircularIconPortal(
            circleSize: 155,
            label: '${s.emoji} ${s.title}',
            subLabel: s.englishTitle,
            imagePath: s.imagePath,
            ringColor: s.color,
            badgeBg: Colors.white,
            onTap: () {
              setState(() => _selectedSongIndex = i);
              _playAudioTrack(s.audioFile, s.subtitle, bonusStars: 5);
            },
          );
        }),
      ),
    );
  }

  Widget _buildSingleSongPlayer(SongItem s) {
    final bool active = _currentTrack == s.audioFile && _isPlaying;
    final int half = (s.verses.length / 2).ceil();
    final List<String> rightCol = s.verses.sublist(0, half);
    final List<String> leftCol = s.verses.sublist(half);
    final bool isLongSong = s.verses.length > 12;
    final double verseFontSize = isLongSong ? 13.0 : 17.5;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(248),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: s.color, width: 4.5),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 190,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: s.color, width: 4), color: Colors.white),
                    child: ClipOval(child: Image.asset(s.imagePath, fit: BoxFit.cover)),
                  ),
                  const SizedBox(height: 8),
                  Text('${s.emoji} ${s.title}', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: s.color)),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: active ? const Color(0xFF10B981) : s.color,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: () => _playAudioTrack(s.audioFile, s.subtitle, bonusStars: 2),
                    icon: Icon(active ? Icons.graphic_eq_rounded : Icons.volume_up_rounded, size: 22),
                    label: Text(active ? 'تَعْمَلُ الآنَ' : 'اسْتَمِعْ 🔊', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: s.color.withAlpha(110), width: 2.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: rightCol
                            .map((String line) => Text(
                                  line,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: verseFontSize, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                                ))
                            .toList(),
                      ),
                    ),
                    Container(width: 2, margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), color: s.color.withAlpha(70)),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: leftCol
                            .map((String line) => Text(
                                  line,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: verseFontSize, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBooksCircleHub() {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_books.length, (int i) {
            final StoryBookItem book = _books[i];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: _buildCircularIconPortal(
                circleSize: 138,
                label: '📖 ${book.title}',
                subLabel: '${book.englishTitle} • ٨ صَفَحَاتٍ + سُؤَالٌ',
                imagePath: book.imagePath,
                ringColor: book.color,
                badgeBg: Colors.white,
                onTap: () {
                  _triggerBookPageFlip();
                  _startNatureAmbience();
                  setState(() {
                    _selectedBookIndex = i;
                    _currentPageIndex = 0;
                    _isStoryQuizMode = false;
                    _storyQuizSelectedOption = null;
                    _owlBubble = 'أَنْتَ تَقْرَأُ الآنَ: ${book.title} (${book.pages[0].pageTitle})';
                  });
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInteractiveFlipBookViewer(StoryBookItem book) {
    final StoryPageData page = book.pages[_currentPageIndex];
    final bool isFirstPage = _currentPageIndex == 0;
    final bool isLastPage = _currentPageIndex == book.pages.length - 1;

    return AnimatedBuilder(
      animation: Listenable.merge([_natureAnimCtrl, _pageTurnCtrl]),
      builder: (BuildContext context, _) {
        final double t = _natureAnimCtrl.value;
        final double wave = math.sin(t * math.pi * 2);
        final double hop = (math.sin(t * math.pi * 4)).abs() * -14;
        final double floatY = math.cos(t * math.pi * 2) * 8;

        final double flipProgress = _pageTurnCtrl.isAnimating ? _pageTurnCtrl.value : 1.0;
        final double flipAngle = (1.0 - flipProgress) * (math.pi / 2.4);

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _AnimatedForestLandscapePainter(
                progress: t,
                skyColors: page.skyGradient,
                hillColor: page.hillColor,
              ),
              size: Size.infinite,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(34, 8, 34, 12),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0008)
                  ..rotateY(flipAngle),
                child: Container(
                  decoration: BoxDecoration(
                    color: book.color,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(color: Colors.black45, blurRadius: 18, offset: Offset(0, 8)),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF7),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                          decoration: BoxDecoration(
                            color: book.color.withAlpha(235),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.menu_book_rounded, color: Colors.white, size: 22),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isStoryQuizMode
                                        ? '${book.title}  •  🌟 تَحَدِّي فَهْمِ القِصَّةِ'
                                        : '${book.title}  •  ${page.pageTitle}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                decoration: BoxDecoration(color: Colors.white.withAlpha(50), borderRadius: BorderRadius.circular(14)),
                                child: Text(
                                  _isStoryQuizMode
                                      ? 'سُؤَالُ القِصَّةِ'
                                      : 'صَفْحَةُ ${_currentPageIndex + 1} مِنْ ${book.pages.length}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _isStoryQuizMode
                              ? _buildStoryEndQuizPage(book)
                              : Row(
                                  children: [
                                    Expanded(
                                      flex: 52,
                                      child: Container(
                                        margin: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: book.color.withAlpha(90), width: 2.5),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(18),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              CustomPaint(
                                                painter: _AnimatedForestLandscapePainter(
                                                  progress: t,
                                                  skyColors: page.skyGradient,
                                                  hillColor: page.hillColor,
                                                ),
                                              ),
                                              Positioned(
                                                top: 12,
                                                left: 18 + (wave * 10),
                                                child: Transform.rotate(
                                                  angle: wave * 0.1,
                                                  child: Text(page.skyElement, style: const TextStyle(fontSize: 42)),
                                                ),
                                              ),
                                              Positioned(
                                                top: 18 + floatY,
                                                right: 22 - (wave * 12),
                                                child: Text(page.actor3, style: const TextStyle(fontSize: 34)),
                                              ),
                                              Positioned(
                                                bottom: 22,
                                                right: 36 + (wave * 14),
                                                child: Transform.translate(
                                                  offset: Offset(0, hop),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Colors.white.withAlpha(215),
                                                      border: Border.all(color: book.color, width: 2.5),
                                                    ),
                                                    child: Text(page.mainActor, style: const TextStyle(fontSize: 48)),
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 26,
                                                left: 36 - (wave * 14),
                                                child: Transform.translate(
                                                  offset: Offset(0, floatY),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(7),
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Colors.white.withAlpha(200),
                                                      border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                                                    ),
                                                    child: Text(page.actor2, style: const TextStyle(fontSize: 40)),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 10,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.black.withAlpha(15),
                                            Colors.black.withAlpha(55),
                                            Colors.black.withAlpha(15),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 48,
                                      child: Center(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: book.color.withAlpha(140), width: 2.5),
                                            boxShadow: [
                                              BoxShadow(
                                                color: book.color.withAlpha(35),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Flexible(
                                                child: SingleChildScrollView(
                                                  child: Text(
                                                    page.text,
                                                    textAlign: TextAlign.justify,
                                                    style: TextStyle(
                                                      fontSize: _storyFontSize,
                                                      height: 1.75,
                                                      fontWeight: FontWeight.bold,
                                                      color: const Color(0xFF1E293B),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              if (isLastPage)
                                                Container(
                                                  width: double.infinity,
                                                  margin: const EdgeInsets.only(top: 10),
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFFEF3C7),
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                                                  ),
                                                  child: Text(
                                                    '🌟 ${book.moral}',
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        Container(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                          child: _isStoryQuizMode
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0284C7),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      ),
                                      onPressed: () {
                                        _triggerBookPageFlip();
                                        setState(() {
                                          _isStoryQuizMode = false;
                                          _storyQuizSelectedOption = null;
                                        });
                                      },
                                      icon: const Icon(Icons.arrow_back_rounded, size: 22),
                                      label: const Text('العَوْدَةُ لِلْقِصَّةِ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF10B981),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      ),
                                      onPressed: () async {
                                        await _stopNatureAmbience();
                                        setState(() {
                                          _isStoryQuizMode = false;
                                          _storyQuizSelectedOption = null;
                                          _selectedBookIndex = -1;
                                          _owlBubble = 'اخْتَرْ قِصَّةً أُخْرَى مِنَ المَكْتَبَةِ السِّتَّةِ!';
                                        });
                                      },
                                      icon: const Icon(Icons.library_books_rounded, size: 22),
                                      label: const Text('اخْتِيَارُ قِصَّةٍ جَدِيدَةٍ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isFirstPage ? Colors.grey.shade300 : const Color(0xFF0284C7),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      ),
                                      onPressed: isFirstPage
                                          ? null
                                          : () {
                                              _triggerBookPageFlip();
                                              final int prev = _currentPageIndex - 1;
                                              setState(() {
                                                _currentPageIndex = prev;
                                                _owlBubble = 'صَفْحَةُ ${prev + 1}: ${book.pages[prev].pageTitle}';
                                              });
                                            },
                                      icon: const Icon(Icons.arrow_back_rounded, size: 22),
                                      label: const Text('الصَّفْحَةُ السَّابِقَةُ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    ),
                                    Row(
                                      children: [
                                        IconButton.filledTonal(
                                          tooltip: 'تَصْغِيرُ الخَطِّ',
                                          onPressed: () {
                                            if (_storyFontSize > 16) setState(() => _storyFontSize -= 1.5);
                                          },
                                          icon: const Icon(Icons.text_decrease_rounded, size: 20),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${_currentPageIndex + 1} / ${book.pages.length}',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: book.color),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton.filledTonal(
                                          tooltip: 'تَكْبِيرُ الخَطِّ',
                                          onPressed: () {
                                            if (_storyFontSize < 26) setState(() => _storyFontSize += 1.5);
                                          },
                                          icon: const Icon(Icons.text_increase_rounded, size: 20),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isLastPage ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      ),
                                      onPressed: () {
                                        if (!isLastPage) {
                                          _triggerBookPageFlip();
                                          final int next = _currentPageIndex + 1;
                                          setState(() {
                                            _currentPageIndex = next;
                                            _owlBubble = 'صَفْحَةُ ${next + 1}: ${book.pages[next].pageTitle}';
                                          });
                                        } else {
                                          _triggerBookPageFlip();
                                          setState(() {
                                            _isStoryQuizMode = true;
                                            _storyQuizSelectedOption = null;
                                            _owlBubble = '🌟 أَجِبْ عَنْ سُؤَالِ القِصَّةِ لِتَرْبَحَ 20 نَجْمَةً!';
                                          });
                                        }
                                      },
                                      icon: Icon(isLastPage ? Icons.quiz_rounded : Icons.arrow_forward_rounded, size: 22),
                                      label: Text(isLastPage ? 'سُؤَالُ القِصَّةِ (+20 ⭐)' : 'الصَّفْحَةُ التَّالِيَةُ', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStoryEndQuizPage(StoryBookItem book) {
    final StoryQuestionData q = book.quiz;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 45,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: book.color.withAlpha(22),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: book.color, width: 2.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🦉❓', style: TextStyle(fontSize: 44)),
                  const SizedBox(height: 8),
                  Text(
                    'سُؤَالُ الفَهْمِ وَالاسْتِيعَابِ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: book.color),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    q.question,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 19, height: 1.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 55,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(q.options.length, (int idx) {
                final bool isSelected = _storyQuizSelectedOption == idx;
                final bool isCorrect = idx == q.correctIndex;
                Color bgColor = const Color(0xFFE0F2FE);
                Color fgColor = const Color(0xFF0369A1);

                if (isSelected) {
                  if (isCorrect) {
                    bgColor = const Color(0xFF10B981);
                    fgColor = Colors.white;
                  } else {
                    bgColor = const Color(0xFFEF4444);
                    fgColor = Colors.white;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: bgColor,
                        foregroundColor: fgColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: () {
                        final bool alreadyAnsweredCorrectly = _storyQuizSelectedOption == q.correctIndex;
                        setState(() {
                          _storyQuizSelectedOption = idx;
                        });
                        if (isCorrect) {
                          if (!alreadyAnsweredCorrectly) {
                            setState(() => _completedStoriesCount += 1);
                            _saveProgress();
                          }
                          _playAudioTrack(
                            'bravo.mp3',
                            '🎉👏 إِجَابَةٌ صَحِيحَةٌ يَا بَطَلَ القِرَاءَةِ! +20 نَجْمَةً!',
                            bonusStars: alreadyAnsweredCorrectly ? 0 : 20,
                          );
                        } else {
                          _playAudioTrack(
                            'try_again.mp3',
                            'لَا بَأْسَ يَا صَدِيقِي! فَكِّرْ مَرَّةً أُخْرَى وَاخْتَرِ الإِجَابَةَ الصَّحِيحَةَ!',
                          );
                        }
                      },
                      child: Text(
                        q.options[idx],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5),
                      ),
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

  Widget _buildGamesCircleHub() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Center(
        child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
          ),
          itemCount: _games.length,
          itemBuilder: (BuildContext context, int i) {
            final GameCategory g = _games[i];
            return Center(
              child: _buildCircularIconPortal(
                circleSize: 102,
                label: '${g.emoji} ${g.categoryTitle}',
                subLabel: '١٠ أَسْئِلَةٍ مُمْتِعَةٍ',
                imagePath: g.imagePath,
                ringColor: g.color,
                badgeBg: Colors.white,
                onTap: () {
                  setState(() {
                    _selectedGameIndex = i;
                    _currentGameQuestionIndex = 0;
                    _selectedGameOptionIndex = null;
                    _gameCorrectCount = 0;
                    _currentQuestionScored = false;
                    _isGameCompleted = false;
                  });
                  _playAudioTrack(g.audioFile, 'أَجِبْ عَنِ الأَسْئِلَةِ العَشَرَةِ لِتَرْبَحَ النُّجُومَ!');
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSingleGameStage(GameCategory game) {
    if (_isGameCompleted) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(48, 12, 48, 20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(250),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: game.color, width: 5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🏆🎉🌟', style: TextStyle(fontSize: 62)),
              const SizedBox(height: 10),
              Text(
                'أَحْسَنْتَ يَا بَطَلُ! أَكْمَلْتَ لُعْبَةَ: ${game.categoryTitle}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: game.color),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF59E0B), width: 2.5),
                ),
                child: Text(
                  'نَتِيجَتُكَ: $_gameCorrectCount مِنْ ${game.questions.length} إِجَابَاتٍ صَحِيحَةٍ (+25 ⭐)',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    ),
                    onPressed: () {
                      setState(() {
                        _currentGameQuestionIndex = 0;
                        _selectedGameOptionIndex = null;
                        _gameCorrectCount = 0;
                        _currentQuestionScored = false;
                        _isGameCompleted = false;
                        _owlBubble = 'هَيَّا نَلْعَبُ ${game.categoryTitle} مَرَّةً أُخْرَى!';
                      });
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 24),
                    label: const Text('إِعَادَةُ اللُّعْبَةِ 🔄', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedGameIndex = -1;
                        _currentGameQuestionIndex = 0;
                        _selectedGameOptionIndex = null;
                        _isGameCompleted = false;
                        _owlBubble = 'اخْتَرْ لُعْبَةً أُخْرَى مِنَ الأَلْعَابِ العَشَرَةِ!';
                      });
                    },
                    icon: const Icon(Icons.grid_view_rounded, size: 24),
                    label: const Text('اخْتِيَارُ لُعْبَةٍ أُخْرَى 🎮', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final GameQuestion q = game.questions[_currentGameQuestionIndex];
    final bool isLastQ = _currentGameQuestionIndex == game.questions.length - 1;
    final bool hasAnsweredCorrectly = _selectedGameOptionIndex == q.correctIndex;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 8, 32, 14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(248),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: game.color, width: 4.5),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: game.color,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    '${game.emoji} ${game.categoryTitle}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (_currentGameQuestionIndex + 1) / game.questions.length,
                      minHeight: 12,
                      backgroundColor: game.color.withAlpha(35),
                      valueColor: AlwaysStoppedAnimation<Color>(game.color),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                  ),
                  child: Text(
                    'السُّؤَالُ ${_currentGameQuestionIndex + 1} مِنْ ${game.questions.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF92400E)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 42,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: game.color.withAlpha(20),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: game.color.withAlpha(110), width: 2.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(game.emoji, style: const TextStyle(fontSize: 54)),
                          const SizedBox(height: 12),
                          Text(
                            q.question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              height: 1.5,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 58,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ...List.generate(q.options.length, (int optIdx) {
                          final bool isSelected = _selectedGameOptionIndex == optIdx;
                          final bool isCorrect = optIdx == q.correctIndex;
                          Color bgColor = const Color(0xFFE0F2FE);
                          Color fgColor = const Color(0xFF0369A1);

                          if (isSelected) {
                            if (isCorrect) {
                              bgColor = const Color(0xFF10B981);
                              fgColor = Colors.white;
                            } else {
                              bgColor = const Color(0xFFEF4444);
                              fgColor = Colors.white;
                            }
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: bgColor,
                                  foregroundColor: fgColor,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedGameOptionIndex = optIdx;
                                  });
                                  if (isCorrect) {
                                    final int bonus = _currentQuestionScored ? 0 : 10;
                                    if (!_currentQuestionScored) {
                                      setState(() {
                                        _currentQuestionScored = true;
                                        _gameCorrectCount += 1;
                                      });
                                    }
                                    _playAudioTrack(
                                      'bravo.mp3',
                                      '👏 أَحْسَنْتَ يَا بَطَلَ الفُصْحَى! +10 نُجُومٍ!',
                                      bonusStars: bonus,
                                    );
                                  } else {
                                    _playAudioTrack(
                                      'try_again.mp3',
                                      'لَا بَأْسَ يَا صَدِيقِي! حَاوِلْ مَرَّةً أُخْرَى!',
                                    );
                                  }
                                },
                                child: Text(
                                  q.options[optIdx],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19.5),
                                ),
                              ),
                            ),
                          );
                        }),
                        if (hasAnsweredCorrectly) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFF59E0B),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              onPressed: () {
                                if (!isLastQ) {
                                  setState(() {
                                    _currentGameQuestionIndex += 1;
                                    _selectedGameOptionIndex = null;
                                    _currentQuestionScored = false;
                                    _owlBubble = 'السُّؤَالُ ${_currentGameQuestionIndex + 1} مِنْ ${game.questions.length}!';
                                  });
                                } else {
                                  setState(() {
                                    _isGameCompleted = true;
                                    _stars += 25;
                                    _completedEduGamesCount += 1;
                                    _owlBubble = '🏆 مَبْرُوكٌ! أَكْمَلْتَ جَمِيعَ أَسْئِلَةِ ${game.categoryTitle}!';
                                  });
                                  _saveProgress();
                                }
                              },
                              icon: Icon(isLastQ ? Icons.emoji_events_rounded : Icons.arrow_back_rounded, size: 22),
                              label: Text(
                                isLastQ ? 'عَرْضُ النَّتِيجَةِ النِّهَائِيَّةِ (+25 ⭐)' : 'السُّؤَالُ التَّالِي ⬅️',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFunArcadeHub() {
    final List<Map<String, dynamic>> funGames = [
      {'title': 'فَرْقَعَةُ البَالُونَاتِ', 'sub': 'فرقعات وألوان', 'emoji': '🎈', 'color': const Color(0xFFEC4899)},
      {'title': 'مُغَامَرَةُ الطَّائِرَةِ', 'sub': 'طيران ونجوم', 'emoji': '✈️', 'color': const Color(0xFF0284C7)},
      {'title': 'قَفَزَاتُ الأَرْنَبِ', 'sub': 'قفز وتحدي', 'emoji': '🐰', 'color': const Color(0xFF10B981)},
      {'title': 'فَرْقَعَةُ الفُقَاعَاتِ', 'sub': 'سرعة وتركيز', 'emoji': '🫧', 'color': const Color(0xFF8B5CF6)},
      {'title': 'طَائِرَةُ الفَضَاءِ', 'sub': 'ليزر وفرقعات', 'emoji': '🚀', 'color': const Color(0xFFF59E0B)},
      {'title': 'قَفْزَةُ الضِّفْدَعِ', 'sub': 'قفزات في النهر', 'emoji': '🐸', 'color': const Color(0xFF059669)},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Center(
        child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 14,
            crossAxisSpacing: 16,
            childAspectRatio: 1.55,
          ),
          itemCount: funGames.length,
          itemBuilder: (BuildContext context, int i) {
            final item = funGames[i];
            final Color color = item['color'] as Color;
            return Material(
              color: Colors.white.withAlpha(248),
              borderRadius: BorderRadius.circular(26),
              elevation: 6,
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: () {
                  setState(() {
                    _selectedFunGameIndex = i;
                    _owlBubble = '🎮 هَيَّا نَلْعَبُ: ${item['title']}!';
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: color, width: 4),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item['emoji'] as String, style: const TextStyle(fontSize: 42)),
                      const SizedBox(height: 6),
                      Text(
                        item['title'] as String,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
                      ),
                      Text(
                        item['sub'] as String,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                      ),
                      if ((_highScores['fun_$i'] ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '🏆 أَعْلَى دَرَجَةٍ: ${_highScores['fun_$i']}',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSingleFunGameStage(int index) {
    void onGameEnd(int score, int bonusStars) {
      final String key = 'fun_$index';
      final int prevBest = _highScores[key] ?? 0;
      final bool isNewRecord = score > prevBest;
      if (isNewRecord) {
        setState(() => _highScores[key] = score);
      }
      _playAudioTrack(
        'bravo.mp3',
        isNewRecord
            ? '🎉🏆 رَقْمٌ قِيَاسِيٌّ جَدِيدٌ! حَقَّقْتَ $score نُقْطَةً وَرَبِحْتَ $bonusStars نَجْمَةً!'
            : '🏆 مَبْرُوكٌ! حَقَّقْتَ $score نُقْطَةً وَرَبِحْتَ $bonusStars نَجْمَةً!',
        bonusStars: bonusStars,
      );
      _saveProgress();
    }

    void onBackToHub() {
      setState(() {
        _selectedFunGameIndex = -1;
        _owlBubble = 'اخْتَرْ لُعْبَةً أُخْرَى مِنَ الأَلْعَابِ السِّتَّةِ!';
      });
    }

    switch (index) {
      case 0:
        return FunBalloonPopGame(onGameEnd: onGameEnd, onBack: onBackToHub, onSfx: _playFunSfx);
      case 1:
        return FunAirplaneGame(onGameEnd: onGameEnd, onBack: onBackToHub, onSfx: _playFunSfx);
      case 2:
        return FunBunnyJumpGame(onGameEnd: onGameEnd, onBack: onBackToHub, onSfx: _playFunSfx);
      case 3:
        return FunBubbleBlitzGame(onGameEnd: onGameEnd, onBack: onBackToHub, onSfx: _playFunSfx);
      case 4:
        return FunSpacePlaneGame(onGameEnd: onGameEnd, onBack: onBackToHub, onSfx: _playFunSfx);
      default:
        return FunFrogJumpGame(onGameEnd: onGameEnd, onBack: onBackToHub, onSfx: _playFunSfx);
    }
  }
}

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
    final double w = size.width;
    final double h = size.height;
    final double sway = math.sin(progress * math.pi * 2);

    final Paint skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: skyColors,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    final Paint cloudPaint = Paint()..color = Colors.white.withAlpha(205);
    final double cloud1X = ((progress * w * 0.4) + w * 0.15) % (w + 160) - 80;
    final double cloud2X = ((progress * w * 0.25) + w * 0.65) % (w + 180) - 90;
    _drawCloud(canvas, Offset(cloud1X, h * 0.16), 0.9, cloudPaint);
    _drawCloud(canvas, Offset(cloud2X, h * 0.24), 0.75, cloudPaint);

    final Path backHill = Path()
      ..moveTo(0, h * 0.66)
      ..quadraticBezierTo(w * 0.3, h * 0.52, w * 0.6, h * 0.64)
      ..quadraticBezierTo(w * 0.82, h * 0.72, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(backHill, Paint()..color = hillColor.withAlpha(155));

    final Path frontHill = Path()
      ..moveTo(0, h * 0.76)
      ..quadraticBezierTo(w * 0.25, h * 0.70, w * 0.55, h * 0.78)
      ..quadraticBezierTo(w * 0.80, h * 0.84, w, h * 0.73)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frontHill, Paint()..color = hillColor);

    _drawSwayingTree(canvas, Offset(w * 0.12, h * 0.76), 95, sway * 9, const Color(0xFF15803D));
    _drawSwayingTree(canvas, Offset(w * 0.88, h * 0.75), 105, -sway * 10, const Color(0xFF166534));
    _drawSwayingTree(canvas, Offset(w * 0.28, h * 0.70), 65, sway * 6, const Color(0xFF22C55E));

    final Paint flowerPaint = Paint()..color = const Color(0xFFFACC15);
    for (int i = 1; i <= 6; i++) {
      final double fx = (w * i) / 7.0 + (sway * 3);
      final double fy = h * 0.86 + ((i % 2) * 12);
      canvas.drawCircle(Offset(fx, fy), 4.5, flowerPaint);
      canvas.drawCircle(Offset(fx, fy), 1.8, Paint()..color = Colors.white);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawCircle(center, 22 * scale, paint);
    canvas.drawCircle(center + Offset(20 * scale, 4 * scale), 18 * scale, paint);
    canvas.drawCircle(center + Offset(-20 * scale, 5 * scale), 16 * scale, paint);
  }

  void _drawSwayingTree(Canvas canvas, Offset base, double height, double swayOffset, Color leafColor) {
    final Paint trunkPaint = Paint()..color = const Color(0xFF78350F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - 7, base.dy - height * 0.55, 14, height * 0.6),
        const Radius.circular(5),
      ),
      trunkPaint,
    );

    final Offset crownCenter = Offset(base.dx + swayOffset, base.dy - height * 0.68);
    final Paint leafPaint = Paint()..color = leafColor;
    final Paint highlightLeaf = Paint()..color = const Color(0xFF4ADE80).withAlpha(160);

    canvas.drawCircle(crownCenter, height * 0.34, leafPaint);
    canvas.drawCircle(crownCenter + Offset(-height * 0.22, height * 0.08), height * 0.26, leafPaint);
    canvas.drawCircle(crownCenter + Offset(height * 0.22, height * 0.08), height * 0.26, leafPaint);
    canvas.drawCircle(crownCenter + Offset(-height * 0.08, -height * 0.1), height * 0.18, highlightLeaf);
  }

  @override
  bool shouldRepaint(covariant _AnimatedForestLandscapePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.hillColor != hillColor;
}
// ============================================================================
// 6 FUN ARCADE GAMES (بداية + لعب تفاعلي + نهاية ودرجة)
// ============================================================================

typedef FunGameFinishCallback = void Function(int score, int bonusStars);

Widget _buildFunGameShell({
  required Color accentColor,
  required String title,
  required int score,
  required int timeLeft,
  int? lives,
  required Widget child,
}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(248),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accentColor, width: 4.5),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 14, offset: Offset(0, 6))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                Row(
                  children: [
                    if (lives != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white.withAlpha(45), borderRadius: BorderRadius.circular(14)),
                        child: Text(
                          List.generate(3, (i) => i < lives ? '❤️' : '🤍').join(),
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Text('النِّقَاطُ: $score 🎯', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(14)),
                      child: Text('⏱️ $timeLeft ث', style: const TextStyle(color: Color(0xFF92400E), fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(bottom: Radius.circular(23)), child: child)),
        ],
      ),
    ),
  );
}

Widget _buildFunStartOverlay({
  required String emoji,
  required String title,
  required String description,
  required Color color,
  required VoidCallback onStart,
}) {
  return Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 480),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(245),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: color, width: 3.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 58)),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            ),
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded, size: 28),
            label: const Text('اِبْدَأِ اللَّعْبَةَ 🚀', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ),
  );
}

Widget _buildFunEndOverlay({
  required Color color,
  required int score,
  required int starsEarned,
  required String rankLabel,
  required VoidCallback onReplay,
  required VoidCallback onBack,
}) {
  return Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 500),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(250),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color, width: 4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆🎉🌟', style: TextStyle(fontSize: 54)),
          const SizedBox(height: 6),
          Text('اِنْتَهَتِ اللَّعْبَةُ! $rankLabel', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF59E0B), width: 2),
            ),
            child: Text(
              'دَرَجَتُكَ النِّهَائِيَّةُ: $score نُقْطَةً  •  +$starsEarned ⭐',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0284C7), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                onPressed: onReplay,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('الْعَبْ مَرَّةً أُخْرَى 🔄', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                onPressed: onBack,
                icon: const Icon(Icons.grid_view_rounded),
                label: const Text('لُعْبَةٌ أُخْرَى 🎮', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BalloonEntity {
  double x;
  double y;
  double speed;
  String emoji;
  int points;
  _BalloonEntity({required this.x, required this.y, required this.speed, required this.emoji, required this.points});
}

class _PopFx {
  double x;
  double y;
  String text;
  int ticks;
  _PopFx({required this.x, required this.y, required this.text, this.ticks = 14});
}

class FunBalloonPopGame extends StatefulWidget {
  final FunGameFinishCallback onGameEnd;
  final VoidCallback onBack;
  final ValueChanged<String> onSfx;
  const FunBalloonPopGame({super.key, required this.onGameEnd, required this.onBack, required this.onSfx});

  @override
  State<FunBalloonPopGame> createState() => _FunBalloonPopGameState();
}

class _FunBalloonPopGameState extends State<FunBalloonPopGame> {
  final math.Random _rng = math.Random();
  Timer? _loopTimer;
  Timer? _secTimer;
  int _phase = 0;
  int _score = 0;
  int _timeLeft = 30;
  int _earnedStars = 0;
  double _w = 600;
  double _h = 350;
  final List<_BalloonEntity> _balloons = [];
  final List<_PopFx> _pops = [];
  int _spawnTick = 0;

  void _startGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    setState(() {
      _phase = 1;
      _score = 0;
      _timeLeft = 30;
      _balloons.clear();
      _pops.clear();
    });
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 1) {
        _finishGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
    _loopTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _phase != 1) return;
      setState(() {
        _spawnTick++;
        if (_spawnTick % 14 == 0) {
          final bool isStar = _rng.nextInt(5) == 0;
          final List<String> icons = ['🎈', '🔴', '🟡', '🟢', '🔵', '🟣'];
          _balloons.add(_BalloonEntity(
            x: 30 + _rng.nextDouble() * math.max(50, _w - 90),
            y: _h + 20,
            speed: 2.2 + _rng.nextDouble() * 2.5,
            emoji: isStar ? '🌟' : icons[_rng.nextInt(icons.length)],
            points: isStar ? 3 : 1,
          ));
        }
        for (final b in _balloons) {
          b.y -= b.speed;
        }
        _balloons.removeWhere((b) => b.y < -70);
        for (final p in _pops) {
          p.ticks--;
          p.y -= 1.2;
        }
        _pops.removeWhere((p) => p.ticks <= 0);
      });
    });
  }

  void _finishGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    final int stars = (_score ~/ 3).clamp(5, 30);
    setState(() {
      _phase = 2;
      _timeLeft = 0;
      _earnedStars = stars;
    });
    widget.onGameEnd(_score, stars);
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildFunGameShell(
      accentColor: const Color(0xFFEC4899),
      title: '🎈 فَرْقَعَةُ البَالُونَاتِ السَّعِيدَةِ',
      score: _score,
      timeLeft: _timeLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _w = constraints.maxWidth;
          _h = constraints.maxHeight;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFBAE6FD), Color(0xFFFDF2F8)],
              ),
            ),
            child: Stack(
              children: [
                if (_phase == 1) ...[
                  ..._balloons.map((b) => Positioned(
                        left: b.x,
                        top: b.y,
                        child: GestureDetector(
                          onTap: () {
                            widget.onSfx(b.points > 1 ? 'star' : 'pop');
                            setState(() {
                              _score += b.points;
                              _pops.add(_PopFx(x: b.x, y: b.y, text: '💥 +${b.points}'));
                              _balloons.remove(b);
                            });
                          },
                          child: Text(b.emoji, style: const TextStyle(fontSize: 52)),
                        ),
                      )),
                  ..._pops.map((p) => Positioned(
                        left: p.x,
                        top: p.y,
                        child: Text(p.text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFDB2777))),
                      )),
                ],
                if (_phase == 0)
                  _buildFunStartOverlay(
                    emoji: '🎈💥',
                    title: 'فَرْقَعَةُ البَالُونَاتِ',
                    description: 'اِضْغَطْ عَلَى البَالُونَاتِ الصَّاعِدَةِ لِتُفَرْقِعَهَا! البَالُونُ النَّجْمِيُّ (🌟) يُعْطِي ٣ نِقَاطٍ!',
                    color: const Color(0xFFEC4899),
                    onStart: _startGame,
                  ),
                if (_phase == 2)
                  _buildFunEndOverlay(
                    color: const Color(0xFFEC4899),
                    score: _score,
                    starsEarned: _earnedStars,
                    rankLabel: _score >= 20 ? 'سَرِيعٌ جِدّاً!' : 'أَحْسَنْتَ!',
                    onReplay: _startGame,
                    onBack: widget.onBack,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SkyItem {
  double x;
  double y;
  bool isHazard;
  String emoji;
  _SkyItem({required this.x, required this.y, required this.isHazard, required this.emoji});
}

class FunAirplaneGame extends StatefulWidget {
  final FunGameFinishCallback onGameEnd;
  final VoidCallback onBack;
  final ValueChanged<String> onSfx;
  const FunAirplaneGame({super.key, required this.onGameEnd, required this.onBack, required this.onSfx});

  @override
  State<FunAirplaneGame> createState() => _FunAirplaneGameState();
}

class _FunAirplaneGameState extends State<FunAirplaneGame> {
  final math.Random _rng = math.Random();
  Timer? _loopTimer;
  Timer? _secTimer;
  int _phase = 0;
  int _score = 0;
  int _timeLeft = 30;
  int _lives = 3;
  int _earnedStars = 0;
  double _w = 600;
  double _h = 350;
  double _planeY = 140;
  double _planeVy = 0;
  int _tick = 0;
  final List<_SkyItem> _items = [];

  void _startGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    setState(() {
      _phase = 1;
      _score = 0;
      _timeLeft = 30;
      _lives = 3;
      _planeY = _h * 0.45;
      _planeVy = 0;
      _items.clear();
    });
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 1) {
        _finishGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
    _loopTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _phase != 1) return;
      setState(() {
        _tick++;
        _planeVy += 0.35;
        _planeY = (_planeY + _planeVy).clamp(10.0, math.max(20.0, _h - 60));
        if (_planeY >= _h - 60) _planeVy = 0;

        if (_tick % 20 == 0) {
          final bool hazard = _rng.nextInt(3) == 0;
          _items.add(_SkyItem(
            x: _w + 20,
            y: 25 + _rng.nextDouble() * math.max(40, _h - 85),
            isHazard: hazard,
            emoji: hazard ? '⛈️' : (_rng.nextBool() ? '⭐' : '🪙'),
          ));
        }
        final double planeX = _w * 0.16;
        final List<_SkyItem> toRemove = [];
        for (final item in _items) {
          item.x -= 4.8;
          if ((item.x - planeX).abs() < 42 && (item.y - _planeY).abs() < 42) {
            toRemove.add(item);
            if (item.isHazard) {
              widget.onSfx('hit');
              _lives--;
              if (_lives <= 0) {
                _finishGame();
                return;
              }
            } else {
              widget.onSfx('star');
              _score += item.emoji == '⭐' ? 3 : 2;
            }
          } else if (item.x < -60) {
            toRemove.add(item);
          }
        }
        _items.removeWhere((e) => toRemove.contains(e));
      });
    });
  }

  void _finishGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    final int stars = (_score ~/ 2).clamp(5, 30);
    setState(() {
      _phase = 2;
      _earnedStars = stars;
    });
    widget.onGameEnd(_score, stars);
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildFunGameShell(
      accentColor: const Color(0xFF0284C7),
      title: '✈️ مُغَامَرَةُ الطَّائِرَةِ السَّرِيعَةِ',
      score: _score,
      timeLeft: _timeLeft,
      lives: _lives,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _w = constraints.maxWidth;
          _h = constraints.maxHeight;
          return GestureDetector(
            onTapDown: (_) {
              if (_phase == 1) {
                widget.onSfx('jump');
                setState(() => _planeVy = -6.8);
              }
            },
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF38BDF8), Color(0xFFE0F2FE)],
                ),
              ),
              child: Stack(
                children: [
                  if (_phase == 1) ...[
                    Positioned(
                      left: _w * 0.16,
                      top: _planeY,
                      child: const Text('✈️', style: TextStyle(fontSize: 48)),
                    ),
                    ..._items.map((item) => Positioned(
                          left: item.x,
                          top: item.y,
                          child: Text(item.emoji, style: const TextStyle(fontSize: 40)),
                        )),
                    const Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Text(
                        'اِضْغَطْ فِي أَيِّ مَكَانٍ لِتَرْتَفِعَ الطَّائِرَةُ! اِجْمَعِ النُّجُومَ ⭐ وَتَجَنَّبِ الغُيُومَ ⛈️',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0369A1)),
                      ),
                    ),
                  ],
                  if (_phase == 0)
                    _buildFunStartOverlay(
                      emoji: '✈️⭐',
                      title: 'مُغَامَرَةُ الطَّائِرَةِ',
                      description: 'حَلِّقْ بِطَائِرَتِكَ فِي السَّمَاءِ! اِضْغَطْ عَلَى الشَّاشَةِ لِتَرْتَفِعَ، وَاِجْمَعِ النُّجُومَ وَتَجَنَّبِ العَوَاصِفَ!',
                      color: const Color(0xFF0284C7),
                      onStart: _startGame,
                    ),
                  if (_phase == 2)
                    _buildFunEndOverlay(
                      color: const Color(0xFF0284C7),
                      score: _score,
                      starsEarned: _earnedStars,
                      rankLabel: _score >= 15 ? 'طَيَّارٌ بَطَلٌ!' : 'رِحْلَةٌ مُمْتِعَةٌ!',
                      onReplay: _startGame,
                      onBack: widget.onBack,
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

class _RunnerObj {
  double x;
  bool isReward;
  bool high;
  String emoji;
  _RunnerObj({required this.x, required this.isReward, required this.high, required this.emoji});
}

class FunBunnyJumpGame extends StatefulWidget {
  final FunGameFinishCallback onGameEnd;
  final VoidCallback onBack;
  final ValueChanged<String> onSfx;
  const FunBunnyJumpGame({super.key, required this.onGameEnd, required this.onBack, required this.onSfx});

  @override
  State<FunBunnyJumpGame> createState() => _FunBunnyJumpGameState();
}

class _FunBunnyJumpGameState extends State<FunBunnyJumpGame> {
  final math.Random _rng = math.Random();
  Timer? _loopTimer;
  Timer? _secTimer;
  int _phase = 0;
  int _score = 0;
  int _timeLeft = 30;
  int _lives = 3;
  int _earnedStars = 0;
  double _w = 600;
  double _jumpOffset = 0;
  double _jumpVy = 0;
  int _tick = 0;
  final List<_RunnerObj> _objs = [];

  void _startGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    setState(() {
      _phase = 1;
      _score = 0;
      _timeLeft = 30;
      _lives = 3;
      _jumpOffset = 0;
      _jumpVy = 0;
      _objs.clear();
    });
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 1) {
        _finishGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
    _loopTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _phase != 1) return;
      setState(() {
        _tick++;
        if (_jumpOffset > 0 || _jumpVy > 0) {
          _jumpOffset += _jumpVy;
          _jumpVy -= 0.95;
          if (_jumpOffset <= 0) {
            _jumpOffset = 0;
            _jumpVy = 0;
          }
        }
        if (_tick % 28 == 0) {
          final bool reward = _rng.nextBool();
          _objs.add(_RunnerObj(
            x: _w + 20,
            isReward: reward,
            high: reward,
            emoji: reward ? (_rng.nextBool() ? '🥕' : '⭐') : (_rng.nextBool() ? '🪨' : '🪵'),
          ));
        }
        final double bunnyX = _w * 0.18;
        final List<_RunnerObj> removeList = [];
        for (final o in _objs) {
          o.x -= 5.8;
          final double objYOffset = o.high ? 75.0 : 0.0;
          if ((o.x - bunnyX).abs() < 36 && (_jumpOffset - objYOffset).abs() < 42) {
            removeList.add(o);
            if (o.isReward) {
              widget.onSfx('star');
              _score += o.emoji == '⭐' ? 3 : 2;
            } else {
              widget.onSfx('hit');
              _lives--;
              if (_lives <= 0) {
                _finishGame();
                return;
              }
            }
          } else if (o.x < -50) {
            removeList.add(o);
            if (!o.isReward) _score += 1;
          }
        }
        _objs.removeWhere((e) => removeList.contains(e));
      });
    });
  }

  void _jump() {
    if (_phase == 1 && _jumpOffset <= 2) {
      widget.onSfx('jump');
      setState(() => _jumpVy = 14.5);
    }
  }

  void _finishGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    final int stars = (_score ~/ 2).clamp(5, 30);
    setState(() {
      _phase = 2;
      _earnedStars = stars;
    });
    widget.onGameEnd(_score, stars);
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildFunGameShell(
      accentColor: const Color(0xFF10B981),
      title: '🐰 قَفَزَاتُ الأَرْنَبِ المَرِحِ',
      score: _score,
      timeLeft: _timeLeft,
      lives: _lives,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _w = constraints.maxWidth;
          return GestureDetector(
            onTapDown: (_) => _jump(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFBAE6FD), Color(0xFFDCFCE7)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 55,
                    child: Container(color: const Color(0xFF22C55E)),
                  ),
                  if (_phase == 1) ...[
                    Positioned(
                      left: _w * 0.18,
                      bottom: 48 + _jumpOffset,
                      child: const Text('🐰', style: TextStyle(fontSize: 52)),
                    ),
                    ..._objs.map((o) => Positioned(
                          left: o.x,
                          bottom: o.high ? 115 : 48,
                          child: Text(o.emoji, style: const TextStyle(fontSize: 40)),
                        )),
                    const Positioned(
                      top: 12,
                      left: 0,
                      right: 0,
                      child: Text(
                        'اِضْغَطْ لِيَقْفِزَ الأَرْنَبُ فَوْقَ الصُّخُورِ 🪨 وَيَأْكُلَ الجَزَرَ 🥕!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF065F46)),
                      ),
                    ),
                  ],
                  if (_phase == 0)
                    _buildFunStartOverlay(
                      emoji: '🐰🥕',
                      title: 'قَفَزَاتُ الأَرْنَبِ',
                      description: 'اِضْغَطْ عَلَى الشَّاشَةِ لِيَقْفِزَ الأَرْنَبُ فَوْقَ الصُّخُورِ وَيَلْتَقِطَ الجَزَرَ وَالنُّجُومَ!',
                      color: const Color(0xFF10B981),
                      onStart: _startGame,
                    ),
                  if (_phase == 2)
                    _buildFunEndOverlay(
                      color: const Color(0xFF10B981),
                      score: _score,
                      starsEarned: _earnedStars,
                      rankLabel: _score >= 18 ? 'أَرْنَبٌ قَافِزٌ بَطَلٌ!' : 'قَفَزَاتٌ رَائِعَةٌ!',
                      onReplay: _startGame,
                      onBack: widget.onBack,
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

class _BubbleEntity {
  double x;
  double y;
  double dx;
  double dy;
  double size;
  Color color;
  int points;
  int ttl;
  _BubbleEntity({required this.x, required this.y, required this.dx, required this.dy, required this.size, required this.color, required this.points, required this.ttl});
}

class FunBubbleBlitzGame extends StatefulWidget {
  final FunGameFinishCallback onGameEnd;
  final VoidCallback onBack;
  final ValueChanged<String> onSfx;
  const FunBubbleBlitzGame({super.key, required this.onGameEnd, required this.onBack, required this.onSfx});

  @override
  State<FunBubbleBlitzGame> createState() => _FunBubbleBlitzGameState();
}

class _FunBubbleBlitzGameState extends State<FunBubbleBlitzGame> {
  final math.Random _rng = math.Random();
  Timer? _loopTimer;
  Timer? _secTimer;
  int _phase = 0;
  int _score = 0;
  int _timeLeft = 25;
  int _earnedStars = 0;
  double _w = 600;
  double _h = 350;
  int _tick = 0;
  final List<_BubbleEntity> _bubbles = [];
  final List<_PopFx> _pops = [];

  void _startGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    setState(() {
      _phase = 1;
      _score = 0;
      _timeLeft = 25;
      _bubbles.clear();
      _pops.clear();
    });
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 1) {
        _finishGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
    _loopTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _phase != 1) return;
      setState(() {
        _tick++;
        if (_tick % 12 == 0 && _bubbles.length < 10) {
          final bool gold = _rng.nextInt(5) == 0;
          final List<Color> colors = [const Color(0xFF8B5CF6), const Color(0xFF06B6D4), const Color(0xFFEC4899), const Color(0xFF10B981)];
          _bubbles.add(_BubbleEntity(
            x: 24 + _rng.nextDouble() * math.max(50, _w - 100),
            y: 24 + _rng.nextDouble() * math.max(50, _h - 100),
            dx: (_rng.nextDouble() - 0.5) * 2.5,
            dy: (_rng.nextDouble() - 0.5) * 2.5,
            size: gold ? 66 : 56 + _rng.nextDouble() * 18,
            color: gold ? const Color(0xFFF59E0B) : colors[_rng.nextInt(colors.length)],
            points: gold ? 4 : 1,
            ttl: 95,
          ));
        }
        for (final b in _bubbles) {
          b.x = (b.x + b.dx).clamp(10.0, math.max(20.0, _w - b.size - 10));
          b.y = (b.y + b.dy).clamp(10.0, math.max(20.0, _h - b.size - 10));
          b.ttl--;
        }
        _bubbles.removeWhere((b) => b.ttl <= 0);
        for (final p in _pops) {
          p.ticks--;
          p.y -= 1.0;
        }
        _pops.removeWhere((p) => p.ticks <= 0);
      });
    });
  }

  void _finishGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    final int stars = (_score ~/ 3).clamp(5, 30);
    setState(() {
      _phase = 2;
      _earnedStars = stars;
    });
    widget.onGameEnd(_score, stars);
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildFunGameShell(
      accentColor: const Color(0xFF8B5CF6),
      title: '🫧 فَرْقَعَةُ الفُقَاعَاتِ المُلَوَّنَةِ',
      score: _score,
      timeLeft: _timeLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _w = constraints.maxWidth;
          _h = constraints.maxHeight;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF5F3FF), Color(0xFFE0F2FE)],
              ),
            ),
            child: Stack(
              children: [
                if (_phase == 1) ...[
                  ..._bubbles.map((b) => Positioned(
                        left: b.x,
                        top: b.y,
                        child: GestureDetector(
                          onTap: () {
                            widget.onSfx(b.points > 1 ? 'star' : 'pop');
                            setState(() {
                              _score += b.points;
                              _pops.add(_PopFx(x: b.x, y: b.y, text: '✨ +${b.points}'));
                              _bubbles.remove(b);
                            });
                          },
                          child: Container(
                            width: b.size,
                            height: b.size,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: b.color.withAlpha(65),
                              border: Border.all(color: b.color, width: 3),
                            ),
                            child: Text(b.points > 1 ? '⭐' : '🫧', style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                      )),
                  ..._pops.map((p) => Positioned(
                        left: p.x,
                        top: p.y,
                        child: Text(p.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED))),
                      )),
                ],
                if (_phase == 0)
                  _buildFunStartOverlay(
                    emoji: '🫧✨',
                    title: 'فَرْقَعَةُ الفُقَاعَاتِ',
                    description: 'فَرْقِعِ الفُقَاعَاتِ المُلَوَّنَةَ بِسُرْعَةٍ قَبْلَ أَنْ تَخْتَفِيَ! الفُقَاعَةُ الذَّهَبِيَّةُ (⭐) بـ ٤ نِقَاطٍ!',
                    color: const Color(0xFF8B5CF6),
                    onStart: _startGame,
                  ),
                if (_phase == 2)
                  _buildFunEndOverlay(
                    color: const Color(0xFF8B5CF6),
                    score: _score,
                    starsEarned: _earnedStars,
                    rankLabel: _score >= 22 ? 'أُسْطُورَةُ الفُقَاعَاتِ!' : 'أَدَاءٌ مُمْتَازٌ!',
                    onReplay: _startGame,
                    onBack: widget.onBack,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SpaceTarget {
  double x;
  double y;
  String emoji;
  int points;
  _SpaceTarget({required this.x, required this.y, required this.emoji, required this.points});
}

class _LaserShot {
  double x;
  double y;
  _LaserShot({required this.x, required this.y});
}

class FunSpacePlaneGame extends StatefulWidget {
  final FunGameFinishCallback onGameEnd;
  final VoidCallback onBack;
  final ValueChanged<String> onSfx;
  const FunSpacePlaneGame({super.key, required this.onGameEnd, required this.onBack, required this.onSfx});

  @override
  State<FunSpacePlaneGame> createState() => _FunSpacePlaneGameState();
}

class _FunSpacePlaneGameState extends State<FunSpacePlaneGame> {
  final math.Random _rng = math.Random();
  Timer? _loopTimer;
  Timer? _secTimer;
  int _phase = 0;
  int _score = 0;
  int _timeLeft = 30;
  int _earnedStars = 0;
  double _w = 600;
  double _h = 350;
  double _shipX = 280;
  int _tick = 0;
  final List<_SpaceTarget> _targets = [];
  final List<_LaserShot> _lasers = [];
  final List<_PopFx> _pops = [];

  void _startGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    setState(() {
      _phase = 1;
      _score = 0;
      _timeLeft = 30;
      _shipX = _w / 2 - 24;
      _targets.clear();
      _lasers.clear();
      _pops.clear();
    });
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 1) {
        _finishGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
    _loopTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _phase != 1) return;
      setState(() {
        _tick++;
        if (_tick % 10 == 0) {
          _lasers.add(_LaserShot(x: _shipX + 22, y: _h - 75));
        }
        if (_tick % 18 == 0) {
          final bool gem = _rng.nextInt(4) == 0;
          _targets.add(_SpaceTarget(
            x: 24 + _rng.nextDouble() * math.max(50, _w - 80),
            y: -30,
            emoji: gem ? '💎' : (_rng.nextBool() ? '🟣' : '🛸'),
            points: gem ? 3 : 1,
          ));
        }
        for (final l in _lasers) {
          l.y -= 9.5;
        }
        _lasers.removeWhere((l) => l.y < -20);
        for (final t in _targets) {
          t.y += 2.6;
        }
        final List<_LaserShot> hitLasers = [];
        final List<_SpaceTarget> hitTargets = [];
        for (final l in _lasers) {
          for (final t in _targets) {
            if ((l.x - (t.x + 20)).abs() < 30 && (l.y - (t.y + 20)).abs() < 30) {
              hitLasers.add(l);
              hitTargets.add(t);
              widget.onSfx(t.points > 1 ? 'star' : 'pop');
              _score += t.points;
              _pops.add(_PopFx(x: t.x, y: t.y, text: '💥 +${t.points}'));
              break;
            }
          }
        }
        _lasers.removeWhere((l) => hitLasers.contains(l));
        _targets.removeWhere((t) => hitTargets.contains(t) || t.y > _h + 20);
        for (final p in _pops) {
          p.ticks--;
        }
        _pops.removeWhere((p) => p.ticks <= 0);
      });
    });
  }

  void _finishGame() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    final int stars = (_score ~/ 3).clamp(5, 30);
    setState(() {
      _phase = 2;
      _earnedStars = stars;
    });
    widget.onGameEnd(_score, stars);
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _secTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildFunGameShell(
      accentColor: const Color(0xFFF59E0B),
      title: '🚀 طَائِرَةُ الفَضَاءِ وَاللَّيْزَرُ',
      score: _score,
      timeLeft: _timeLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _w = constraints.maxWidth;
          _h = constraints.maxHeight;
          return GestureDetector(
            onHorizontalDragUpdate: (details) {
              if (_phase == 1) {
                setState(() => _shipX = (_shipX + details.delta.dx).clamp(10.0, math.max(20.0, _w - 60)));
              }
            },
            onTapDown: (details) {
              if (_phase == 1) {
                setState(() => _shipX = (details.localPosition.dx - 24).clamp(10.0, math.max(20.0, _w - 60)));
              }
            },
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                ),
              ),
              child: Stack(
                children: [
                  if (_phase == 1) ...[
                    ..._lasers.map((l) => Positioned(
                          left: l.x,
                          top: l.y,
                          child: Container(
                            width: 6,
                            height: 18,
                            decoration: BoxDecoration(color: const Color(0xFFFACC15), borderRadius: BorderRadius.circular(4)),
                          ),
                        )),
                    ..._targets.map((t) => Positioned(
                          left: t.x,
                          top: t.y,
                          child: Text(t.emoji, style: const TextStyle(fontSize: 40)),
                        )),
                    ..._pops.map((p) => Positioned(
                          left: p.x,
                          top: p.y,
                          child: Text(p.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFACC15))),
                        )),
                    Positioned(
                      left: _shipX,
                      bottom: 14,
                      child: const Text('🚀', style: TextStyle(fontSize: 48)),
                    ),
                  ],
                  if (_phase == 0)
                    _buildFunStartOverlay(
                      emoji: '🚀💥',
                      title: 'طَائِرَةُ الفَضَاءِ',
                      description: 'حَرِّكْ طَائِرَةَ الفَضَاءِ يَمِيناً وَيَسَاراً بِالْمَسْحِ أَوِ الضَّغْطِ لِتُفَرْقِعَ الكُرَاتِ وَالجَوَاهِرَ 💎!',
                      color: const Color(0xFFF59E0B),
                      onStart: _startGame,
                    ),
                  if (_phase == 2)
                    _buildFunEndOverlay(
                      color: const Color(0xFFF59E0B),
                      score: _score,
                      starsEarned: _earnedStars,
                      rankLabel: _score >= 20 ? 'قَائِدُ الفَضَاءِ!' : 'مُغَامَرَةٌ رَائِعَةٌ!',
                      onReplay: _startGame,
                      onBack: widget.onBack,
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

class FunFrogJumpGame extends StatefulWidget {
  final FunGameFinishCallback onGameEnd;
  final VoidCallback onBack;
  final ValueChanged<String> onSfx;
  const FunFrogJumpGame({super.key, required this.onGameEnd, required this.onBack, required this.onSfx});

  @override
  State<FunFrogJumpGame> createState() => _FunFrogJumpGameState();
}

class _FunFrogJumpGameState extends State<FunFrogJumpGame> {
  final math.Random _rng = math.Random();
  Timer? _secTimer;
  int _phase = 0;
  int _score = 0;
  int _timeLeft = 30;
  int _lives = 3;
  int _earnedStars = 0;
  int _frogLane = 1;
  bool _isJumping = false;
  List<String> _laneRewards = ['⭐', '🪷', '🐊'];

  void _randomizeLanes() {
    final List<String> pool = ['⭐', '🪷', '🐊'];
    pool.shuffle(_rng);
    _laneRewards = pool;
  }

  void _startGame() {
    _secTimer?.cancel();
    setState(() {
      _phase = 1;
      _score = 0;
      _timeLeft = 30;
      _lives = 3;
      _frogLane = 1;
      _isJumping = false;
      _randomizeLanes();
    });
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft <= 1) {
        _finishGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _jumpToLane(int lane) {
    if (_phase != 1) return;
    final String landed = _laneRewards[lane];
    setState(() {
      _frogLane = lane;
      _isJumping = true;
      if (landed == '🐊') {
        widget.onSfx('hit');
        _lives--;
        if (_lives <= 0) {
          _finishGame();
          return;
        }
      } else {
        widget.onSfx(landed == '⭐' ? 'star' : 'jump');
        _score += landed == '⭐' ? 3 : 1;
      }
      _randomizeLanes();
    });
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _isJumping = false);
    });
  }

  void _finishGame() {
    _secTimer?.cancel();
    final int stars = (_score ~/ 2).clamp(5, 30);
    setState(() {
      _phase = 2;
      _earnedStars = stars;
    });
    widget.onGameEnd(_score, stars);
  }

  @override
  void dispose() {
    _secTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildFunGameShell(
      accentColor: const Color(0xFF059669),
      title: '🐸 قَفْزَةُ الضِّفْدَعِ عَلَى الأَوْرَاقِ',
      score: _score,
      timeLeft: _timeLeft,
      lives: _lives,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
          ),
        ),
        child: Stack(
          children: [
            if (_phase == 1)
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Text(
                    'اِضْغَطْ عَلَى الوَرَقَةِ الآمِنَةِ لِيَقْفِزَ الضِّفْدَعُ! اِجْمَعِ النُّجُومَ ⭐ وَاحْذَرِ التِّمْسَاحَ 🐊!',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(3, (int lane) {
                      return GestureDetector(
                        onTap: () => _jumpToLane(lane),
                        child: Container(
                          width: 130,
                          height: 110,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            borderRadius: BorderRadius.circular(55),
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                          ),
                          child: Text(_laneRewards[lane], style: const TextStyle(fontSize: 48)),
                        ),
                      );
                    }),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(3, (int lane) {
                      return SizedBox(
                        width: 130,
                        height: 75,
                        child: Center(
                          child: AnimatedSlide(
                            offset: Offset(0, (_frogLane == lane && _isJumping) ? -0.45 : 0),
                            duration: const Duration(milliseconds: 160),
                            child: _frogLane == lane
                                ? const Text('🐸', style: TextStyle(fontSize: 54))
                                : const SizedBox.shrink(),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            if (_phase == 0)
              _buildFunStartOverlay(
                emoji: '🐸🪷',
                title: 'قَفْزَةُ الضِّفْدَعِ',
                description: 'اِخْتَرْ وَرَقَةَ النَّهْرِ الَّتِي تَحْمِلُ النَّجْمَةَ ⭐ أَوِ الزَّهْرَةَ 🪷 لِيَقْفِزَ إِلَيْهَا الضِّفْدَعُ، وَابْتَعِدْ عَنِ التِّمْسَاحِ 🐊!',
                color: const Color(0xFF059669),
                onStart: _startGame,
              ),
            if (_phase == 2)
              _buildFunEndOverlay(
                color: const Color(0xFF059669),
                score: _score,
                starsEarned: _earnedStars,
                rankLabel: _score >= 20 ? 'ضِفْدَعٌ ذَكِيٌّ وَسَرِيعٌ!' : 'قَفَزَاتٌ مُمْتِعَةٌ!',
                onReplay: _startGame,
                onBack: widget.onBack,
              ),
          ],
        ),
      ),
    );
  }
}
