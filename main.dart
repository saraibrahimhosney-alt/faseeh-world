import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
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

class ArcadeGameInfo {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;

  const ArcadeGameInfo({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
  });
}

class ArcadeChoiceItem {
  final String word;
  final String emoji;
  final Color color;

  const ArcadeChoiceItem({
    required this.word,
    this.emoji = '',
    this.color = const Color(0xFF0284C7),
  });
}

class ArcadeRoundData {
  final String prompt;
  final String target;
  final List<ArcadeChoiceItem> items;

  const ArcadeRoundData({
    required this.prompt,
    required this.target,
    required this.items,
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
  int _currentGameQuestionIndex = 0;
  int? _selectedGameOptionIndex;
  int _gameCorrectCount = 0;
  bool _currentQuestionScored = false;
  bool _isGameCompleted = false;

  int _selectedArcadeIndex = -1;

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

  final List<ArcadeGameInfo> _arcadeGamesList = const [
    ArcadeGameInfo(
      title: 'صَيْدُ الأَسْمَاكِ',
      subtitle: 'اصْطَدِ السَّمَكَةَ الصَّحِيحَةَ',
      emoji: '🎣',
      color: Color(0xFF0284C7),
    ),
    ArcadeGameInfo(
      title: 'فَرْقَعَةُ البَالُونَاتِ',
      subtitle: 'فَرْقِعِ البَالُونَ الصَّحِيحَ',
      emoji: '🎈',
      color: Color(0xFFEC4899),
    ),
    ArcadeGameInfo(
      title: 'طَائِرَةُ الحُرُوفِ',
      subtitle: 'حَلِّقْ نَحْوَ الحَرْفِ الصَّحِيحِ',
      emoji: '✈️',
      color: Color(0xFF0EA5E9),
    ),
    ArcadeGameInfo(
      title: 'صَارُوخُ الفَضَاءِ',
      subtitle: 'انْطَلِقْ إِلَى الكَوْكَبِ الصَّحِيحِ',
      emoji: '🚀',
      color: Color(0xFF7C3AED),
    ),
    ArcadeGameInfo(
      title: 'سَلَّةُ الفَوَاكِهِ',
      subtitle: 'الْتَقِطِ التُّفَّاحَةَ الصَّحِيحَةَ',
      emoji: '🧺',
      color: Color(0xFF16A34A),
    ),
    ArcadeGameInfo(
      title: 'قَفْزَةُ الضِّفْدَعِ',
      subtitle: 'اعْبُرِ النَّهْرَ بِذَكَاءٍ',
      emoji: '🐸',
      color: Color(0xFF0D9488),
    ),
  ];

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
    if ((_screenIndex == 4 || _screenIndex == 5) && _isVideoExpanded) return true;
    if (_screenIndex == 6 && _selectedArcadeIndex != -1) return true;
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
      } else if ((_screenIndex == 4 || _screenIndex == 5) && _isVideoExpanded) {
        _isVideoExpanded = false;
      } else if (_screenIndex == 6 && _selectedArcadeIndex != -1) {
        _selectedArcadeIndex = -1;
        _owlBubble = 'اخْتَرْ لُعْبَةً حَرَكِيَّةً مِنَ الأَلْعَابِ السِّتَّةِ المُمْتِعَةِ!';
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
                    _currentGameQuestionIndex = 0;
                    _selectedGameOptionIndex = null;
                    _isGameCompleted = false;
                    _selectedArcadeIndex = -1;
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
                      _selectedArcadeIndex = -1;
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
                child: ClipOval(child: Image.asset('assets/images/owl_mascot.png', width: 46, height: 46, fit: BoxFit.cover)),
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
          Container(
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
              ],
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
      if (_selectedArcadeIndex == -1) {
        return _buildArcadeGamesHub();
      }
      return _ArcadeGameStage(
        gameIndex: _selectedArcadeIndex,
        onReward: (String msg, int pts, {String soundFile = 'bravo.mp3'}) {
          _playAudioTrack(soundFile, msg, bonusStars: pts);
        },
      );
    }
    return _buildMainLobby();
  }

  Widget _buildArcadeGamesHub() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Center(
        child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 18,
            childAspectRatio: 1.55,
          ),
          itemCount: _arcadeGamesList.length,
          itemBuilder: (BuildContext context, int idx) {
            final ArcadeGameInfo game = _arcadeGamesList[idx];
            return Material(
              color: Colors.white.withAlpha(246),
              borderRadius: BorderRadius.circular(26),
              elevation: 6,
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: () {
                  setState(() {
                    _selectedArcadeIndex = idx;
                    _owlBubble = '🎮 هَيَّا نَلْعَبُ: ${game.title}!';
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: game.color, width: 4),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: game.color.withAlpha(30),
                        ),
                        child: Text(game.emoji, style: const TextStyle(fontSize: 38)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        game.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: game.color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        game.subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF475569),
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
              label: '❓ الأَسْئِلَةُ',
              subLabel: '10 Quizzes • 100 Qs',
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
                  _owlBubble = '👏 اخْتَرْ تَحَدِّياً مِنَ الأَسْئِلَةِ العَشَرَةِ المُمْتِعَةِ!';
                });
              },
            ),
            const SizedBox(width: 14),
            _buildCircularIconPortal(
              label: '🎮 أَلْعَابٌ حَرَكِيَّةٌ',
              subLabel: '6 Interactive Games',
              imagePath: 'assets/images/card_songs.png',
              ringColor: const Color(0xFF10B981),
              badgeBg: const Color(0xFFECFDF5),
              onTap: () async {
                await _player.stop();
                await _stopNatureAmbience();
                setState(() {
                  _isPlaying = false;
                  _screenIndex = 6;
                  _selectedArcadeIndex = -1;
                  _owlBubble = '🎮 اخْتَرْ لُعْبَةً حَرَكِيَّةً مِنَ الأَلْعَابِ السِّتَّةِ المُمْتِعَةِ!';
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
    double circleSize = 122,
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
                  style: TextStyle(fontSize: circleSize < 115 ? 14 : 15.5, fontWeight: FontWeight.bold, color: ringColor),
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
                                    _owlBubble = '🏆 مَبْرُوكٌ! أَكْمَلْتَ جَمِيعَ أَسْئِلَةِ ${game.categoryTitle}!';
                                  });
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
}

  class _ArcadeGameStage extends StatefulWidget {
  final int gameIndex;
  final void Function(String msg, int pts, {String soundFile}) onReward;
  final VoidCallback onExit;

  const _ArcadeGameStage({
    required this.gameIndex,
    required this.onReward,
    required this.onExit,
  });

  @override
  State<_ArcadeGameStage> createState() => _ArcadeGameStageState();
}

class _ArcadeGameStageState extends State<_ArcadeGameStage>
    with TickerProviderStateMixin {
  late final AnimationController _loopCtrl;
  late final AnimationController _actionCtrl;
  final AudioPlayer _fxPlayer = AudioPlayer();

  int _round = 0;
  int _score = 0;
  bool _isVictory = false;
  int? _activeItemIndex;
  bool _isPopping = false;
  bool _isWrongShake = false;

  final List<ArcadeRoundData> _fishingRounds = const [
    ArcadeRoundData(
      prompt: 'اصْطَدِ السَّمَكَةَ الذَّهَبِيَّةَ! 🐠',
      target: 'ذَهَبِيَّةٌ',
      items: [
        ArcadeChoiceItem(word: 'ذَهَبِيَّةٌ', emoji: '🐠', color: Color(0xFFF59E0B)),
        ArcadeChoiceItem(word: 'زَرْقَاءُ', emoji: '🐟', color: Color(0xFF3B82F6)),
        ArcadeChoiceItem(word: 'مُنْتَفِخَةٌ', emoji: '🐡', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'حُوتٌ', emoji: '🐳', color: Color(0xFF10B981)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'اصْطَدِ الدُّلْفِينَ المَرِحَ! 🐬',
      target: 'دُلْفِينٌ',
      items: [
        ArcadeChoiceItem(word: 'سَلْطَعُونٌ', emoji: '🦀', color: Color(0xFFEF4444)),
        ArcadeChoiceItem(word: 'دُلْفِينٌ', emoji: '🐬', color: Color(0xFF0284C7)),
        ArcadeChoiceItem(word: 'سَمَكَةٌ', emoji: '🐟', color: Color(0xFF8B5CF6)),
        ArcadeChoiceItem(word: 'قَوْقَعَةٌ', emoji: '🐚', color: Color(0xFFF97316)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'اصْطَدِ الأُخْطُبُوطَ العَجِيبَ! 🐙',
      target: 'أُخْطُبُوطٌ',
      items: [
        ArcadeChoiceItem(word: 'نَجْمُ البَحْرِ', emoji: '⭐', color: Color(0xFFEAB308)),
        ArcadeChoiceItem(word: 'سَمَكَةٌ', emoji: '🐠', color: Color(0xFF0EA5E9)),
        ArcadeChoiceItem(word: 'أُخْطُبُوطٌ', emoji: '🐙', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'سُلَحْفَاةٌ', emoji: '🐢', color: Color(0xFF14B8A6)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'اصْطَدِ السُّلَحْفَاةَ البَحْرِيَّةَ! 🐢',
      target: 'سُلَحْفَاةٌ',
      items: [
        ArcadeChoiceItem(word: 'سُلَحْفَاةٌ', emoji: '🐢', color: Color(0xFF16A34A)),
        ArcadeChoiceItem(word: 'قِرْشٌ', emoji: '🦈', color: Color(0xFF64748B)),
        ArcadeChoiceItem(word: 'دُلْفِينٌ', emoji: '🐬', color: Color(0xFF38BDF8)),
        ArcadeChoiceItem(word: 'سَلْطَعُونٌ', emoji: '🦀', color: Color(0xFFF97316)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'المَرْحَلَةُ الأَخِيرَةُ: اصْطَدِ الحُوتَ الأَزْرَقَ! 🐳',
      target: 'حُوتٌ أَزْرَقُ',
      items: [
        ArcadeChoiceItem(word: 'سَمَكَةٌ', emoji: '🐟', color: Color(0xFF6366F1)),
        ArcadeChoiceItem(word: 'أُخْطُبُوطٌ', emoji: '🐙', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'حُوتٌ أَزْرَقُ', emoji: '🐳', color: Color(0xFF0284C7)),
        ArcadeChoiceItem(word: 'قَوْقَعَةٌ', emoji: '🐚', color: Color(0xFFF59E0B)),
      ],
    ),
  ];

  final List<ArcadeRoundData> _balloonRounds = const [
    ArcadeRoundData(
      prompt: 'فَرْقِعِ البَالُونَ الأَحْمَرَ! 🔴',
      target: 'أَحْمَرُ',
      items: [
        ArcadeChoiceItem(word: 'أَصْفَرُ', emoji: '🍋', color: Color(0xFFEAB308)),
        ArcadeChoiceItem(word: 'أَحْمَرُ', emoji: '🍎', color: Color(0xFFEF4444)),
        ArcadeChoiceItem(word: 'بَنَفْسَجِيٌّ', emoji: '🍇', color: Color(0xFF8B5CF6)),
        ArcadeChoiceItem(word: 'بُرْتُقَالِيٌّ', emoji: '🍊', color: Color(0xFFF97316)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'فَرْقِعْ بَالُونَ الفَرَاشَةِ! 🦋',
      target: 'فَرَاشَةٌ',
      items: [
        ArcadeChoiceItem(word: 'فَرَاشَةٌ', emoji: '🦋', color: Color(0xFF06B6D4)),
        ArcadeChoiceItem(word: 'أَرْنَبٌ', emoji: '🐰', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'عُصْفُورٌ', emoji: '🐦', color: Color(0xFF10B981)),
        ArcadeChoiceItem(word: 'نَحْلَةٌ', emoji: '🐝', color: Color(0xFFF59E0B)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'فَرْقِعْ بَالُونَ الزَّهْرَةِ! 🌸',
      target: 'زَهْرَةٌ',
      items: [
        ArcadeChoiceItem(word: 'شَجَرَةٌ', emoji: '🌳', color: Color(0xFF16A34A)),
        ArcadeChoiceItem(word: 'غَيْمَةٌ', emoji: '☁️', color: Color(0xFF64748B)),
        ArcadeChoiceItem(word: 'زَهْرَةٌ', emoji: '🌸', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'شَمْسٌ', emoji: '☀️', color: Color(0xFFD97706)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'فَرْقِعْ بَالُونَ النَّجْمَةِ! ⭐',
      target: 'نَجْمَةٌ',
      items: [
        ArcadeChoiceItem(word: 'قَمَرٌ', emoji: '🌙', color: Color(0xFF3B82F6)),
        ArcadeChoiceItem(word: 'نَجْمَةٌ', emoji: '⭐', color: Color(0xFFF59E0B)),
        ArcadeChoiceItem(word: 'سَحَابَةٌ', emoji: '⛅', color: Color(0xFF0EA5E9)),
        ArcadeChoiceItem(word: 'قَوْسُ قُزَحَ', emoji: '🌈', color: Color(0xFF8B5CF6)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'المَرْحَلَةُ الأَخِيرَةُ: فَرْقِعْ بَالُونَ التَّاجِ الذَّهَبِيِّ! 👑',
      target: 'تَاجٌ ذَهَبِيٌّ',
      items: [
        ArcadeChoiceItem(word: 'كُرَةٌ', emoji: '⚽', color: Color(0xFF10B981)),
        ArcadeChoiceItem(word: 'هَدِيَّةٌ', emoji: '🎁', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'قَلْبٌ', emoji: '❤️', color: Color(0xFFEF4444)),
        ArcadeChoiceItem(word: 'تَاجٌ ذَهَبِيٌّ', emoji: '👑', color: Color(0xFFD97706)),
      ],
    ),
  ];

  final List<ArcadeRoundData> _airplaneRounds = const [
    ArcadeRoundData(
      prompt: 'حَلِّقْ بِالطَّائِرَةِ نَحْوَ غَيْمَةِ الأَسَدِ! 🦁',
      target: 'أَسَدٌ',
      items: [
        ArcadeChoiceItem(word: 'أَرْنَبٌ', emoji: '🐰'),
        ArcadeChoiceItem(word: 'أَسَدٌ', emoji: '🦁'),
        ArcadeChoiceItem(word: 'قِطٌّ', emoji: '🐱'),
        ArcadeChoiceItem(word: 'بَطَّةٌ', emoji: '🦆'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'حَلِّقْ بِالطَّائِرَةِ نَحْوَ غَيْمَةِ العُصْفُورِ! 🐦',
      target: 'عُصْفُورٌ',
      items: [
        ArcadeChoiceItem(word: 'سَمَكَةٌ', emoji: '🐟'),
        ArcadeChoiceItem(word: 'سُلَحْفَاةٌ', emoji: '🐢'),
        ArcadeChoiceItem(word: 'عُصْفُورٌ', emoji: '🐦'),
        ArcadeChoiceItem(word: 'نَمْلَةٌ', emoji: '🐜'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'حَلِّقْ بِالطَّائِرَةِ نَحْوَ قَوْسِ قُزَحَ! 🌈',
      target: 'قَوْسُ قُزَحَ',
      items: [
        ArcadeChoiceItem(word: 'مَطَرٌ', emoji: '🌧️'),
        ArcadeChoiceItem(word: 'رِيَاحٌ', emoji: '🌬️'),
        ArcadeChoiceItem(word: 'بَرْقٌ', emoji: '⚡'),
        ArcadeChoiceItem(word: 'قَوْسُ قُزَحَ', emoji: '🌈'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'حَلِّقْ بِالطَّائِرَةِ نَحْوَ الشَّمْسِ المُشْرِقَةِ! ☀️',
      target: 'شَمْسٌ',
      items: [
        ArcadeChoiceItem(word: 'شَمْسٌ', emoji: '☀️'),
        ArcadeChoiceItem(word: 'لَيْلٌ', emoji: '🌃'),
        ArcadeChoiceItem(word: 'ثَلْجٌ', emoji: '❄️'),
        ArcadeChoiceItem(word: 'غَيْمَةٌ', emoji: '☁️'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'المَرْحَلَةُ الأَخِيرَةُ: حَلِّقْ نَحْوَ غَيْمَةِ الكَنْزِ! 💎',
      target: 'كَنْزٌ',
      items: [
        ArcadeChoiceItem(word: 'حَجَرٌ', emoji: '🪨'),
        ArcadeChoiceItem(word: 'كَنْزٌ', emoji: '💎'),
        ArcadeChoiceItem(word: 'وَرَقَةٌ', emoji: '🍃'),
        ArcadeChoiceItem(word: 'رَمْلٌ', emoji: '🏜️'),
      ],
    ),
  ];

  final List<ArcadeRoundData> _rocketRounds = const [
    ArcadeRoundData(
      prompt: 'أَطْلِقِ الصَّارُوخَ إِلَى القَمَرِ المُنِيرِ! 🌙',
      target: 'القَمَرُ',
      items: [
        ArcadeChoiceItem(word: 'الشَّمْسُ', emoji: '☀️', color: Color(0xFFF59E0B)),
        ArcadeChoiceItem(word: 'القَمَرُ', emoji: '🌙', color: Color(0xFF38BDF8)),
        ArcadeChoiceItem(word: 'النَّجْمُ', emoji: '⭐', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'الأَرْضُ', emoji: '🌍', color: Color(0xFF10B981)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'أَطْلِقِ الصَّارُوخَ إِلَى كَوْكَبِ الأَرْضِ! 🌍',
      target: 'الأَرْضُ',
      items: [
        ArcadeChoiceItem(word: 'الأَرْضُ', emoji: '🌍', color: Color(0xFF22C55E)),
        ArcadeChoiceItem(word: 'زُحَلُ', emoji: '🪐', color: Color(0xFFEAB308)),
        ArcadeChoiceItem(word: 'مُذَنَّبٌ', emoji: '☄️', color: Color(0xFFF97316)),
        ArcadeChoiceItem(word: 'سَحَابَةٌ', emoji: '☁️', color: Color(0xFF94A3B8)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'أَطْلِقِ الصَّارُوخَ إِلَى كَوْكَبِ زُحَلَ! 🪐',
      target: 'زُحَلُ',
      items: [
        ArcadeChoiceItem(word: 'القَمَرُ', emoji: '🌙', color: Color(0xFF38BDF8)),
        ArcadeChoiceItem(word: 'الشَّمْسُ', emoji: '☀️', color: Color(0xFFF59E0B)),
        ArcadeChoiceItem(word: 'زُحَلُ', emoji: '🪐', color: Color(0xFFA855F7)),
        ArcadeChoiceItem(word: 'نَجْمٌ', emoji: '⭐', color: Color(0xFFEAB308)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'أَطْلِقِ الصَّارُوخَ إِلَى النَّجْمِ اللَّامِعِ! 🌟',
      target: 'النَّجْمُ',
      items: [
        ArcadeChoiceItem(word: 'مُذَنَّبٌ', emoji: '☄️', color: Color(0xFFEF4444)),
        ArcadeChoiceItem(word: 'النَّجْمُ', emoji: '🌟', color: Color(0xFFFACC15)),
        ArcadeChoiceItem(word: 'الأَرْضُ', emoji: '🌍', color: Color(0xFF10B981)),
        ArcadeChoiceItem(word: 'غَيْمَةٌ', emoji: '☁️', color: Color(0xFF64748B)),
      ],
    ),
    ArcadeRoundData(
      prompt: 'المَرْحَلَةُ الأَخِيرَةُ: انْطَلِقْ إِلَى المَجَرَّةِ البَعِيدَةِ! 🌌',
      target: 'المَجَرَّةُ',
      items: [
        ArcadeChoiceItem(word: 'القَمَرُ', emoji: '🌙', color: Color(0xFF38BDF8)),
        ArcadeChoiceItem(word: 'زُحَلُ', emoji: '🪐', color: Color(0xFFF59E0B)),
        ArcadeChoiceItem(word: 'المَجَرَّةُ', emoji: '🌌', color: Color(0xFFEC4899)),
        ArcadeChoiceItem(word: 'الأَرْضُ', emoji: '🌍', color: Color(0xFF22C55E)),
      ],
    ),
  ];

  final List<ArcadeRoundData> _basketRounds = const [
    ArcadeRoundData(
      prompt: 'الْتَقِطِ التُّفَّاحَةَ الحَمْرَاءَ قَبْلَ أَنْ تَسْقُطَ! 🍎',
      target: 'تُفَّاحَةٌ',
      items: [
        ArcadeChoiceItem(word: 'مَوْزَةٌ', emoji: '🍌'),
        ArcadeChoiceItem(word: 'تُفَّاحَةٌ', emoji: '🍎'),
        ArcadeChoiceItem(word: 'بُرْتُقَالَةٌ', emoji: '🍊'),
        ArcadeChoiceItem(word: 'عِنَبٌ', emoji: '🍇'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'الْتَقِطِ المَوْزَةَ الصَّفْرَاءَ! 🍌',
      target: 'مَوْزَةٌ',
      items: [
        ArcadeChoiceItem(word: 'مَوْزَةٌ', emoji: '🍌'),
        ArcadeChoiceItem(word: 'فَرَاوِلَةٌ', emoji: '🍓'),
        ArcadeChoiceItem(word: 'كُمَّثْرَى', emoji: '🍐'),
        ArcadeChoiceItem(word: 'كَرَزٌ', emoji: '🍒'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'الْتَقِطِ الفَرَاوِلَةَ اللَّذِيذَةَ! 🍓',
      target: 'فَرَاوِلَةٌ',
      items: [
        ArcadeChoiceItem(word: 'لَيْمُونَةٌ', emoji: '🍋'),
        ArcadeChoiceItem(word: 'أَنَانَاسٌ', emoji: '🍍'),
        ArcadeChoiceItem(word: 'فَرَاوِلَةٌ', emoji: '🍓'),
        ArcadeChoiceItem(word: 'مَانْجُو', emoji: '🥭'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'الْتَقِطِ البُرْتُقَالَةَ الطَّازَجَةَ! 🍊',
      target: 'بُرْتُقَالَةٌ',
      items: [
        ArcadeChoiceItem(word: 'عِنَبٌ', emoji: '🍇'),
        ArcadeChoiceItem(word: 'بُرْتُقَالَةٌ', emoji: '🍊'),
        ArcadeChoiceItem(word: 'تُفَّاحَةٌ', emoji: '🍎'),
        ArcadeChoiceItem(word: 'كَرَزٌ', emoji: '🍒'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'المَرْحَلَةُ الأَخِيرَةُ: الْتَقِطِ البِطِّيخَةَ الكَبِيرَةَ! 🍉',
      target: 'بِطِّيخَةٌ',
      items: [
        ArcadeChoiceItem(word: 'مَوْزَةٌ', emoji: '🍌'),
        ArcadeChoiceItem(word: 'فَرَاوِلَةٌ', emoji: '🍓'),
        ArcadeChoiceItem(word: 'لَيْمُونَةٌ', emoji: '🍋'),
        ArcadeChoiceItem(word: 'بِطِّيخَةٌ', emoji: '🍉'),
      ],
    ),
  ];

  final List<ArcadeRoundData> _frogRounds = const [
    ArcadeRoundData(
      prompt: 'اقْفِزْ بِالضِّفْدَعِ إِلَى وَرَقَةِ الزَّهْرَةِ! 🌸',
      target: 'زَهْرَةٌ',
      items: [
        ArcadeChoiceItem(word: 'حَجَرٌ', emoji: '🪨'),
        ArcadeChoiceItem(word: 'زَهْرَةٌ', emoji: '🌸'),
        ArcadeChoiceItem(word: 'غُصْنٌ', emoji: '🌿'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'اقْفِزْ بِالضِّفْدَعِ إِلَى وَرَقَةِ السَّمَكَةِ! 🐟',
      target: 'سَمَكَةٌ',
      items: [
        ArcadeChoiceItem(word: 'سَمَكَةٌ', emoji: '🐟'),
        ArcadeChoiceItem(word: 'قَوْقَعَةٌ', emoji: '🐚'),
        ArcadeChoiceItem(word: 'وَرَقَةٌ', emoji: '🍃'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'اقْفِزْ بِالضِّفْدَعِ إِلَى وَرَقَةِ البَطَّةِ! 🦆',
      target: 'بَطَّةٌ',
      items: [
        ArcadeChoiceItem(word: 'نَمْلَةٌ', emoji: '🐜'),
        ArcadeChoiceItem(word: 'نَحْلَةٌ', emoji: '🐝'),
        ArcadeChoiceItem(word: 'بَطَّةٌ', emoji: '🦆'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'اقْفِزْ بِالضِّفْدَعِ إِلَى وَرَقَةِ الفَرَاشَةِ! 🦋',
      target: 'فَرَاشَةٌ',
      items: [
        ArcadeChoiceItem(word: 'فَرَاشَةٌ', emoji: '🦋'),
        ArcadeChoiceItem(word: 'حَجَرٌ', emoji: '🪨'),
        ArcadeChoiceItem(word: 'عُشْبٌ', emoji: '🌱'),
      ],
    ),
    ArcadeRoundData(
      prompt: 'المَرْحَلَةُ الأَخِيرَةُ: اقْفِزْ إِلَى التَّاجِ الذَّهَبِيِّ! 👑',
      target: 'تَاجٌ ذَهَبِيٌّ',
      items: [
        ArcadeChoiceItem(word: 'وَرَقَةٌ', emoji: '🍃'),
        ArcadeChoiceItem(word: 'تَاجٌ ذَهَبِيٌّ', emoji: '👑'),
        ArcadeChoiceItem(word: 'زَهْرَةٌ', emoji: '🌷'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _actionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
  }

  @override
  void dispose() {
    _loopCtrl.dispose();
    _actionCtrl.dispose();
    _fxPlayer.dispose();
    super.dispose();
  }

  Uint8List _generateArcadeWav({required bool isPop, required bool isWin}) {
    const int sampleRate = 22050;
    final double secs = isWin ? 0.36 : 0.18;
    final int numSamples = (sampleRate * secs).toInt();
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

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double progress = i / numSamples;
      final double env = math.sin(progress * math.pi);
      double freq;
      if (isWin) {
        if (progress < 0.33) {
          freq = 523.25;
        } else if (progress < 0.66) {
          freq = 659.25;
        } else {
          freq = 783.99;
        }
      } else if (isPop) {
        freq = 320.0 + (progress * 580.0);
      } else {
        freq = 220.0 - (progress * 80.0);
      }
      final double wave = math.sin(2.0 * math.pi * freq * t);
      final int sample = (128 + (wave * env * 110)).clamp(0, 255).toInt();
      buffer.setUint8(44 + i, sample);
    }
    return buffer.buffer.asUint8List();
  }

  Future<void> _playArcadeFx({required bool isPop, bool isWin = false}) async {
    try {
      await _fxPlayer.stop();
      await _fxPlayer.setReleaseMode(ReleaseMode.stop);
      await _fxPlayer.play(
        BytesSource(_generateArcadeWav(isPop: isPop, isWin: isWin)),
        volume: 1.0,
      );
    } catch (_) {}
  }

  void _handleChoice(int index, String picked, String target, int totalRounds) {
    if (_isPopping || _isVictory) return;

    if (picked == target) {
      final bool isFinalStage = (_round + 1) >= totalRounds;
      _playArcadeFx(isPop: true, isWin: isFinalStage);

      setState(() {
        _activeItemIndex = index;
        _isPopping = true;
        _score += 20;
      });

      _actionCtrl.forward(from: 0.0);

      Future.delayed(const Duration(milliseconds: 680), () {
        if (!mounted) return;
        if (isFinalStage) {
          setState(() {
            _isPopping = false;
            _activeItemIndex = null;
            _isVictory = true;
          });
          widget.onReward(
            '🏆 مَبْرُوكٌ يَا بَطَلُ! أَنْهَيْتَ اللُّعْبَةَ بِنَجَاحٍ +50 نَجْمَةً!',
            50,
            soundFile: 'bravo.mp3',
          );
        } else {
          setState(() {
            _isPopping = false;
            _activeItemIndex = null;
            _round += 1;
          });
        }
      });
    } else {
      _playArcadeFx(isPop: false);
      setState(() {
        _activeItemIndex = index;
        _isWrongShake = true;
      });
      Future.delayed(const Duration(milliseconds: 420), () {
        if (!mounted) return;
        setState(() {
          _isWrongShake = false;
          _activeItemIndex = null;
        });
      });
    }
  }

  Color _getGameAccent() {
    switch (widget.gameIndex) {
      case 0:
        return const Color(0xFF0284C7);
      case 1:
        return const Color(0xFFEC4899);
      case 2:
        return const Color(0xFF0EA5E9);
      case 3:
        return const Color(0xFF7C3AED);
      case 4:
        return const Color(0xFF16A34A);
      default:
        return const Color(0xFF0D9488);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isVictory) {
      return _buildVictoryCelebrationScreen(_getGameAccent());
    }
    switch (widget.gameIndex) {
      case 0:
        return _buildFishingStage();
      case 1:
        return _buildBalloonStage();
      case 2:
        return _buildAirplaneStage();
      case 3:
        return _buildRocketStage();
      case 4:
        return _buildBasketStage();
      default:
        return _buildFrogStage();
    }
  }

  Widget _buildVictoryCelebrationScreen(Color accent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(44, 10, 44, 18),
      child: AnimatedBuilder(
        animation: _loopCtrl,
        builder: (BuildContext context, _) {
          final double bounce = math.sin(_loopCtrl.value * math.pi * 4).abs() * -12;
          return Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFFEF3C7), Color(0xFFECFDF5)],
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFF59E0B), width: 5),
              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 16)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.translate(
                  offset: Offset(0, bounce),
                  child: const Text('🎊🏆🎉🌟🎊', style: TextStyle(fontSize: 56)),
                ),
                const SizedBox(height: 8),
                Text(
                  'أَحْسَنْتَ يَا بَطَلُ! أَنْهَيْتَ جَمِيعَ المَرَاحِلِ الخَمْسِ!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: accent),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFF59E0B), width: 3),
                  ),
                  child: Text(
                    'مَجْمُوعُ نِقَاطِكَ: $_score نُقْطَةً  •  مُكَافَأَةُ الفَوْزِ: +50 ⭐',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      onPressed: () {
                        setState(() {
                          _round = 0;
                          _score = 0;
                          _isVictory = false;
                          _isPopping = false;
                          _activeItemIndex = null;
                        });
                      },
                      icon: const Icon(Icons.replay_rounded, size: 24),
                      label: const Text('الْعَبْ مَرَّةً أُخْرَى 🔄', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      onPressed: widget.onExit,
                      icon: const Icon(Icons.videogame_asset_rounded, size: 24),
                      label: const Text('اخْتِيَارُ لُعْبَةٍ أُخْرَى 🎮', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameHeader(String prompt, Color accent, int totalRounds) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(248),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent, width: 3.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'المَرْحَلَةُ ${_round + 1} / $totalRounds',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.5),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              prompt,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 19.5, fontWeight: FontWeight.bold, color: accent),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF59E0B), width: 2),
            ),
            child: Text(
              '🏅 $_score',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF92400E)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFishingStage() {
    final ArcadeRoundData data = _fishingRounds[_round];
    final List<ArcadeChoiceItem> fishList = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF0284C7), _fishingRounds.length),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFBAE6FD), Color(0xFF0284C7), Color(0xFF0369A1)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_loopCtrl, _actionCtrl]),
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  final double hookDrop = _isPopping ? math.sin(_actionCtrl.value * math.pi) * 110 : 0.0;
                  return Stack(
                    children: [
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Column(
                            children: [
                              const Text('🚤', style: TextStyle(fontSize: 38)),
                              Container(width: 3, height: 18 + hookDrop, color: Colors.white),
                              const Text('🪝', style: TextStyle(fontSize: 24)),
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 44),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(fishList.length, (int i) {
                              final double swimX = math.sin((t * math.pi * 2) + i * 1.4) * 14;
                              final double swimY = math.cos((t * math.pi * 2) + i) * 18;
                              final bool isHit = _isPopping && _activeItemIndex == i;
                              final bool isWrong = _isWrongShake && _activeItemIndex == i;
                              final double wrongX = isWrong ? math.sin(t * math.pi * 24) * 10 : 0;
                              final ArcadeChoiceItem fish = fishList[i];

                              return Transform.translate(
                                offset: Offset(swimX + wrongX, isHit ? -hookDrop * 0.6 : swimY),
                                child: GestureDetector(
                                  onTap: () => _handleChoice(i, fish.word, data.target, _fishingRounds.length),
                                  child: AnimatedScale(
                                    scale: isHit ? 1.25 : 1.0,
                                    duration: const Duration(milliseconds: 220),
                                    child: Container(
                                      width: 136,
                                      height: 128,
                                      decoration: BoxDecoration(
                                        color: isHit ? const Color(0xFFFEF08A) : Colors.white.withAlpha(240),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: fish.color, width: 4),
                                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(isHit ? '💦✨' : fish.emoji, style: const TextStyle(fontSize: 38)),
                                          Text(
                                            fish.word,
                                            style: const TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalloonStage() {
    final ArcadeRoundData data = _balloonRounds[_round];
    final List<ArcadeChoiceItem> balloons = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFFEC4899), _balloonRounds.length),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF7DD3FC), Color(0xFFFDF2F8)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFEC4899), width: 4),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_loopCtrl, _actionCtrl]),
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(balloons.length, (int i) {
                      final double floatY = math.sin((t * math.pi * 2) + i * 1.5) * 24;
                      final bool isPopped = _isPopping && _activeItemIndex == i;
                      final bool isWrong = _isWrongShake && _activeItemIndex == i;
                      final double wrongX = isWrong ? math.sin(t * math.pi * 24) * 10 : 0;
                      final ArcadeChoiceItem b = balloons[i];

                      if (isPopped) {
                        return Transform.scale(
                          scale: 1.0 + (_actionCtrl.value * 0.6),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('💥🎊✨', style: TextStyle(fontSize: 52)),
                              Text('بُوم!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFEC4899))),
                            ],
                          ),
                        );
                      }

                      return Transform.translate(
                        offset: Offset(wrongX, floatY),
                        child: GestureDetector(
                          onTap: () => _handleChoice(i, b.word, data.target, _balloonRounds.length),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 132,
                                height: 148,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: b.color,
                                  borderRadius: BorderRadius.circular(74),
                                  border: Border.all(color: Colors.white, width: 4),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(b.emoji, style: const TextStyle(fontSize: 34)),
                                    Text(
                                      b.word,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(width: 3, height: 28, color: b.color),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirplaneStage() {
    final ArcadeRoundData data = _airplaneRounds[_round];
    final List<ArcadeChoiceItem> clouds = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF0EA5E9), _airplaneRounds.length),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0284C7), Color(0xFFBAE6FD)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_loopCtrl, _actionCtrl]),
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  final double flyUp = _isPopping ? (_actionCtrl.value * 95) : (math.sin(t * math.pi * 2) * 8);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(clouds.length, (int i) {
                          final double drift = math.sin((t * math.pi * 2) + i) * 12;
                          final bool isHit = _isPopping && _activeItemIndex == i;
                          final ArcadeChoiceItem cloud = clouds[i];
                          return Transform.translate(
                            offset: Offset(drift, 0),
                            child: GestureDetector(
                              onTap: () => _handleChoice(i, cloud.word, data.target, _airplaneRounds.length),
                              child: AnimatedScale(
                                scale: isHit ? 1.22 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                child: Container(
                                  width: 136,
                                  height: 115,
                                  decoration: BoxDecoration(
                                    color: isHit ? const Color(0xFFFEF08A) : Colors.white,
                                    borderRadius: BorderRadius.circular(38),
                                    border: Border.all(color: const Color(0xFF0284C7), width: 3.5),
                                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(isHit ? '🌟✨' : cloud.emoji, style: const TextStyle(fontSize: 34)),
                                      Text(
                                        cloud.word,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0284C7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      Transform.translate(
                        offset: Offset(0, -flyUp),
                        child: Text(_isPopping ? '✈️💨🌟' : '✈️💨', style: const TextStyle(fontSize: 48)),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRocketStage() {
    final ArcadeRoundData data = _rocketRounds[_round];
    final List<ArcadeChoiceItem> planets = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF7C3AED), _rocketRounds.length),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0F172A), Color(0xFF312E81)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFA78BFA), width: 4),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_loopCtrl, _actionCtrl]),
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  final double launchY = _isPopping ? (_actionCtrl.value * 130) : (math.sin(t * math.pi * 4) * 5);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(planets.length, (int i) {
                          final double orbitY = math.cos((t * math.pi * 2) + i) * 10;
                          final bool isHit = _isPopping && _activeItemIndex == i;
                          final ArcadeChoiceItem p = planets[i];
                          return Transform.translate(
                            offset: Offset(0, orbitY),
                            child: GestureDetector(
                              onTap: () => _handleChoice(i, p.word, data.target, _rocketRounds.length),
                              child: AnimatedScale(
                                scale: isHit ? 1.25 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                child: Container(
                                  width: 136,
                                  height: 136,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isHit ? p.color.withAlpha(150) : p.color.withAlpha(65),
                                    border: Border.all(color: p.color, width: 4),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(isHit ? '🌟💫' : p.emoji, style: const TextStyle(fontSize: 40)),
                                      Text(
                                        p.word,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      Transform.translate(
                        offset: Offset(0, -launchY),
                        child: Text(_isPopping ? '🚀🔥💫' : '🚀✨', style: const TextStyle(fontSize: 48)),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasketStage() {
    final ArcadeRoundData data = _basketRounds[_round];
    final List<ArcadeChoiceItem> fruits = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF16A34A), _basketRounds.length),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFDCFCE7), Color(0xFF86EFAC)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFF16A34A), width: 4),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_loopCtrl, _actionCtrl]),
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(fruits.length, (int i) {
                            final double fallCycle = ((t * 1.5) + (i * 0.25)) % 1.0;
                            final double fallY = -45.0 + (fallCycle * 95.0);
                            final bool isCaught = _isPopping && _activeItemIndex == i;
                            final ArcadeChoiceItem f = fruits[i];

                            return Transform.translate(
                              offset: Offset(0, isCaught ? 55.0 : fallY),
                              child: GestureDetector(
                                onTap: () => _handleChoice(i, f.word, data.target, _basketRounds.length),
                                child: AnimatedScale(
                                  scale: isCaught ? 1.25 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isCaught ? const Color(0xFFFEF08A) : Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(color: const Color(0xFF16A34A), width: 3.5),
                                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(isCaught ? '✨🎉' : f.emoji, style: const TextStyle(fontSize: 38)),
                                        Text(
                                          f.word,
                                          style: const TextStyle(
                                            fontSize: 18.5,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text('🧺🍎🍌🍓', style: TextStyle(fontSize: 42)),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrogStage() {
    final ArcadeRoundData data = _frogRounds[_round];
    final List<ArcadeChoiceItem> pads = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF0D9488), _frogRounds.length),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF99F6E4), Color(0xFF0284C7)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_loopCtrl, _actionCtrl]),
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  final double jumpArc = _isPopping ? math.sin(_actionCtrl.value * math.pi) * 95 : 0.0;
                  final double jumpForward = _isPopping ? (_actionCtrl.value * 95) : 0.0;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(pads.length, (int i) {
                          final double rippleX = math.sin((t * math.pi * 2) + i * 1.2) * 14;
                          final bool isLanded = _isPopping && _activeItemIndex == i;
                          final ArcadeChoiceItem pad = pads[i];
                          return Transform.translate(
                            offset: Offset(rippleX, 0),
                            child: GestureDetector(
                              onTap: () => _handleChoice(i, pad.word, data.target, _frogRounds.length),
                              child: AnimatedScale(
                                scale: isLanded ? 1.2 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: isLanded ? const Color(0xFFFACC15) : const Color(0xFF22C55E),
                                    borderRadius: BorderRadius.circular(42),
                                    border: Border.all(color: Colors.white, width: 4),
                                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(isLanded ? '🐸💦' : '🪷 ${pad.emoji}', style: const TextStyle(fontSize: 30)),
                                      Text(
                                        pad.word,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      Transform.translate(
                        offset: Offset(0, -jumpForward - jumpArc * 0.4),
                        child: Text(_isPopping ? '🐸⤴️💦' : '🐸💦', style: const TextStyle(fontSize: 48)),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}      
  Widget build(BuildContext context) {
    switch (widget.gameIndex) {
      case 0:
        return _buildFishingStage();
      case 1:
        return _buildBalloonStage();
      case 2:
        return _buildAirplaneStage();
      case 3:
        return _buildRocketStage();
      case 4:
        return _buildBasketStage();
      default:
        return _buildFrogStage();
    }
  }

  Widget _buildGameHeader(String prompt, Color accent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(245),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent, width: 3.5),
      ),
      child: Text(
        prompt,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: accent),
      ),
    );
  }

  Widget _buildFishingStage() {
    final ArcadeRoundData data = _fishingRounds[_round % _fishingRounds.length];
    final List<ArcadeChoiceItem> fishList = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF0284C7)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF7DD3FC), Color(0xFF0284C7), Color(0xFF0369A1)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: AnimatedBuilder(
                animation: _loopCtrl,
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(fishList.length, (int i) {
                      final double dy = math.sin((t * math.pi * 2) + i) * 18;
                      final ArcadeChoiceItem fish = fishList[i];
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: GestureDetector(
                          onTap: () => _handleChoice(
                            fish.word,
                            data.target,
                            _fishingRounds.length,
                          ),
                          child: Container(
                            width: 145,
                            height: 135,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(235),
                              shape: BoxShape.circle,
                              border: Border.all(color: fish.color, width: 4),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(fish.emoji, style: const TextStyle(fontSize: 40)),
                                Text(
                                  fish.word,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalloonStage() {
    final ArcadeRoundData data = _balloonRounds[_round % _balloonRounds.length];
    final List<ArcadeChoiceItem> balloons = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFFEC4899)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFBAE6FD), Color(0xFFFDF2F8)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFEC4899), width: 4),
              ),
              child: AnimatedBuilder(
                animation: _loopCtrl,
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(balloons.length, (int i) {
                      final double dy = math.cos((t * math.pi * 2) + i * 1.3) * 20;
                      final ArcadeChoiceItem b = balloons[i];
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: GestureDetector(
                          onTap: () => _handleChoice(
                            b.word,
                            data.target,
                            _balloonRounds.length,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 135,
                                height: 155,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: b.color,
                                  borderRadius: BorderRadius.circular(75),
                                  border: Border.all(color: Colors.white, width: 4),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                ),
                                child: Text(
                                  b.word,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(width: 3, height: 32, color: b.color),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirplaneStage() {
    final ArcadeRoundData data = _airplaneRounds[_round % _airplaneRounds.length];
    final List<ArcadeChoiceItem> letters = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF0EA5E9)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF38BDF8), Color(0xFFE0F2FE)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: AnimatedBuilder(
                animation: _loopCtrl,
                builder: (BuildContext context, _) {
                  final double t = _loopCtrl.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(letters.length, (int i) {
                      final double dx = math.sin((t * math.pi * 2) + i) * 10;
                      final ArcadeChoiceItem letter = letters[i];
                      return Transform.translate(
                        offset: Offset(dx, 0),
                        child: GestureDetector(
                          onTap: () => _handleChoice(
                            letter.word,
                            data.target,
                            _airplaneRounds.length,
                          ),
                          child: Container(
                            width: 135,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(36),
                              border: Border.all(color: const Color(0xFF0284C7), width: 3.5),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('☁️✈️', style: TextStyle(fontSize: 28)),
                                Text(
                                  letter.word,
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0284C7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRocketStage() {
    final ArcadeRoundData data = _rocketRounds[_round % _rocketRounds.length];
    final List<ArcadeChoiceItem> planets = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF7C3AED)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0F172A), Color(0xFF312E81)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFA78BFA), width: 4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(planets.length, (int i) {
                      final ArcadeChoiceItem p = planets[i];
                      return GestureDetector(
                        onTap: () => _handleChoice(
                          p.word,
                          data.target,
                          _rocketRounds.length,
                        ),
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.color.withAlpha(55),
                            border: Border.all(color: p.color, width: 4),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(p.emoji, style: const TextStyle(fontSize: 42)),
                              Text(
                                p.word,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  const Text('🚀✨', style: TextStyle(fontSize: 46)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasketStage() {
    final ArcadeRoundData data = _basketRounds[_round % _basketRounds.length];
    final List<ArcadeChoiceItem> fruits = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF16A34A)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFDCFCE7), Color(0xFF86EFAC)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFF16A34A), width: 4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(fruits.length, (int i) {
                      final ArcadeChoiceItem f = fruits[i];
                      return GestureDetector(
                        onTap: () => _handleChoice(
                          f.word,
                          data.target,
                          _basketRounds.length,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFF16A34A), width: 3.5),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                          ),
                          child: Column(
                            children: [
                              Text(f.emoji, style: const TextStyle(fontSize: 42)),
                              Text(
                                f.word,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  const Text('🧺🍎', style: TextStyle(fontSize: 46)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrogStage() {
    final ArcadeRoundData data = _frogRounds[_round % _frogRounds.length];
    final List<ArcadeChoiceItem> pads = data.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: Column(
        children: [
          _buildGameHeader(data.prompt, const Color(0xFF0D9488)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF99F6E4), Color(0xFF0D9488)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(pads.length, (int i) {
                      final ArcadeChoiceItem pad = pads[i];
                      return GestureDetector(
                        onTap: () => _handleChoice(
                          pad.word,
                          data.target,
                          _frogRounds.length,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            borderRadius: BorderRadius.circular(40),
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                          ),
                          child: Text(
                            '🪷 ${pad.word}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        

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
